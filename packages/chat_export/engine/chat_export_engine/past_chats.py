"""The past-chats file, version 1: what the companion app's "past chats" screen reads."""

import json
import os
from dataclasses import dataclass
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

from .places import WhatsApp
from .whatsapp import Chat, Chats, Message


@dataclass(frozen=True)
class Summary:
    chats: int
    messages: int
    named: int
    since: str
    until: str
    groups: int
    no_number: int


def write(path: Path, app: WhatsApp, read: Chats, now: datetime | None = None) -> Summary:
    """Writes the file under a temporary name first, so a half-written one is never mistaken for a finished one."""
    document = {
        "format": "past-chats",
        "version": 1,
        "exportedAt": _instant(now or datetime.now(UTC)),
        "source": {"app": app.id, "platform": "ios"},
        "skipped": {"groups": read.groups, "noNumber": read.no_number},
        "chats": [_chat(chat) for chat in read.chats],
    }
    path.parent.mkdir(parents=True, exist_ok=True)
    unfinished = path.with_name(path.name + ".part")
    with unfinished.open("w", encoding="utf-8", newline="\n") as out:
        json.dump(document, out, ensure_ascii=False, separators=(",", ":"))
    os.replace(unfinished, path)
    return Summary(
        chats=len(read.chats),
        messages=sum(len(chat.messages) for chat in read.chats),
        named=sum(chat.name is not None for chat in read.chats),
        since=_instant(min(chat.messages[0].sent_at for chat in read.chats)),
        until=_instant(max(chat.messages[-1].sent_at for chat in read.chats)),
        groups=read.groups,
        no_number=read.no_number,
    )


def _chat(chat: Chat) -> dict[str, Any]:
    entry: dict[str, Any] = {"phone": chat.phone, "name": chat.name}
    if chat.profile_name:
        entry["profileName"] = chat.profile_name
    entry["messages"] = [_message(message) for message in chat.messages]
    return entry


def _message(message: Message) -> dict[str, Any]:
    return {
        "key": message.key,
        "fromStudio": message.from_owner,
        "kind": message.kind,
        "body": message.body,
        "sentAt": _instant(message.sent_at),
    }


def _instant(moment: datetime) -> str:
    return moment.astimezone(UTC).isoformat(timespec="milliseconds").replace("+00:00", "Z")
