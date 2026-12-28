"""An iPhone made of code: usbmuxd, lockdownd and the backup service, answering over a local port.

It says what a real iPhone says, in the order pymobiledevice3 and Apple's own computer programs expect it, so the whole way
from the cable to the finished file can run where there is no phone. What it cannot show is how a real phone behaves.

As a program it stays up, for running the desktop app against it:

    python tests/fake_iphone.py --port 27099 --seconds 30 --trust-after 5
    USBMUXD_SOCKET_ADDRESS=127.0.0.1:27099 (the desktop app)
"""

import argparse
import asyncio
import contextlib
import plistlib
import struct
import tempfile
from collections.abc import Awaitable, Callable
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

import made_up
from cryptography.hazmat.primitives.asymmetric import rsa
from cryptography.hazmat.primitives.serialization import Encoding, PublicFormat

from chat_export_engine import places

Streams = tuple[asyncio.StreamReader, asyncio.StreamWriter]
UDID = "00008120-000A1D2E3F40001E"
DEVICE_ID = 7
LOCKDOWN_PORT = 62078


@dataclass
class Behaviour:
    """What happens on the phone. The defaults are a phone that was trusted before and goes along with everything."""

    trusted: bool = True
    trust_after: float | None = 0.0
    """Seconds until "Trust" is tapped, when it was not trusted before. `None` is "Don't Trust"."""
    locked: bool = False
    plugged_in: bool = True
    apps: tuple[places.WhatsApp, ...] = (places.BUSINESS,)
    whatsapp_encrypted: bool = False
    """WhatsApp's own end-to-end encrypted backup is on, which keeps its chats out of the phone's backup."""
    password: str | None = None
    """The phone encrypts its backups with this."""
    asks_passcode: float | None = None
    """Seconds the phone waits for its passcode before it lets the backup start."""
    seconds: float = 0.0
    """How long the copying takes."""
    unplugged_at: float | None = None
    """The cable comes out at this percent."""
    cancelled_at: float | None = None
    """The person taps "Cancel" on the phone at this percent."""
    refuses: dict[str, Any] | None = None
    """The error the phone ends the backup with."""
    other_files: int = 40
    name: str = "iPhone של הסטודיו"


