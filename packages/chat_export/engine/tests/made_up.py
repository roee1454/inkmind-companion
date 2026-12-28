"""Made-up WhatsApp databases and iPhone backups, in the shape of real ones. Every name and number here is invented.

The tables hold the columns that Whatsapp-Chat-Exporter and the engine read. The hidden numbers follow what the open source
forensics tool iLEAPP documents for WhatsApp 23 to 26.
"""

import hashlib
import os
import plistlib
import sqlite3
import struct
import uuid
from contextlib import closing
from dataclasses import dataclass, field
from datetime import UTC, datetime, timedelta
from pathlib import Path

from cryptography.hazmat.primitives import padding
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
from cryptography.hazmat.primitives.keywrap import aes_key_wrap

from chat_export_engine import places

APPLE = datetime(2001, 1, 1, tzinfo=UTC)
START = datetime(2026, 9, 1, 10, 0, tzinfo=UTC)
OLD_IOS = "26.5"

TEXT, IMAGE, VIDEO, AUDIO, CONTACT, LOCATION, SYSTEM, LINK, DOCUMENT = 0, 1, 2, 3, 4, 5, 6, 7, 8
CALL_OR_NOTICE, GIF, DELETED, STICKER, TEMPLATE, POLL, VOTE = 10, 11, 14, 15, 19, 46, 66


@dataclass
class Line:
    type: int = TEXT
    text: str | None = None
    mine: bool = False
    at: datetime | None = START
    key: str | None = None
    title: str | None = None
    metadata: bytes | None = None
    receipt: bytes | None = None


@dataclass
class Talk:
    jid: str
    lines: list[Line] = field(default_factory=list)
    partner_name: str | None = ""
    session_type: int = 0
    push_name: str | None = None


@dataclass
class Contact:
    jid: str
    name: str | None
    lid: str | None = None


@dataclass
class Phone:
    """What is on the made-up iPhone."""

    talks: list[Talk] = field(default_factory=list)
    contacts: list[Contact] = field(default_factory=list)
    hidden_pairs: dict[str, str] = field(default_factory=dict)
    """WhatsApp 23 and 24: hidden id to number."""
    hidden_accounts: dict[str, str] = field(default_factory=dict)
    """WhatsApp 25 and on."""


def person(number: str) -> str:
    return f"{number}@s.whatsapp.net"


def proto(*fields: tuple[int, bytes]) -> bytes:
    """A protobuf message of byte fields."""

    def varint(value: int) -> bytes:
        out = b""
        while value > 0x7F:
            out += bytes([value & 0x7F | 0x80])
            value >>= 7
        return out + bytes([value])

    return b"".join(varint(number << 3 | 2) + varint(len(value)) + value for number, value in fields)


def template_metadata(body: str) -> bytes:
    return proto((24, proto((1, proto((6, body.encode()))))))


def poll_receipt(question: str, *options: str) -> bytes:
    return proto((8, proto((2, question.encode()), *((3, proto((1, option.encode()))) for option in options))))


def write_databases(phone: Phone, folder: Path) -> dict[str, Path]:
    folder.mkdir(parents=True, exist_ok=True)
    files = {name: folder / name for name in places.DATABASES}
    _write_chats(phone, files[places.CHATS])
    with closing(sqlite3.connect(files[places.CONTACTS])) as db, db:
        db.execute(
            "CREATE TABLE ZWAADDRESSBOOKCONTACT (Z_PK INTEGER PRIMARY KEY, ZWHATSAPPID TEXT, ZLID TEXT, ZFULLNAME TEXT, ZABOUTTEXT TEXT)"
        )
        db.executemany(
            "INSERT INTO ZWAADDRESSBOOKCONTACT (ZWHATSAPPID, ZLID, ZFULLNAME) VALUES (?, ?, ?)",
            [(contact.jid, contact.lid, contact.name) for contact in phone.contacts],
        )
    with closing(sqlite3.connect(files[places.HIDDEN_NUMBERS])) as db, db:
        db.execute("CREATE TABLE ZWAPHONENUMBERLIDPAIR (Z_PK INTEGER PRIMARY KEY, ZLID TEXT, ZPHONENUMBER TEXT)")
        db.execute("CREATE TABLE ZWAZACCOUNT (Z_PK INTEGER PRIMARY KEY, ZIDENTIFIER TEXT, ZPHONENUMBER TEXT)")
        db.executemany("INSERT INTO ZWAPHONENUMBERLIDPAIR (ZLID, ZPHONENUMBER) VALUES (?, ?)", phone.hidden_pairs.items())
        db.executemany("INSERT INTO ZWAZACCOUNT (ZIDENTIFIER, ZPHONENUMBER) VALUES (?, ?)", phone.hidden_accounts.items())
    return files


