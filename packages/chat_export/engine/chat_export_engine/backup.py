"""Takes WhatsApp's databases out of an iPhone backup, encrypted or not."""

import os
import plistlib
import sqlite3
import sys
import tempfile
from contextlib import closing
from dataclasses import dataclass
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

from cryptography.hazmat.primitives import padding
from cryptography.hazmat.primitives.keywrap import InvalidUnwrap
from pyiosbackup.keybag import Keybag
from pyiosbackup.manifest_plist import ManifestPlist

from . import places
from .errors import EngineError, Problem


def _read_plist(path: Path) -> dict[str, Any]:
    try:
        return plistlib.loads(path.read_bytes())
    except PermissionError as error:
        raise EngineError(Problem.NO_ACCESS, str(error)) from error
    except (OSError, plistlib.InvalidFileException, ValueError) as error:
        raise EngineError(Problem.NOT_A_BACKUP, f"{path.name}: {error}") from error


class Backup:
    """One backup folder, the one with Manifest.db in it. Use it in a `with` block: an encrypted backup's list of files is
    kept decrypted in a temporary file until then."""

    def __init__(self, folder: Path, password: str = "") -> None:
        self.folder = folder
        self._manifest = _read_plist(folder / "Manifest.plist")
        self.encrypted = bool(self._manifest.get("IsEncrypted"))
        self._keybag: Keybag | None = None
        self._temporary: Path | None = None
        manifest_db = folder / "Manifest.db"
        if not manifest_db.is_file():
            raise EngineError(Problem.NOT_A_BACKUP, "Manifest.db is missing")
        if self.encrypted:
            self._unlock(password)
            manifest_db = self._decrypt_file_list(manifest_db)
        try:
            self.files = sqlite3.connect(f"{manifest_db.resolve().as_uri()}?mode=ro&immutable=1", uri=True)
            self.files.execute("SELECT 1 FROM Files LIMIT 1")
        except sqlite3.Error as error:
            self.close()
            raise EngineError(Problem.NOT_A_BACKUP, f"Manifest.db: {error}") from error

    def __enter__(self) -> "Backup":
        return self

    def __exit__(self, *_: object) -> None:
        self.close()

    def close(self) -> None:
        files = getattr(self, "files", None)
        if files is not None:
            files.close()
        if self._temporary is not None:
            self._temporary.unlink(missing_ok=True)
            self._temporary = None

    def _unlock(self, password: str) -> None:
        if not password:
            raise EngineError(Problem.PASSWORD_NEEDED)
        try:
            self._keybag = Keybag.from_manifest(ManifestPlist(self._manifest), password)
        except InvalidUnwrap as error:
            raise EngineError(Problem.WRONG_PASSWORD) from error

    def _decrypt_file_list(self, manifest_db: Path) -> Path:
        assert self._keybag is not None
        handle, name = tempfile.mkstemp(suffix=".db")  # only this user can read it
        self._temporary = Path(name)
        with os.fdopen(handle, "wb") as out:
            out.write(self._keybag.decrypt(manifest_db.read_bytes(), self._manifest["ManifestKey"]))
        return self._temporary

    def _content(self, stored: places.Stored) -> bytes:
        data = (self.folder / stored.file_id[:2] / stored.file_id).read_bytes()
        if self._keybag is None:
            return data
        data = self._keybag.decrypt(data, _file_key(stored.record))
        unpadder = padding.PKCS7(128).unpadder()
        return unpadder.update(data) + unpadder.finalize()

    def copy_databases(self, app: places.WhatsApp, destination: Path) -> dict[str, Path]:
        """Copies the app's databases to `destination`, named as WhatsApp names them. Without its chats there is nothing to
        copy, and the reason tells the person what to do about it."""
        stored = places.find_databases(self.files, app)
        if places.CHATS not in stored:
            known = places.has_any_file(self.files, app)
            raise EngineError(Problem.WHATSAPP_ENCRYPTED if known else Problem.WHATSAPP_MISSING, app.id)
        copied = {}
        for name, file in stored.items():
            try:
                (destination / name).write_bytes(self._content(file))
            except FileNotFoundError as error:
                if name == places.CHATS:
                    raise EngineError(Problem.NOT_A_BACKUP, f"{name} is listed but not in the backup") from error
                continue
            copied[name] = destination / name
        return copied

    def apps(self) -> list[places.WhatsApp]:
        """The WhatsApp apps whose chats are in this backup."""
        return [app for app in places.APPS if places.CHATS in places.find_databases(self.files, app)]


