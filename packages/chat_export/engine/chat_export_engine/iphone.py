"""Talks to an iPhone over its cable, the way Finder does, with pymobiledevice3.

An iPhone gives WhatsApp's chats to a computer only inside a full backup. So the engine asks for one, keeps WhatsApp's
databases as they pass and drops the rest: nothing else from the phone is ever written to the disk, and a phone that holds
more than the computer has room for is no problem.
"""

import asyncio
import errno
import plistlib
import shutil
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager, suppress
from pathlib import Path
from typing import Any, NoReturn

from cryptography.hazmat.primitives.keywrap import InvalidUnwrap
from pyiosbackup.keybag import Keybag
from pyiosbackup.manifest_plist import ManifestPlist
from pymobiledevice3 import usbmux
from pymobiledevice3.exceptions import (
    ConnectionFailedError,
    ConnectionFailedToUsbmuxdError,
    ConnectionTerminatedError,
    DeviceNotFoundError,
    MuxException,
    NoDeviceConnectedError,
    NotConnectedError,
    NotEnoughDiskSpaceError,
    NotPairedError,
    PairingDialogResponsePendingError,
    PasscodeRequiredError,
    PasswordRequiredError,
    PyMobileDevice3Exception,
    UserDeniedPairingError,
)
from pymobiledevice3.lockdown import UsbmuxLockdownClient, create_using_usbmux
from pymobiledevice3.services import mobilebackup2
from pymobiledevice3.services.device_link import DeviceLink
from pymobiledevice3.services.installation_proxy import InstallationProxyService
from pymobiledevice3.services.mobilebackup2 import Mobilebackup2Service

from . import places
from .channel import Channel
from .errors import EngineError, Problem

LOOK_EVERY = 1.0
"""Seconds between looks at what is plugged in."""

ROOM_NEEDED = 2 * 1024**3
"""Room on the disk for WhatsApp's databases, which hold text and no media."""

_ANNOUNCED_ROOM = 1 << 42
"""An iPhone refuses to start unless the computer has room for everything on it. Almost all of it is dropped on arrival, so it
is told there are 4 TB."""

_GONE = (
    ConnectionTerminatedError,
    ConnectionFailedError,
    ConnectionError,
    asyncio.IncompleteReadError,
    DeviceNotFoundError,
    NoDeviceConnectedError,
    NotConnectedError,
)


def as_problem(error: BaseException) -> EngineError:
    """What an error of the libraries means for the person."""
    detail = f"{type(error).__name__}: {error}"
    match error:
        case EngineError():
            return error
        case ConnectionFailedToUsbmuxdError():
            return EngineError(Problem.NO_DRIVER, detail)
        case UserDeniedPairingError() | PairingDialogResponsePendingError() | NotPairedError():
            return EngineError(Problem.NOT_TRUSTED, detail)
        case PasswordRequiredError() | PasscodeRequiredError():
            return EngineError(Problem.LOCKED, detail)
        case NotEnoughDiskSpaceError():
            return EngineError(Problem.NO_SPACE, detail)
        case OSError() if error.errno in (errno.ENOSPC, errno.EDQUOT):
            return EngineError(Problem.NO_SPACE, detail)
        case _ if isinstance(error, _GONE):
            return EngineError(Problem.UNPLUGGED, detail)
        case PermissionError():
            return EngineError(Problem.NO_ACCESS, detail)
        case PyMobileDevice3Exception():
            return EngineError(Problem.PHONE_REFUSED, detail)
        case _:
            return EngineError(Problem.UNEXPECTED, detail)


@asynccontextmanager
async def _connected(udid: str, state: Path) -> AsyncIterator[UsbmuxLockdownClient]:
    client = await create_using_usbmux(serial=udid, connection_type="USB", autopair=False, pairing_records_cache_folder=state)
    try:
        yield client
    finally:
        await client.close()


async def _pair(client: UsbmuxLockdownClient, timeout: float | None) -> None:
    """Puts "Trust This Computer?" on the iPhone and waits for the answer."""
    await client.pair(timeout=timeout)
    if not await client.validate_pairing():
        raise NotPairedError


async def _apps(client: UsbmuxLockdownClient) -> list[str]:
    async with InstallationProxyService(client) as installed:
        found = await installed.lookup(
            {
                "BundleIDs": [app.bundle for app in places.APPS],
                "ReturnAttributes": ["CFBundleIdentifier"],
            }
        )
    return [app.id for app in places.APPS if app.bundle in (found or {})]


