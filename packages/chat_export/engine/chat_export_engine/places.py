"""Where WhatsApp keeps its chats inside an iPhone backup."""

import hashlib
import sqlite3
from dataclasses import dataclass
from pathlib import PurePosixPath

CHATS = "ChatStorage.sqlite"
CONTACTS = "ContactsV2.sqlite"
HIDDEN_NUMBERS = "LID.sqlite"
DATABASES = (CHATS, CONTACTS, HIDDEN_NUMBERS)
_WITH = ("", "-wal", "-shm")
"""A database that was open during the backup has its last messages in the file beside it."""


@dataclass(frozen=True)
class WhatsApp:
    id: str
    """As the past-chats file names it."""
    bundle: str
    domain: str


BUSINESS = WhatsApp("whatsapp_business", "net.whatsapp.WhatsAppSMB", "AppDomainGroup-group.net.whatsapp.WhatsAppSMB.shared")
REGULAR = WhatsApp("whatsapp", "net.whatsapp.WhatsApp", "AppDomainGroup-group.net.whatsapp.WhatsApp.shared")
APPS = (BUSINESS, REGULAR)


def app_by_id(app_id: str) -> WhatsApp:
    return next(app for app in APPS if app.id == app_id)


def file_id(domain: str, path: str) -> str:
    """The name of a file inside a backup: the SHA-1 of where it was on the iPhone."""
    return hashlib.sha1(f"{domain}-{path}".encode()).hexdigest()


_WANTED_IDS = frozenset(file_id(app.domain, name + end) for app in APPS for name in DATABASES for end in _WITH)
_WANTED_NAMES = frozenset(name + end for name in DATABASES for end in _WITH)


def is_wanted(file_name: str | None, device_name: str | None) -> bool:
    """Whether a file the iPhone is sending is one of WhatsApp's databases. Everything else is dropped as it arrives."""
    if file_name and PurePosixPath(file_name).name in _WANTED_IDS:
        return True
    # The iPhone's own path has the folder's random id and not the app's name; a same-named file of another app is sorted
    # out later, by the backup's list of files.
    return bool(device_name) and PurePosixPath(device_name or "").name in _WANTED_NAMES


@dataclass(frozen=True)
class Stored:
    file_id: str
    path: str
    record: bytes
    """The backup's description of the file, which holds its key when the backup is encrypted."""


def find_databases(manifest: sqlite3.Connection, app: WhatsApp) -> dict[str, Stored]:
    """The app's databases by file name. WhatsApp has moved them between folders before, so they are searched by name, and
    the one nearest the top wins."""
    found: dict[str, Stored] = {}
    rows = manifest.execute(
        "SELECT fileID, relativePath, file FROM Files WHERE domain = ? AND flags = 1 ORDER BY length(relativePath)",
        (app.domain,),
    )
    for file, path, record in rows:
        name = PurePosixPath(path).name
        if name in _WANTED_NAMES:
            found.setdefault(name, Stored(file, path, record))
    # The files beside a database only belong to it when they come from the same folder.
    return {
        name: stored
        for name, stored in found.items()
        if name in DATABASES
        or (base := found.get(name.rsplit("-", 1)[0])) is not None
        and PurePosixPath(base.path).parent == PurePosixPath(stored.path).parent
    }


def has_any_file(manifest: sqlite3.Connection, app: WhatsApp) -> bool:
    return manifest.execute("SELECT 1 FROM Files WHERE domain = ? LIMIT 1", (app.domain,)).fetchone() is not None