def _file_key(record: bytes) -> bytes:
    """The wrapped key of one file. The record is an `MBFile` saved by Apple's keyed archiver."""
    archive = plistlib.loads(record)
    objects = archive["$objects"]
    file = objects[archive["$top"]["root"].data]
    key = objects[file["EncryptionKey"].data]
    return key["NS.data"] if isinstance(key, dict) else key


@dataclass(frozen=True)
class FoundBackup:
    folder: Path
    device: str
    date: datetime | None
    encrypted: bool
    apps: list[str]
    """Ids of the WhatsApp apps with chats in it; empty when it is encrypted, because the list is encrypted too."""

    def as_event(self) -> dict[str, Any]:
        return {
            "path": str(self.folder),
            "device": self.device,
            "date": self.date.isoformat().replace("+00:00", "Z") if self.date else None,
            "encrypted": self.encrypted,
            "apps": self.apps,
        }


def usual_folders() -> list[Path]:
    """Where Finder and iTunes keep iPhone backups."""
    if sys.platform == "darwin":
        return [Path.home() / "Library/Application Support/MobileSync/Backup"]
    if sys.platform == "win32":
        roaming = Path(os.environ.get("APPDATA", Path.home() / "AppData/Roaming"))
        return [roaming / "Apple Computer/MobileSync/Backup", Path.home() / "Apple/MobileSync/Backup"]
    return []


def describe(folder: Path) -> FoundBackup:
    manifest = _read_plist(folder / "Manifest.plist")
    info = _read_plist(folder / "Info.plist") if (folder / "Info.plist").is_file() else {}
    date = info.get("Last Backup Date") or manifest.get("Date")
    encrypted = bool(manifest.get("IsEncrypted"))
    apps: list[str] = []
    if not encrypted:
        with Backup(folder) as backup:
            apps = [app.id for app in backup.apps()]
    return FoundBackup(
        folder=folder,
        device=str(info.get("Device Name") or manifest.get("Lockdown", {}).get("DeviceName") or "iPhone"),
        date=date.replace(tzinfo=UTC) if isinstance(date, datetime) else None,
        encrypted=encrypted,
        apps=apps,
    )


def find_backups(folders: list[Path]) -> tuple[list[FoundBackup], bool]:
    """Every backup in `folders`, newest first, and whether a folder was there but closed to us (macOS keeps Finder's
    backups behind "Full Disk Access"). A folder that is itself a backup counts as one."""
    found: list[FoundBackup] = []
    closed = False
    for folder in folders:
        try:
            if (folder / "Manifest.plist").is_file():
                candidates = [folder]
            elif folder.is_dir():
                candidates = [entry for entry in folder.iterdir() if (entry / "Manifest.plist").is_file()]
            else:
                continue
        except PermissionError:
            closed = True
            continue
        for candidate in candidates:
            try:
                found.append(describe(candidate))
            except EngineError as error:
                closed = closed or error.problem is Problem.NO_ACCESS
    oldest = datetime.min.replace(tzinfo=UTC)
    return sorted(found, key=lambda backup: backup.date or oldest, reverse=True), closed


def check_databases(paths: dict[str, Path]) -> None:
    """Opens each copy once with write access, so that messages waiting in the "-wal" file join their database."""
    for name, path in paths.items():
        if name not in places.DATABASES:
            continue
        try:
            with closing(sqlite3.connect(path)) as database:
                database.execute("PRAGMA wal_checkpoint(TRUNCATE)")
                database.execute("PRAGMA schema_version")
        except sqlite3.Error as error:
            if name == places.CHATS:
                raise EngineError(Problem.UNEXPECTED, f"{name}: {error}") from error
