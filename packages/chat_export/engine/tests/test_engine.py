"""The engine as the desktop app runs it: a program with requests going in and events coming out."""

import asyncio
import json
import os
import sys
from collections.abc import AsyncIterator, Callable
from contextlib import asynccontextmanager
from pathlib import Path
from typing import Any

import made_up
import pytest
from fake_iphone import UDID, Behaviour, FakeIphone

from chat_export_engine import places

Event = dict[str, Any]
ENGINE = os.environ.get("ENGINE")
"""A packed engine to test instead of the source."""


class Engine:
    def __init__(self, process: asyncio.subprocess.Process) -> None:
        self.process = process
        self.events: list[Event] = []

    async def until(self, wanted: Callable[[Event], bool]) -> Event:
        assert self.process.stdout is not None
        async with asyncio.timeout(60):
            while line := await self.process.stdout.readline():
                self.events.append(json.loads(line))
                if wanted(self.events[-1]):
                    return self.events[-1]
        raise AssertionError(f"the engine ended without it: {self.events}")

    async def ending(self) -> Event:
        return await self.until(lambda event: event["event"] in ("done", "error", "cancelled", "backups"))

    def tell(self, message: Event) -> None:
        assert self.process.stdin is not None
        self.process.stdin.write(json.dumps(message).encode() + b"\n")


@asynccontextmanager
async def engine(command: str, request: Event, address: str = "127.0.0.1:9") -> AsyncIterator[Engine]:
    program = [ENGINE] if ENGINE else [sys.executable, "-m", "chat_export_engine"]
    process = await asyncio.create_subprocess_exec(
        *program, command,
        stdin=asyncio.subprocess.PIPE, stdout=asyncio.subprocess.PIPE,
        cwd=Path(__file__).parent.parent, env={**os.environ, "USBMUXD_SOCKET_ADDRESS": address},
    )  # fmt: skip
    running = Engine(process)
    running.tell(request)
    try:
        yield running
        assert process.stdin is not None
        process.stdin.close()
        assert await asyncio.wait_for(process.wait(), 20) in (0, 1)
    finally:
        if process.returncode is None:
            process.kill()


def export_request(folder: Path, **fields: Any) -> Event:
    return {
        "udid": UDID,
        "app": "whatsapp_business",
        "work": str(folder / "work"),
        "state": str(folder / "state"),
        "output": str(folder / "chats.json"),
        **fields,
    }


def left_behind(folder: Path) -> list[str]:
    return [path.name for path in (folder / "work").iterdir()]


async def export(folder: Path, behaviour: Behaviour, **fields: Any) -> tuple[Event, Engine, FakeIphone]:
    async with FakeIphone(behaviour) as phone, engine("export", export_request(folder, **fields), phone.address) as running:
        return await running.ending(), running, phone


@pytest.fixture
def run() -> Callable[[Any], Any]:
    return asyncio.run


def test_from_the_cable_to_the_file(tmp_path: Path, run: Any) -> None:
    ending, running, phone = run(export(tmp_path, Behaviour(asks_passcode=0.1)))

    assert ending["event"] == "done", ending
    assert (ending["chats"], ending["messages"], ending["named"], ending["groups"], ending["no_number"]) == (4, 17, 2, 1, 1)
    assert [event["stage"] for event in running.events if event["event"] == "stage"] == ["connecting", "copying", "reading"]
    assert [event["waiting"] for event in running.events if event["event"] == "passcode"] == [True, False]
    percents = [event["percent"] for event in running.events if event["event"] == "progress"]
    assert percents == sorted(set(percents)) and percents[-1] == 100.0
    document = json.loads((tmp_path / "chats.json").read_text("utf-8"))
    assert [chat["phone"] for chat in document["chats"]] == ["+972500000104", "+972500000103", "+972500000102", "+972500000101"]
    assert left_behind(tmp_path) == []
    assert phone.disconnected
    assert phone.free_space_told is not None and phone.free_space_told >= 1 << 42


def test_an_encrypted_backup(tmp_path: Path, run: Any) -> None:
    ending, _, _ = run(export(tmp_path, Behaviour(password="סוד 1"), password="סוד 1"))
    assert ending["event"] == "done", ending


def test_a_wrong_password_is_told_at_once(tmp_path: Path, run: Any) -> None:
    ending, running, _ = run(export(tmp_path, Behaviour(password="1234"), password="4321"))
    assert ending["problem"] == "wrong_password"
    assert [event["percent"] for event in running.events if event["event"] == "progress"] == [0.0]
    assert left_behind(tmp_path) == []