def _write_chats(phone: Phone, path: Path) -> None:
    with closing(sqlite3.connect(path)) as db, db:
        db.executescript("""
            CREATE TABLE ZWACHATSESSION (Z_PK INTEGER PRIMARY KEY, ZCONTACTJID TEXT, ZPARTNERNAME TEXT, ZSESSIONTYPE INTEGER,
                ZGROUPINFO INTEGER);
            CREATE TABLE ZWAMESSAGE (Z_PK INTEGER PRIMARY KEY, ZCHATSESSION INTEGER, ZISFROMME INTEGER, ZMESSAGEDATE REAL,
                ZSENTDATE REAL, ZTEXT TEXT, ZMESSAGETYPE INTEGER, ZSTANZAID TEXT, ZGROUPMEMBER INTEGER, ZPUSHNAME TEXT,
                ZMESSAGEINFO INTEGER);
            CREATE TABLE ZWAMEDIAITEM (Z_PK INTEGER PRIMARY KEY, ZMESSAGE INTEGER, ZTITLE TEXT, ZMETADATA BLOB,
                ZMEDIALOCALPATH TEXT, ZVCARDNAME TEXT, ZVCARDSTRING TEXT);
            CREATE TABLE ZWAMESSAGEINFO (Z_PK INTEGER PRIMARY KEY, ZMESSAGE INTEGER, ZRECEIPTINFO BLOB);
            CREATE TABLE ZWAGROUPMEMBER (Z_PK INTEGER PRIMARY KEY, ZMEMBERJID TEXT);
            CREATE TABLE ZWAPROFILEPUSHNAME (Z_PK INTEGER PRIMARY KEY, ZJID TEXT, ZPUSHNAME TEXT);
        """)
        for talk in phone.talks:
            group = 1 if talk.session_type == 1 else None
            chat = db.execute(
                "INSERT INTO ZWACHATSESSION (ZCONTACTJID, ZPARTNERNAME, ZSESSIONTYPE, ZGROUPINFO) VALUES (?, ?, ?, ?)",
                (talk.jid, talk.partner_name, talk.session_type, group),
            ).lastrowid
            if talk.push_name:
                db.execute("INSERT INTO ZWAPROFILEPUSHNAME (ZJID, ZPUSHNAME) VALUES (?, ?)", (talk.jid, talk.push_name))
            for index, line in enumerate(talk.lines):
                key = line.key or hashlib.md5(f"{talk.jid}{index}".encode()).hexdigest()[:20].upper()
                date = None if line.at is None else (line.at - APPLE).total_seconds()
                message = db.execute(
                    "INSERT INTO ZWAMESSAGE (ZCHATSESSION, ZISFROMME, ZMESSAGEDATE, ZSENTDATE, ZTEXT, ZMESSAGETYPE, ZSTANZAID)"
                    " VALUES (?, ?, ?, ?, ?, ?, ?)",
                    (chat, int(line.mine), date, date, line.text, line.type, key),
                ).lastrowid
                if line.type != TEXT or line.title or line.metadata:
                    db.execute(
                        "INSERT INTO ZWAMEDIAITEM (ZMESSAGE, ZTITLE, ZMETADATA) VALUES (?, ?, ?)",
                        (message, line.title, line.metadata),
                    )
                if line.receipt:
                    info = db.execute(
                        "INSERT INTO ZWAMESSAGEINFO (ZMESSAGE, ZRECEIPTINFO) VALUES (?, ?)", (message, line.receipt)
                    ).lastrowid
                    db.execute("UPDATE ZWAMESSAGE SET ZMESSAGEINFO = ? WHERE Z_PK = ?", (info, message))


# --- iPhone backups ---------------------------------------------------------------------------------------------------


