"""Turns WhatsApp's databases into chats, with Whatsapp-Chat-Exporter reading the messages.

Whatsapp-Chat-Exporter makes pages to look at, so four things it does not keep are read here beside it: which chats are
groups, what kind of file each message was, whether a name was saved in the phone or is only the number again, and the phone
number behind a hidden one (WhatsApp's "@lid" chats).
"""

import re
import sqlite3
from collections import defaultdict
from collections.abc import Iterable
from contextlib import closing
from dataclasses import dataclass, field
from datetime import UTC, datetime
from pathlib import Path

from Whatsapp_Chat_Exporter import ios_handler
from Whatsapp_Chat_Exporter.data_model import ChatCollection, Timing
from Whatsapp_Chat_Exporter.poll import decode_poll_from_receipt_blob, decode_protobuf_fields

from . import places

LONGEST_BODY = 65_536
LONGEST_KEY = 200

_PRIVATE = 0
"""`ZSESSIONTYPE` of a chat with one person. 1 is a group, 2 a broadcast list, 3 status updates; channels come after."""
_GROUP = 1

_KINDS = {
    0: "text",
    1: "image",
    2: "video",
    3: "audio",
    4: "contact",
    5: "location",
    7: "text",  # a message with a link preview
    8: "document",
    11: "video",  # a GIF, which WhatsApp sends as a short silent video
    15: "sticker",
    19: "text",  # a business template
    38: "image",  # view once
    39: "video",  # view once
}
_NOT_MESSAGES = frozenset(
    {
        6,  # group changes
        10,  # missed calls, "messages are encrypted", security code changes
        14,  # deleted
        28,  # notices from WhatsApp
        59,  # calls
        66,  # a vote in a poll
    }
)
_POLL = 46
_TEMPLATE = 19

_INVISIBLE = re.compile("[\u200b-\u200f\u202a-\u202e\u2060-\u2069\ufeff]")
_PHONE_LIKE = re.compile(r"[+\d\s().\-\u00a0\u2010-\u2015\u2212/]+")


@dataclass
class Message:
    key: str
    from_owner: bool
    kind: str
    body: str | None
    sent_at: datetime


@dataclass
class Chat:
    phone: str
    name: str | None
    profile_name: str | None
    messages: list[Message] = field(default_factory=list)


@dataclass
class Chats:
    chats: list[Chat]
    groups: int
    no_number: int


@dataclass(frozen=True)
class _Row:
    """What Whatsapp-Chat-Exporter leaves out of one message."""

    type: int
    text: str | None
    title: str | None
    metadata: bytes | None
    poll: bytes | None


def read_chats(files: dict[str, Path]) -> Chats:
    """Reads the copies of WhatsApp's databases in `files`, by file name. The copies are changed on the way."""
    exported = ChatCollection()
    if places.CONTACTS in files:
        with closing(_open(files[places.CONTACTS])) as contacts:
            if _columns(contacts, "ZWAADDRESSBOOKCONTACT") >= {"ZWHATSAPPID", "ZFULLNAME", "ZABOUTTEXT"}:
                ios_handler.contacts(contacts, exported)
            book = _AddressBook(contacts)
    else:
        book = _AddressBook(None)
    numbers = _HiddenNumbers(files.get(places.HIDDEN_NUMBERS), book)

    with closing(_open(files[places.CHATS])) as database:
        private, groups = _keep_private_chats(database)
        ios_handler.messages(
            database,
            exported,
            media_folder="",
            timezone_offset=Timing(0),
            filter_date=None,
            filter_chat=(None, None),
            filter_empty=False,
        )
        rows = _read_rows(database)
        profile_names = _profile_names(database)

    by_phone: dict[str, Chat] = {}
    no_number = 0
    for jid, partner_name in private.items():
        store = exported.get(jid)
        messages = [] if store is None else _messages(store, rows)
        if not messages:
            continue
        phone = numbers.phone(jid)
        if phone is None:
            no_number += 1
            continue
        chat = by_phone.setdefault(phone, Chat(phone, None, None))
        chat.name = chat.name or book.name(jid, phone) or _name(partner_name)
        chat.profile_name = chat.profile_name or profile_names.get(jid) or profile_names.get(f"{phone[1:]}@s.whatsapp.net")
        chat.messages.extend(messages)

    for chat in by_phone.values():
        # One number can have two chats, the visible one and the hidden one, and a message can be in both.
        chat.messages = _in_order(chat.messages)
        if chat.name is not None:
            chat.profile_name = None
    newest_first = sorted(by_phone.values(), key=lambda chat: chat.messages[-1].sent_at, reverse=True)
    return Chats(newest_first, groups, no_number)