@dataclass
class FakeIphone:
    behaviour: Behaviour = field(default_factory=Behaviour)
    port: int = 0
    free_space_told: int | None = None
    disconnected: bool = False

    async def __aenter__(self) -> "FakeIphone":
        self._folder = tempfile.TemporaryDirectory()
        folder = Path(self._folder.name)
        phones = {app: made_up.studio() for app in self.behaviour.apps}
        contents = made_up.contents_of(phones, folder / "databases", others=self.behaviour.other_files)
        if self.behaviour.whatsapp_encrypted:
            contents = [content for content in contents if not content.path.endswith(".sqlite")]
        self._backup = made_up.write_backup(contents, folder / "backup", self.behaviour.password, self.behaviour.name)
        self._contents = contents
        key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
        self._public_key = key.public_key().public_bytes(Encoding.PEM, PublicFormat.PKCS1)
        self._services: dict[int, Callable[[Streams], Awaitable[None]]] = {}
        self._watching: list[asyncio.StreamWriter] = []
        self._writers: set[asyncio.StreamWriter] = set()
        self._host_ids: set[str] = set()
        self._asked_to_trust: float | None = None
        self._server = await asyncio.start_server(self._usbmuxd, "127.0.0.1", self.port)
        self.port = self._server.sockets[0].getsockname()[1]
        return self

    async def __aexit__(self, *_: object) -> None:
        self._server.close()
        self.unplug()
        self._folder.cleanup()

    @property
    def address(self) -> str:
        return f"127.0.0.1:{self.port}"

    def unplug(self) -> None:
        self.behaviour.plugged_in = False
        for writer in list(self._writers):
            writer.transport.abort()

    # usbmuxd: the program on the computer that the cable ends in.

    async def _usbmuxd(self, reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> None:
        try:
            while True:
                size, version, _kind, tag = struct.unpack("<IIII", await reader.readexactly(16))
                request = plistlib.loads(await reader.readexactly(size - 16))

                def answer(message: dict[str, Any], version: int = version, tag: int = tag) -> None:
                    payload = plistlib.dumps(message)
                    writer.write(struct.pack("<IIII", 16 + len(payload), version, 8, tag) + payload)

                match request["MessageType"]:
                    case "ReadBUID":
                        answer({"BUID": "00000000-1111-2222-3333-444444444444"})
                    case "ListDevices":
                        answer({"DeviceList": [self._listed()] if self.behaviour.plugged_in else []})
                    case "Connect" if self.behaviour.plugged_in:
                        answer({"MessageType": "Result", "Number": 0})
                        port = struct.unpack(">H", struct.pack("<H", request["PortNumber"]))[0]
                        self._writers.add(writer)
                        service = self._lockdownd if port == LOCKDOWN_PORT else self._services[port]
                        await service((reader, writer))
                        return
                    case "Connect":
                        answer({"MessageType": "Result", "Number": 2})
                    case "ReadPairRecord":
                        answer({"MessageType": "Result", "Number": 2})
                    case _:
                        answer({"MessageType": "Result", "Number": 0})
                await writer.drain()
        except (asyncio.IncompleteReadError, ConnectionError):
            pass
        finally:
            self._writers.discard(writer)
            writer.close()

    def _listed(self) -> dict[str, Any]:
        properties = {"ConnectionType": "USB", "DeviceID": DEVICE_ID, "SerialNumber": UDID}
        return {"DeviceID": DEVICE_ID, "MessageType": "Attached", "Properties": properties}

    # lockdownd: the phone's front desk.

    async def _lockdownd(self, streams: Streams) -> None:
        while True:
            request = await _receive(streams[0])
            name = request["Request"]
            await _send(streams[1], {"Request": name, **self._lockdownd_answer(name, request)})

    def _lockdownd_answer(self, name: str, request: dict[str, Any]) -> dict[str, Any]:
        match name:
            case "QueryType":
                return {"Type": "com.apple.mobile.lockdown"}
            case "GetValue":
                return self._value(request.get("Domain"), request.get("Key"))
            case "Pair":
                return self._pair(request["PairRecord"]["HostID"])
            case "StartSession":
                if not self.behaviour.trusted and request["HostID"] not in self._host_ids:
                    return {"Error": "InvalidHostID"}
                return {"SessionID": "1", "EnableSessionSSL": False}
            case "StartService":
                service = {
                    "com.apple.mobile.installation_proxy": self._installation_proxy,
                    "com.apple.mobile.notification_proxy": self._notification_proxy,
                    "com.apple.springboardservices": self._idle,
                    "com.apple.afc": self._afc,
                    "com.apple.mobilebackup2": self._mobilebackup2,
                }[request["Service"]]
                port = 50_000 + len(self._services)
                self._services[port] = service
                return {"Port": port, "EnableServiceSSL": False}
        return {}

    def _value(self, domain: str | None, key: str | None) -> dict[str, Any]:
        if domain == "com.apple.mobile.backup" and key == "WillEncrypt":
            return {"Value": True} if self.behaviour.password else {"Error": "MissingValue"}
        values = {
            "UniqueDeviceID": UDID, "DeviceName": self.behaviour.name, "ProductVersion": made_up.OLD_IOS, "ProductType": "iPhone16,1",
            "BuildVersion": "23F77", "SerialNumber": "FAKE0000", "DeviceClass": "iPhone", "UniqueChipID": 1,
            "DevicePublicKey": self._public_key, "WiFiAddress": "00:00:00:00:00:00",
        }  # fmt: skip
        return {"Value": values[key] if key else values}

    def _pair(self, host_id: str) -> dict[str, Any]:
        if self.behaviour.locked:
            return {"Error": "PasswordProtected"}
        if self.behaviour.trust_after is None:
            return {"Error": "UserDeniedPairing"}
        now = asyncio.get_running_loop().time()
        self._asked_to_trust = self._asked_to_trust or now
        if now - self._asked_to_trust < self.behaviour.trust_after:
            return {"Error": "PairingDialogResponsePending"}
        self._host_ids.add(host_id)
        return {"EscrowBag": b"escrow"}

    # The services a backup needs.

    async def _idle(self, streams: Streams) -> None:
        while True:
            await _receive(streams[0])

    async def _installation_proxy(self, streams: Streams) -> None:
        while True:
            request = await _receive(streams[0])
            apps = {app.bundle: {"CFBundleIdentifier": app.bundle} for app in self.behaviour.apps}
            if request["Command"] == "Lookup":
                await _send(streams[1], {"LookupResult": apps, "Status": "Complete"})
            else:
                await _send(streams[1], {"CurrentList": list(apps.values()), "Status": "Complete"})

    async def _notification_proxy(self, streams: Streams) -> None:
        self._watching.append(streams[1])
        while True:
            await _receive(streams[0])

    async def _notify(self, name: str) -> None:
        for writer in self._watching:
            await _send(writer, {"Command": "RelayNotification", "Name": name})

    async def _afc(self, streams: Streams) -> None:
        reader, writer = streams
        while True:
            _magic, size, _this, number, operation = struct.unpack("<8sQQQQ", await reader.readexactly(40))
            await reader.readexactly(size - 40)
            open_file, file_info = 0x0D, 0x0A
            kind, value = (0x0E, 1) if operation == open_file else (0x01, 8 if operation == file_info else 0)
            writer.write(struct.pack("<8sQQQQQ", b"CFA6LPAA", 48, 48, number, kind, value))
            await writer.drain()

    # mobilebackup2: the backup itself. The phone is the one that asks, and the computer the one that answers.

    async def _mobilebackup2(self, streams: Streams) -> None:
        reader, writer = streams

        async def ask(*message: Any) -> Any:
            await _send(writer, list(message))
            answer = await _receive(reader)
            assert answer[0] == "DLMessageStatusResponse", answer
            return answer[3]

        await _send(writer, ["DLMessageVersionExchange", 300, 0])
        assert (await _receive(reader))[1] == "DLVersionsOk"
        await _send(writer, ["DLMessageDeviceReady"])
        assert (await _receive(reader))[1]["MessageName"] == "Hello"
        await _send(writer, ["DLMessageProcessMessage", {"MessageName": "Response", "ErrorCode": 0, "ProtocolVersion": 2.1}])
        assert (await _receive(reader))[1] == {"MessageName": "Backup", "TargetIdentifier": UDID}

        if self.behaviour.asks_passcode is not None:
            await self._notify("com.apple.LocalAuthentication.ui.presented")
            await asyncio.sleep(self.behaviour.asks_passcode)
            await self._notify("com.apple.LocalAuthentication.ui.dismissed")
        if self.behaviour.refuses is not None:
            await _send(writer, ["DLMessageProcessMessage", self.behaviour.refuses])
            await _receive(reader)
            return

        self.free_space_told = await ask("DLMessageGetFreeDiskSpace")
        new, final = f"{UDID}/Snapshot", UDID
        await ask("DLMessageCreateDirectory", new, {}, 0.0)
        await self._upload(streams, new, ["Manifest.plist"], 0.0)
        ids = [content.file_id for content in self._contents]
        for index, file_id in enumerate(ids):
            percent = 100 * index / len(ids)
            if self.behaviour.unplugged_at is not None and percent >= self.behaviour.unplugged_at:
                self.unplug()
                return
            if self.behaviour.cancelled_at is not None and percent >= self.behaviour.cancelled_at:
                await self._notify("com.apple.itunes-client.syncCancelRequest")
                with contextlib.suppress(TimeoutError):
                    self.disconnected = (await asyncio.wait_for(_receive(reader), 5))[0] == "DLMessageDisconnect"
                return
            await ask("DLMessageCreateDirectory", f"{new}/{file_id[:2]}", {}, percent)
            await self._upload(streams, f"{new}/{file_id[:2]}", [file_id], percent)
            await asyncio.sleep(self.behaviour.seconds / len(ids))
        await self._upload(streams, new, ["Manifest.db", "Status.plist"], 99.0)

        for name in ("Manifest.plist", "Manifest.db", "Status.plist"):
            await ask("DLMessageMoveItems", {f"{new}/{name}": f"{final}/{name}"}, {}, 99.0)
        for file_id in ids:
            path = f"{file_id[:2]}/{file_id}"
            await ask("DLMessageMoveItems", {f"{new}/{path}": f"{final}/{path}"}, {}, 100.0)
        await ask("DLMessageRemoveItems", [new], {}, 100.0)

        # A real iPhone ends by checking that every file it lists is there.
        there: set[str] = set()
        for folder in {file_id[:2] for file_id in ids}:
            there |= set(await ask("DLContentsOfDirectory", f"{final}/{folder}"))
        missing = set(ids) - there
        ending = (
            {"ErrorCode": 205, "ErrorDescription": "Manifest references files not in backup"} if missing else {"ErrorCode": 0}
        )
        await _send(writer, ["DLMessageProcessMessage", ending])
        self.disconnected = (await _receive(reader))[0] == "DLMessageDisconnect"

    async def _upload(self, streams: Streams, folder: str, names: list[str], percent: float) -> None:
        reader, writer = streams
        await _send(writer, ["DLMessageUploadFiles", {}, percent, 0.0])
        for name in names:
            is_list = "." in name
            data = (self._backup / name if is_list else self._backup / name[:2] / name).read_bytes()
            for text in (f"/private/var/mobile/{name}", f"{folder}/{name}"):
                writer.write(struct.pack(">I", len(text.encode())) + text.encode())
            for start in range(0, len(data), 32_768):
                piece = data[start : start + 32_768]
                writer.write(struct.pack(">IB", len(piece) + 1, 0x0C) + piece)
            writer.write(struct.pack(">IB", 1, 0))
            await writer.drain()
        writer.write(struct.pack(">I", 0))
        await writer.drain()
        assert (await _receive(reader))[1] == 0


async def _receive(reader: asyncio.StreamReader) -> Any:
    (size,) = struct.unpack(">I", await reader.readexactly(4))
    return plistlib.loads(await reader.readexactly(size))


async def _send(writer: asyncio.StreamWriter, message: Any) -> None:
    payload = plistlib.dumps(message)
    writer.write(struct.pack(">I", len(payload)) + payload)
    await writer.drain()


async def _stay_up(arguments: argparse.Namespace) -> None:
    behaviour = Behaviour(
        trusted=arguments.trust_after is None and not arguments.denies,
        trust_after=None if arguments.denies else arguments.trust_after or 0.0,
        apps=places.APPS if arguments.both else (places.BUSINESS,),
        whatsapp_encrypted=arguments.whatsapp_encrypted,
        password=arguments.password,
        asks_passcode=arguments.passcode,
        seconds=arguments.seconds,
        unplugged_at=arguments.unplugged_at,
        plugged_in=arguments.plug_in_after is None,
    )
    async with FakeIphone(behaviour, port=arguments.port) as phone:
        print(f"USBMUXD_SOCKET_ADDRESS={phone.address}", flush=True)
        if arguments.plug_in_after is not None:
            await asyncio.sleep(arguments.plug_in_after)
            behaviour.plugged_in = True
        await asyncio.Event().wait()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--port", type=int, default=27099)
    parser.add_argument("--plug-in-after", type=float)
    parser.add_argument("--trust-after", type=float, help="ask to be trusted, and tap Trust after this many seconds")
    parser.add_argument("--denies", action="store_true", help="tap Don't Trust")
    parser.add_argument("--both", action="store_true", help="WhatsApp beside WhatsApp Business")
    parser.add_argument("--whatsapp-encrypted", action="store_true")
    parser.add_argument("--password", help="backups are encrypted with it")
    parser.add_argument("--passcode", type=float, help="wait this many seconds for the passcode")
    parser.add_argument("--seconds", type=float, default=20.0, help="how long the copying takes")
    parser.add_argument("--unplugged-at", type=float, help="percent at which the cable comes out")
    with contextlib.suppress(KeyboardInterrupt):
        asyncio.run(_stay_up(parser.parse_args()))