@dataclass
class _Lock:
    """The keys of an encrypted backup. One protection class is enough."""

    password: str
    salt: bytes = b"s" * 20
    double_salt: bytes = b"d" * 20
    class_key: bytes = b"k" * 32
    rounds: int = 1000

    def wrap(self, key: bytes) -> bytes:
        return struct.pack("<I", 3) + aes_key_wrap(self.class_key, key)

    def keybag(self) -> bytes:
        first = hashlib.pbkdf2_hmac("sha256", self.password.encode(), self.double_salt, self.rounds, 32)
        unlock = hashlib.pbkdf2_hmac("sha1", first, self.salt, self.rounds, 32)
        number = lambda value: struct.pack(">I", value)  # noqa: E731
        elements = [
            (b"VERS", number(5)), (b"TYPE", number(1)), (b"UUID", uuid.uuid4().bytes), (b"HMCK", bytes(40)), (b"WRAP", number(0)),
            (b"SALT", self.salt), (b"ITER", number(self.rounds)), (b"DPWT", number(0)), (b"DPIC", number(self.rounds)),
            (b"DPSL", self.double_salt),
            (b"UUID", uuid.uuid4().bytes), (b"CLAS", number(3)), (b"WRAP", number(2)), (b"KTYP", number(0)),
            (b"WPKY", aes_key_wrap(unlock, self.class_key)),
        ]  # fmt: skip
        return b"".join(tag + struct.pack(">I", len(value)) + value for tag, value in elements)


def _encrypt(data: bytes, key: bytes) -> bytes:
    encryptor = Cipher(algorithms.AES(key), modes.CBC(bytes(16))).encryptor()
    return encryptor.update(data) + encryptor.finalize()


def _record(path: str, size: int, wrapped_key: bytes | None) -> bytes:
    """An `MBFile` as Apple's keyed archiver writes it."""
    uid = plistlib.UID
    file = {"$class": uid(3), "RelativePath": uid(2), "Size": size, "Mode": 0o100644, "ProtectionClass": 3, "Flags": 0,
            "LastModified": 0, "LastStatusChange": 0, "Birth": 0, "GroupID": 501, "UserID": 501, "InodeNumber": 1}  # fmt: skip
    objects = ["$null", file, path, {"$classname": "MBFile", "$classes": ["MBFile", "NSObject"]}]
    if wrapped_key is not None:
        file["EncryptionKey"] = uid(4)
        objects += [
            {"NS.data": wrapped_key, "$class": uid(5)},
            {"$classname": "NSMutableData", "$classes": ["NSMutableData", "NSData"]},
        ]
    return plistlib.dumps(
        {"$archiver": "NSKeyedArchiver", "$version": 100_000, "$top": {"root": uid(1)}, "$objects": objects},
        fmt=plistlib.FMT_BINARY,
    )


@dataclass
class Content:
    domain: str
    path: str
    data: bytes

    @property
    def file_id(self) -> str:
        return places.file_id(self.domain, self.path)


def contents_of(phones: dict[places.WhatsApp, Phone], folder: Path, others: int = 3) -> list[Content]:
    """Everything a backup of the made-up iPhone holds: WhatsApp's databases between files of other apps."""
    contents = [
        Content("CameraRollDomain", f"Media/DCIM/100APPLE/IMG_{index:04}.HEIC", os.urandom(4000)) for index in range(others)
    ]
    for app, phone in phones.items():
        files = write_databases(phone, folder / app.id)
        contents.append(Content(app.domain, "Message/Media/972500000001@s.whatsapp.net/a/b/photo.jpg", os.urandom(2000)))
        contents += [Content(app.domain, name, path.read_bytes()) for name, path in files.items()]
    contents.append(Content("HomeDomain", "Library/SMS/sms.db", b"somebody else's messages"))
    return contents


def write_backup(contents: list[Content], folder: Path, password: str | None = None, name: str = "iPhone של הסטודיו") -> Path:
    """A finished backup folder, as Finder leaves it."""
    folder.mkdir(parents=True, exist_ok=True)
    lock = _Lock(password) if password else None
    manifest_db = folder / "Manifest.db"
    with closing(sqlite3.connect(manifest_db)) as db, db:
        db.execute("CREATE TABLE Files (fileID TEXT PRIMARY KEY, domain TEXT, relativePath TEXT, flags INTEGER, file BLOB)")
        db.execute("CREATE TABLE Properties (key TEXT PRIMARY KEY, value BLOB)")
        for content in contents:
            key, data = os.urandom(32), content.data
            if lock:
                padder = padding.PKCS7(128).padder()
                data = _encrypt(padder.update(data) + padder.finalize(), key)
            wrapped = lock.wrap(key) if lock else None
            db.execute(
                "INSERT INTO Files VALUES (?, ?, ?, 1, ?)",
                (content.file_id, content.domain, content.path, _record(content.path, len(content.data), wrapped)),
            )
            (folder / content.file_id[:2]).mkdir(exist_ok=True)
            (folder / content.file_id[:2] / content.file_id).write_bytes(data)
    manifest = {
        "IsEncrypted": lock is not None,
        "Version": "10.0",
        "Date": datetime(2026, 12, 27, 18, 5),
        "Lockdown": {"ProductVersion": OLD_IOS, "DeviceName": name},
    }
    if lock:
        key = os.urandom(32)
        manifest_db.write_bytes(_encrypt(manifest_db.read_bytes(), key))
        manifest |= {"BackupKeyBag": lock.keybag(), "ManifestKey": lock.wrap(key)}
    (folder / "Manifest.plist").write_bytes(plistlib.dumps(manifest, fmt=plistlib.FMT_BINARY))
    info = {"Device Name": name, "Last Backup Date": datetime(2026, 12, 27, 18, 5), "Product Version": OLD_IOS}
    (folder / "Info.plist").write_bytes(plistlib.dumps(info))
    (folder / "Status.plist").write_bytes(plistlib.dumps({"SnapshotState": "finished", "IsFullBackup": True, "Version": "3.3"}))
    return folder


