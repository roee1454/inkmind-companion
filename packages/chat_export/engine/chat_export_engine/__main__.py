"""The engine's three commands. The desktop app starts one, writes its request to it, and reads events until it ends.

chat-export-engine watch     which iPhone is plugged in, and whether it is ready
chat-export-engine export    the chats, from an iPhone or from a backup that is already on the computer
chat-export-engine backups   the iPhone backups Finder or iTunes left on this computer
"""

import asyncio
import logging
import os
import shutil
import sys
import tempfile
import time
from collections.abc import Awaitable, Iterator
from contextlib import contextmanager
from dataclasses import asdict
from pathlib import Path
from typing import Any, NoReturn

from . import __version__, places
from .backup import Backup, check_databases, find_backups, usual_folders
from .channel import Channel, Requests
from .errors import EngineError, Problem
from .iphone import Watcher, as_problem, back_up_chats
from .past_chats import write
from .whatsapp import read_chats

type Event = dict[str, Any]


async def _until_cancelled(work: Awaitable[Event], requests: Requests) -> Event:
    """Runs `work`, and stops it when the app asks or is gone."""
    working = asyncio.ensure_future(work)
    stopping = asyncio.ensure_future(requests.cancelled())
    await asyncio.wait({working, stopping}, return_when=asyncio.FIRST_COMPLETED)
    stopping.cancel()
    if working.done():
        return await working
    working.cancel()
    await asyncio.wait({working}, timeout=5)
    return {"event": "cancelled"}


async def _watch(request: dict[str, Any], channel: Channel) -> NoReturn:
    await Watcher(channel, _folder(request, "state")).run()


async def _export(request: dict[str, Any], channel: Channel) -> Event:
    app = places.app_by_id(request["app"])
    password = str(request.get("password") or "")
    work = Path(request["work"])
    if request.get("backup"):
        source = Path(request["backup"])
    else:
        source = await back_up_chats(request["udid"], app, password, work, _folder(request, "state"), channel)
    channel.stage("reading")
    summary = await asyncio.to_thread(_convert, source, app, password, work, Path(request["output"]))
    return {"event": "done", "file": request["output"], **asdict(summary)}


def _convert(source: Path, app: places.WhatsApp, password: str, work: Path, output: Path) -> Any:
    databases = work / "databases"
    databases.mkdir()
    with Backup(source, password) as backup:
        files = backup.copy_databases(app, databases)
    check_databases(files)
    read = read_chats(files)
    if not read.chats:
        raise EngineError(Problem.NO_CHATS, app.id)
    return write(output, app, read)


async def _backups(request: dict[str, Any], _channel: Channel) -> Event:
    folders = [Path(request["folder"])] if request.get("folder") else usual_folders()
    found, closed = await asyncio.to_thread(find_backups, folders)
    return {"event": "backups", "backups": [backup.as_event() for backup in found], "closed": closed}


def _folder(request: dict[str, Any], key: str) -> Path:
    folder = Path(request[key])
    folder.mkdir(parents=True, exist_ok=True)
    return folder


@contextmanager
def _scratch(request: dict[str, Any]) -> Iterator[None]:
    """Gives the request a "work" folder of its own. What is copied into it is somebody's private chats, so it is gone before
    the app hears how the work ended, however it ended."""
    if "work" not in request:
        yield
        return
    folder = Path(tempfile.mkdtemp(prefix="export-", dir=_folder(request, "work")))
    request["work"] = folder
    try:
        yield
    finally:
        for _ in range(5):
            shutil.rmtree(folder, ignore_errors=True)
            if not folder.exists():
                break
            time.sleep(0.2)  # Windows keeps a file that a virus scanner is still reading


_COMMANDS = {"watch": _watch, "export": _export, "backups": _backups}


async def _run(command: str, channel: Channel) -> int:
    requests = Requests()
    request = await requests.next()
    if request is None:
        return 2
    try:
        with _scratch(request):
            ending = await _until_cancelled(_COMMANDS[command](request, channel), requests)
    except Exception as error:  # whatever it is, the app needs a line to show and not a silent end
        problem = as_problem(error)
        ending = {"event": "error", "problem": problem.problem.value, "detail": problem.detail}
    channel.send(**ending)
    return 1 if ending["event"] == "error" else 0


def main() -> None:
    if sys.argv[1:] == ["--version"]:
        print(__version__)
        return
    if len(sys.argv) != 2 or sys.argv[1] not in _COMMANDS:
        sys.exit(__doc__)
    for stream in (sys.stdin, sys.stdout, sys.stderr):
        stream.reconfigure(encoding="utf-8")  # type: ignore[union-attr]
    logging.basicConfig(level=logging.ERROR, stream=sys.stderr)
    code = asyncio.run(_run(sys.argv[1], Channel()))
    sys.stdout.flush()
    # The thread that reads requests may still be waiting for one, and Python would wait for it.
    os._exit(code)


if __name__ == "__main__":
    main()