class Watcher:
    """Tells the app what is plugged in, until it is stopped. Each state is sent once, when it begins."""

    def __init__(self, channel: Channel, state: Path) -> None:
        self._channel = channel
        self._state = state
        self._last: dict[str, Any] | None = None

    def _say(self, state: str, **fields: Any) -> None:
        said = {"state": state, **fields}
        if said != self._last:
            self._last = said
            self._channel.send("device", **said)

    async def _plugged_in(self) -> list[str] | None:
        """The iPhones on a cable, or `None` when nothing on this computer can tell."""
        try:
            devices = await usbmux.list_devices()
        except (MuxException, OSError):
            return None
        return sorted({device.serial for device in devices if device.is_usb})

    async def run(self) -> NoReturn:
        while True:
            udids = await self._plugged_in()
            if udids is None:
                self._say("no_driver")
            elif not udids:
                self._say("none")
            elif len(udids) > 1:
                self._say("several")
            else:
                await self._greet(udids[0])
                continue
            await asyncio.sleep(LOOK_EVERY)

    async def _greet(self, udid: str) -> None:
        try:
            await self._introduce(udid)
        except UserDeniedPairingError:
            # Asking again would put the question back on the phone at once, over and over. It is asked again once the cable
            # was out, or when the app starts a new watch.
            self._say("denied")
        except (PasswordRequiredError, PasscodeRequiredError):
            self._say("locked")
            await asyncio.sleep(LOOK_EVERY)
            return
        except (PyMobileDevice3Exception, OSError, asyncio.IncompleteReadError):
            # A phone that was just plugged in or pulled out. The next look tells which.
            await asyncio.sleep(LOOK_EVERY)
            return
        while await self._plugged_in() == [udid]:
            await asyncio.sleep(LOOK_EVERY)

    async def _introduce(self, udid: str) -> None:
        async with _connected(udid, self._state) as client:
            name = str(client.all_values.get("DeviceName") or "iPhone")
            if not client.paired:
                self._say("trust", name=name)
                await _pair(client, timeout=None)
                name = str(client.all_values.get("DeviceName") or name)
            self._say("reading", name=name)
            self._say(
                "ready",
                udid=udid,
                name=name,
                version=str(client.all_values.get("ProductVersion") or ""),
                encrypted=await Mobilebackup2Service(client).get_will_encrypt(),
                apps=await _apps(client),
            )


class _KeepOnlyChats(DeviceLink):
    """The receiving end of the backup."""

    async def get_free_disk_space(self, _message: Any) -> None:
        self._reported_free_space = _ANNOUNCED_ROOM
        await self.status_response(0, status_dict=_ANNOUNCED_ROOM)


class ChatBackup(Mobilebackup2Service):
    """A full backup of which only WhatsApp's databases, and the backup's own lists, reach the disk."""

    def __init__(self, client: UsbmuxLockdownClient, channel: Channel, password: str) -> None:
        super().__init__(client)
        self._channel = channel
        self._password = password
        self._task: asyncio.Task[Any] | None = None
        self.cancelled_on_phone = False

    async def run(self, folder: Path) -> Path:
        """Returns the backup's own folder."""
        self._task = asyncio.current_task()
        try:
            await self.backup(
                full=True,
                backup_directory=folder,
                progress_callback=self._channel.progress,
                filter_callback=lambda file: places.is_wanted(file.file_name, file.device_name),
            )
        except asyncio.CancelledError:
            if self.cancelled_on_phone:
                raise EngineError(Problem.CANCELLED_ON_PHONE) from None
            raise
        return folder / self._udid

    @asynccontextmanager
    async def device_link(
        self, backup_directory: Path, filter_callback: Any = None, password: str = ""
    ) -> AsyncIterator[DeviceLink]:
        # The library makes a plain DeviceLink here, so this is its method with two changes: our own link, and a look at
        # the backup's Manifest.plist the moment it arrives.
        await self.connect()
        assert self._service is not None
        link = _KeepOnlyChats(
            self._service,
            backup_directory,
            preserve_file=lambda file_name, device_name: self.should_preserve_backup_file(
                file_name, device_name, filter_callback
            ),
            post_file_receive=lambda file_name, _device_name: self._check_password(link.root_path / file_name),
        )
        await link.version_exchange()
        await self.version_exchange(link)
        try:
            yield link
        finally:
            with suppress(*_GONE):
                await link.disconnect()

    def _check_password(self, file: Path) -> None:
        """Stops at the first file that can tell a wrong password, and not after the whole phone was copied."""
        if file.name != "Manifest.plist" or not file.is_file() or file.stat().st_size == 0:
            return
        manifest = plistlib.loads(file.read_bytes())
        if not manifest.get("IsEncrypted"):
            return
        if not self._password:
            raise EngineError(Problem.PASSWORD_NEEDED)
        try:
            Keybag.from_manifest(ManifestPlist(manifest), self._password)
        except InvalidUnwrap as error:
            raise EngineError(Problem.WRONG_PASSWORD) from error

    def _log_backup_notification(self, event: dict[str, Any]) -> None:
        match event.get("Name"):
            case mobilebackup2.NP_LOCAL_AUTH_PRESENTED:
                self._channel.send("passcode", waiting=True)
            case mobilebackup2.NP_LOCAL_AUTH_DISMISSED:
                self._channel.send("passcode", waiting=False)
            case mobilebackup2.NP_SYNC_CANCEL_REQUEST:
                self.cancelled_on_phone = True
                if self._task is not None:
                    self._task.cancel()


async def back_up_chats(udid: str, app: places.WhatsApp, password: str, folder: Path, state: Path, channel: Channel) -> Path:
    """Copies WhatsApp's databases from the iPhone into a backup under `folder`."""
    if shutil.disk_usage(folder).free < ROOM_NEEDED:
        raise EngineError(Problem.NO_SPACE)
    channel.stage("connecting")
    async with _connected(udid, state) as client:
        if not client.paired:
            await _pair(client, timeout=120)
        if app.id not in await _apps(client):
            raise EngineError(Problem.WHATSAPP_MISSING, app.id)
        backup = ChatBackup(client, channel, password)
        if not password and await backup.get_will_encrypt():
            raise EngineError(Problem.PASSWORD_NEEDED)
        channel.stage("copying")
        return await backup.run(folder)