# --- a studio's phone, for the sample file and the pictures -----------------------------------------------------------


def studio() -> Phone:
    """A small tattoo studio's phone with one of everything."""
    hour = timedelta(hours=1)
    day = timedelta(days=1)
    dana, yoav, unsaved, hidden = person("972500000101"), person("972500000102"), person("972500000103"), "190000000000001@lid"
    return Phone(
        talks=[
            Talk(
                dana,
                [
                    Line(CALL_OR_NOTICE, None, at=START - hour),
                    Line(TEXT, "היי, ראיתי את העבודות שלכם באינסטגרם 😍\nאפשר לקבוע ייעוץ לקעקוע בגב?", at=START),
                    Line(TEXT, "היי דנה! בטח. יש לך תמונה או רעיון לכיוון?", mine=True, at=START + hour),
                    Line(IMAGE, title="משהו כזה, רק בלי הצבע", at=START + 2 * hour),
                    Line(IMAGE, at=START + 2 * hour + timedelta(minutes=1)),
                    Line(AUDIO, at=START + 3 * hour),
                    Line(DELETED, "", at=START + 4 * hour),
                    Line(TEXT, "יום חמישי ב־17:00 מתאים?", mine=True, at=START + day),
                    Line(TEXT, "מעולה, תודה!", at=START + day + hour),
                ],
                partner_name="דנה קעקוע גב",
            ),
            Talk(
                yoav,
                [
                    Line(TEXT, "אהלן, כמה עולה קעקוע קטן על היד?", at=START + 20 * day),
                    Line(
                        TEMPLATE,
                        None,
                        mine=True,
                        at=START + 21 * day,
                        metadata=template_metadata("היי יואב, תודה שפנית לסטודיו!\nנחזור אליך בהקדם."),
                    ),
                    Line(LINK, "זה הסגנון: https://example.com/flash?id=7&size=s", at=START + 21 * day + hour),
                    Line(LOCATION, title="הסטודיו", mine=True, at=START + 22 * day),
                ],
                partner_name="יואב כהן",
            ),
            Talk(
                unsaved,
                [
                    Line(TEXT, "שלום, עושים גם כיסוי של קעקוע ישן?", at=START + 40 * day),
                    Line(DOCUMENT, title="רעיונות.pdf", at=START + 40 * day + hour),
                    Line(TEXT, "כן, שלחי תמונה של הקעקוע הקיים", mine=True, at=START + 41 * day),
                ],
                partner_name="\u200e+972\u00a050\u2011000\u20110103",
                push_name="Noa ✨",
            ),
            Talk(
                hidden,
                [
                    Line(TEXT, "אפשר להזיז את התור ליום ראשון?", at=START + 60 * day),
                    Line(TEXT, "בטח, 11:00 טוב?", mine=True, at=START + 60 * day + hour),
                    Line(STICKER, at=START + 60 * day + 2 * hour),
                ],
                partner_name="",
                push_name="Omer",
            ),
            Talk("190000000000002@lid", [Line(TEXT, "היי", at=START + 61 * day)]),
            Talk("120363000000000001@g.us", [Line(TEXT, "מי פותח מחר?", at=START)], partner_name="צוות הסטודיו", session_type=1),
            Talk("status@broadcast", [Line(IMAGE, at=START)], session_type=3),
            Talk(person("972500000109"), [Line(CALL_OR_NOTICE, None, at=START)], partner_name="רק הודעת הצפנה"),
        ],
        contacts=[Contact(dana, "דנה קעקוע גב"), Contact(yoav, "יואב כהן")],
        hidden_accounts={hidden: "972500000104"},
    )