def _open(path: Path) -> sqlite3.Connection:
    database = sqlite3.connect(path)
    database.row_factory = sqlite3.Row
    # A few very old messages hold text that is not valid UTF-8; one of them must not stop the other thousands.
    database.text_factory = lambda raw: raw.decode("utf-8", "replace")
    return database


def _columns(database: sqlite3.Connection, table: str) -> set[str]:
    return {row[1] for row in database.execute(f"PRAGMA table_info({table})")}


def _keep_private_chats(database: sqlite3.Connection) -> tuple[dict[str, str | None], int]:
    """Drops every chat that is not with one person, so that group messages are never even read. Returns the private chats
    with the name WhatsApp shows on them, and how many groups were dropped."""
    private: dict[str, str | None] = {}
    groups = 0
    drop = []
    for row in database.execute("SELECT Z_PK, ZCONTACTJID, ZPARTNERNAME, ZSESSIONTYPE FROM ZWACHATSESSION"):
        jid = row["ZCONTACTJID"] or ""
        if (row["ZSESSIONTYPE"] or _PRIVATE) == _PRIVATE and jid.endswith(("@s.whatsapp.net", "@lid")):
            private[jid] = private.get(jid) or row["ZPARTNERNAME"]
            continue
        groups += row["ZSESSIONTYPE"] == _GROUP or jid.endswith("@g.us")
        drop.append((row["Z_PK"],))
    with database:
        database.executemany("DELETE FROM ZWAMESSAGE WHERE ZCHATSESSION = ?", drop)
        # Whatsapp-Chat-Exporter stops on a chat that has no name.
        database.execute("UPDATE ZWACHATSESSION SET ZPARTNERNAME = '' WHERE ZPARTNERNAME IS NULL")
    return private, groups


def _read_rows(database: sqlite3.Connection) -> dict[int, _Row]:
    polls = "ZRECEIPTINFO" in _columns(database, "ZWAMESSAGEINFO") and "ZMESSAGEINFO" in _columns(database, "ZWAMESSAGE")
    poll = f"CASE WHEN m.ZMESSAGETYPE = {_POLL} THEN i.ZRECEIPTINFO END" if polls else "NULL"
    join = "LEFT JOIN ZWAMESSAGEINFO i ON i.Z_PK = m.ZMESSAGEINFO" if polls else ""
    title = "coalesce(a.ZTITLE, a.ZVCARDNAME)" if "ZVCARDNAME" in _columns(database, "ZWAMEDIAITEM") else "a.ZTITLE"
    query = f"""
        SELECT m.Z_PK, m.ZMESSAGETYPE, m.ZTEXT, {title},
               CASE WHEN m.ZMESSAGETYPE = {_TEMPLATE} THEN a.ZMETADATA END, {poll}
        FROM ZWAMESSAGE m LEFT JOIN ZWAMEDIAITEM a ON a.ZMESSAGE = m.Z_PK {join}
    """
    return {row[0]: _Row(row[1] or 0, row[2], row[3], row[4], row[5]) for row in database.execute(query)}


def _profile_names(database: sqlite3.Connection) -> dict[str, str]:
    if not _columns(database, "ZWAPROFILEPUSHNAME") >= {"ZJID", "ZPUSHNAME"}:
        return {}
    names = database.execute("SELECT ZJID, ZPUSHNAME FROM ZWAPROFILEPUSHNAME WHERE ZPUSHNAME IS NOT NULL AND ZJID IS NOT NULL")
    return {jid: name for jid, raw in names if (name := _name(raw))}


def _messages(store: object, rows: dict[int, _Row]) -> list[Message]:
    messages = []
    for primary_key, message in store.items():  # type: ignore[attr-defined]
        row = rows.get(primary_key)
        # A date before 2001 is a placeholder: WhatsApp counts from there.
        if row is None or row.type in _NOT_MESSAGES or not message.key_id or message.timestamp <= 978_307_200:
            continue
        kind = _KINDS.get(row.type, "other")
        body = _body(row, kind)
        if body is None and kind in ("text", "other") and row.type != _POLL:
            continue  # nothing to show, such as a message this version of WhatsApp could not open either
        messages.append(
            Message(
                key=str(message.key_id)[:LONGEST_KEY],
                from_owner=bool(message.from_me),
                kind=kind,
                body=body,
                sent_at=datetime.fromtimestamp(message.timestamp, UTC),
            )
        )
    return messages