@pytest.mark.parametrize(
    ("behaviour", "problem"),
    [
        (Behaviour(password="1234"), "password_needed"),
        (Behaviour(whatsapp_encrypted=True), "whatsapp_encrypted"),
        (Behaviour(apps=(places.REGULAR,)), "whatsapp_missing"),
        (Behaviour(unplugged_at=50), "unplugged"),
        (Behaviour(plugged_in=False), "unplugged"),
        (Behaviour(cancelled_at=50), "cancelled_on_phone"),
        (Behaviour(trusted=False, trust_after=None), "not_trusted"),
        (Behaviour(trusted=False, locked=True), "locked"),
        (Behaviour(refuses={"ErrorCode": 208, "ErrorDescription": "Device locked"}), "phone_refused"),
        (Behaviour(refuses={"ErrorCode": 105, "ErrorDescription": "No room"}), "no_space"),
    ],
)
def test_what_can_go_wrong(tmp_path: Path, run: Any, behaviour: Behaviour, problem: str) -> None:
    ending, _, _ = run(export(tmp_path, behaviour))
    assert (ending["event"], ending.get("problem")) == ("error", problem), ending
    assert left_behind(tmp_path) == []
    assert not (tmp_path / "chats.json").exists()


def test_no_driver(tmp_path: Path, run: Any) -> None:
    async def scenario() -> Event:
        async with engine("export", export_request(tmp_path)) as running:
            return await running.ending()

    assert run(scenario())["problem"] == "no_driver"


def test_cancelling_leaves_nothing(tmp_path: Path, run: Any) -> None:
    async def scenario() -> tuple[Event, bool]:
        async with (
            FakeIphone(Behaviour(seconds=30)) as phone,
            engine("export", export_request(tmp_path), phone.address) as running,
        ):
            await running.until(lambda event: event["event"] == "progress" and event["percent"] > 1)
            running.tell({"command": "cancel"})
            return await running.ending(), (tmp_path / "chats.json").exists()

    ending, written = run(scenario())
    assert (ending["event"], written, left_behind(tmp_path)) == ("cancelled", False, [])


def test_the_app_going_away_stops_the_engine(tmp_path: Path, run: Any) -> None:
    async def scenario() -> None:
        async with (
            FakeIphone(Behaviour(seconds=30)) as phone,
            engine("export", export_request(tmp_path), phone.address) as running,
        ):
            await running.until(lambda event: event["event"] == "progress" and event["percent"] > 1)

    run(scenario())
    assert left_behind(tmp_path) == []


def test_watching_a_new_phone(tmp_path: Path, run: Any) -> None:
    async def scenario() -> list[Event]:
        behaviour = Behaviour(plugged_in=False, trusted=False, trust_after=1.5, apps=places.APPS, password="1234")
        async with FakeIphone(behaviour) as phone, engine("watch", {"state": str(tmp_path)}, phone.address) as running:
            await running.until(lambda event: event["state"] == "none")
            behaviour.plugged_in = True
            await running.until(lambda event: event["state"] == "ready")
            phone.unplug()
            await running.until(lambda event: event["state"] == "none")
            return running.events

    events = run(scenario())
    assert [event["state"] for event in events] == ["none", "trust", "reading", "ready", "none"]
    ready = events[3]
    assert ready == {
        "event": "device", "state": "ready", "udid": UDID, "name": "iPhone של הסטודיו", "version": "26.5", "encrypted": True,
        "apps": ["whatsapp_business", "whatsapp"],
    }  # fmt: skip


@pytest.mark.parametrize(
    ("behaviour", "states"),
    [
        (Behaviour(trusted=False, trust_after=None), ["trust", "denied"]),
        (Behaviour(trusted=False, locked=True), ["trust", "locked"]),
    ],
)
def test_watching_a_phone_that_says_no(tmp_path: Path, run: Any, behaviour: Behaviour, states: list[str]) -> None:
    async def scenario() -> list[str]:
        async with FakeIphone(behaviour) as phone, engine("watch", {"state": str(tmp_path)}, phone.address) as running:
            await running.until(lambda event: event["state"] == states[-1])
            return [event["state"] for event in running.events]

    assert run(scenario()) == states


def test_a_backup_already_on_the_computer(tmp_path: Path, run: Any) -> None:
    phones = {places.REGULAR: made_up.studio()}
    made_up.write_backup(made_up.contents_of(phones, tmp_path / "databases"), tmp_path / "backups" / UDID)
    made_up.write_backup([], tmp_path / "backups" / "locked", password="1234", name="iPad")

    async def scenario() -> tuple[Event, Event]:
        async with engine("backups", {"folder": str(tmp_path / "backups")}) as running:
            listed = await running.ending()
        backup = next(backup for backup in listed["backups"] if backup["apps"])
        request = export_request(tmp_path, app="whatsapp", backup=backup["path"])
        async with engine("export", request) as running:
            return listed, await running.ending()

    listed, ending = run(scenario())
    assert sorted((backup["device"], backup["encrypted"], backup["apps"]) for backup in listed["backups"]) == [
        ("iPad", True, []),
        ("iPhone של הסטודיו", False, ["whatsapp"]),
    ]
    assert listed["backups"][0]["date"] == "2026-12-27T18:05:00Z"
    assert ending["event"] == "done", ending
    assert (tmp_path / "backups" / UDID / "Manifest.db").exists()
    assert json.loads((tmp_path / "chats.json").read_text("utf-8"))["source"]["app"] == "whatsapp"


def test_a_folder_that_is_not_a_backup(tmp_path: Path, run: Any) -> None:
    async def scenario() -> Event:
        async with engine("export", export_request(tmp_path, backup=str(tmp_path))) as running:
            return await running.ending()

    assert run(scenario())["problem"] == "not_a_backup"
