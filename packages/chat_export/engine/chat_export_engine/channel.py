"""How the engine and the desktop app talk: one JSON object a line, events out and requests in.

The first line in is the request itself, so a backup password never shows in the computer's list of running programs. After
it only `{"command": "cancel"}` is understood, and a closed pipe means the same: the app is gone.
"""

import asyncio
import json
import sys
import threading
from typing import Any, TextIO


class Channel:
    def __init__(self, out: TextIO | None = None) -> None:
        self._out = out or sys.stdout
        self._lock = threading.Lock()
        self._percent = -1.0

    def send(self, event: str, **fields: Any) -> None:
        line = json.dumps({"event": event, **fields}, ensure_ascii=False)
        with self._lock:
            self._out.write(line + "\n")
            self._out.flush()

    def stage(self, name: str) -> None:
        self.send("stage", stage=name)

    def progress(self, percent: Any) -> None:
        """The iPhone repeats itself and now and then goes back, so only a step forward of 0.1% is passed on."""
        if not isinstance(percent, (int, float)) or isinstance(percent, bool):
            return
        percent = round(min(max(float(percent), 0.0), 100.0), 1)
        if percent > self._percent:
            self._percent = percent
            self.send("progress", percent=percent)


class Requests:
    """Reads the lines the app writes, on a thread of its own, because Windows cannot wait on a pipe in asyncio."""

    def __init__(self, stream: TextIO | None = None) -> None:
        self._stream = stream or sys.stdin
        self._loop = asyncio.get_running_loop()
        self._lines: asyncio.Queue[dict[str, Any] | None] = asyncio.Queue()
        threading.Thread(target=self._read, daemon=True).start()

    def _read(self) -> None:
        for line in self._stream:
            try:
                message = json.loads(line)
            except ValueError:
                continue
            if isinstance(message, dict):
                self._put(message)
        self._put(None)

    def _put(self, message: dict[str, Any] | None) -> None:
        try:
            self._loop.call_soon_threadsafe(self._lines.put_nowait, message)
        except RuntimeError:
            pass  # the loop has ended, and so has the work

    async def next(self) -> dict[str, Any] | None:
        """The next request, or `None` once the app is gone."""
        return await self._lines.get()

    async def cancelled(self) -> None:
        """Returns when the app asks to stop."""
        while (message := await self.next()) is not None:
            if message.get("command") == "cancel":
                return