def _body(row: _Row, kind: str) -> str | None:
    if row.type == _POLL:
        poll = decode_poll_from_receipt_blob(row.poll) if row.poll else None
        text = "\n".join([poll["question"], *(f"• {option}" for option in poll["options"])]) if poll else row.text
    elif row.type == _TEMPLATE:
        text = row.text or _template_text(row.metadata)
    elif kind in ("image", "video"):
        text = row.title or row.text
    elif kind == "document":
        # The title of a document is its file name, and without it nobody knows what was sent.
        text = row.text or row.title
    elif kind in ("text", "other"):
        text = row.text
    elif kind in ("contact", "location"):
        text = row.title or row.text
    else:
        text = None
    text = text.replace("\r\n", "\n").replace("\x00", "").strip() if text else ""
    return text[:LONGEST_BODY] or None


def _template_text(metadata: bytes | None) -> str | None:
    """A business template keeps its words in the message's metadata, as field 24, in it field 1, in it field 6."""
    blob = metadata
    for number in (24, 1, 6):
        if not isinstance(blob, bytes):
            return None
        blob = next((value for found, wire, value in decode_protobuf_fields(blob) if found == number and wire == "bytes"), None)
    return blob.decode("utf-8", "replace") if isinstance(blob, bytes) else None


def _in_order(messages: Iterable[Message]) -> list[Message]:
    by_key: dict[str, Message] = {}
    for message in messages:
        by_key.setdefault(message.key, message)
    return sorted(by_key.values(), key=lambda message: message.sent_at)


def _name(raw: str | None) -> str | None:
    """A name as a person would write it. WhatsApp puts the number itself where a name is missing, with direction marks and
    special hyphens around it, and that is not a name."""
    name = _INVISIBLE.sub("", raw or "").replace("\u00a0", " ").strip()
    if not name or _PHONE_LIKE.fullmatch(name):
        return None
    return name


def _digits(value: object) -> str:
    """The number in "972501234567@s.whatsapp.net", "972501234567:12@..." or "+972 50-123-4567"."""
    return re.sub(r"\D", "", re.split(r"[@:]", str(value or ""), maxsplit=1)[0])


class _AddressBook:
    """The names saved in the phone, from WhatsApp's copy of its address book."""

    def __init__(self, database: sqlite3.Connection | None) -> None:
        self.numbers: dict[str, set[str]] = defaultdict(set)
        self._names: dict[str, str] = {}
        columns = _columns(database, "ZWAADDRESSBOOKCONTACT") if database else set()
        if database is None or not columns >= {"ZWHATSAPPID", "ZFULLNAME"}:
            return
        hidden = "ZLID" if "ZLID" in columns else "NULL"
        for jid, lid, raw in database.execute(f"SELECT ZWHATSAPPID, {hidden}, ZFULLNAME FROM ZWAADDRESSBOOKCONTACT"):
            number, hidden_id, name = _digits(jid), _digits(lid), _name(raw)
            if number and hidden_id:
                self.numbers[hidden_id].add(number)
            if name:
                for known in filter(None, (number, hidden_id)):
                    self._names.setdefault(known, name)

    def name(self, jid: str, phone: str) -> str | None:
        return self._names.get(_digits(jid)) or self._names.get(phone[1:])


class _HiddenNumbers:
    """Since 2024 WhatsApp may name a chat by a hidden id ("...@lid") and keep its phone number elsewhere."""

    def __init__(self, path: Path | None, book: _AddressBook) -> None:
        self._numbers = {hidden: set(numbers) for hidden, numbers in book.numbers.items()}
        if path is None:
            return
        with closing(_open(path)) as database:
            for table, hidden in (("ZWAPHONENUMBERLIDPAIR", "ZLID"), ("ZWAZACCOUNT", "ZIDENTIFIER")):
                if not _columns(database, table) >= {hidden, "ZPHONENUMBER"}:
                    continue
                for lid, number in database.execute(f"SELECT {hidden}, ZPHONENUMBER FROM {table}"):
                    if _digits(lid) and _digits(number):
                        self._numbers.setdefault(_digits(lid), set()).add(_digits(number))

    def phone(self, jid: str) -> str | None:
        """The chat's number in full, or `None` when it is hidden, or when two numbers claim the same hidden id: a message
        must never land on the wrong person."""
        if jid.endswith("@lid"):
            numbers = self._numbers.get(_digits(jid), set())
            digits = next(iter(numbers)) if len(numbers) == 1 else ""
        else:
            digits = _digits(jid)
        return f"+{digits}" if 7 <= len(digits) <= 15 else None
