"""From WhatsApp's databases to the past-chats file."""

import json
from datetime import timedelta
from pathlib import Path

import made_up
from made_up import START, Contact, Line, Phone, Talk, person

from chat_export_engine import places
from chat_export_engine.past_chats import write
from chat_export_engine.whatsapp import Chats, read_chats


def read(phone: Phone, folder: Path) -> Chats:
    return read_chats(made_up.write_databases(phone, folder))


def bodies(chats: Chats, index: int = 0) -> list[tuple[str, str | None]]:
    return [(message.kind, message.body) for message in chats.chats[index].messages]


def test_a_studio_phone(tmp_path: Path) -> None:
    chats = read(made_up.studio(), tmp_path)

    assert [(chat.phone, chat.name, chat.profile_name) for chat in chats.chats] == [
        ("+972500000104", None, "Omer"),
        ("+972500000103", None, "Noa ✨"),
        ("+972500000102", "יואב כהן", None),
        ("+972500000101", "דנה קעקוע גב", None),
    ]
    assert (chats.groups, chats.no_number) == (1, 1)
    assert bodies(chats, 3) == [
        ("text", "היי, ראיתי את העבודות שלכם באינסטגרם 😍\nאפשר לקבוע ייעוץ לקעקוע בגב?"),
        ("text", "היי דנה! בטח. יש לך תמונה או רעיון לכיוון?"),
        ("image", "משהו כזה, רק בלי הצבע"),
        ("image", None),
        ("audio", None),
        ("text", "יום חמישי ב־17:00 מתאים?"),
        ("text", "מעולה, תודה!"),
    ]
    assert [message.from_owner for message in chats.chats[3].messages] == [False, True, False, False, False, True, False]
    assert bodies(chats, 2) == [
        ("text", "אהלן, כמה עולה קעקוע קטן על היד?"),
        ("text", "היי יואב, תודה שפנית לסטודיו!\nנחזור אליך בהקדם."),
        ("text", "זה הסגנון: https://example.com/flash?id=7&size=s"),
        ("location", "הסטודיו"),
    ]
    assert bodies(chats, 1)[1] == ("document", "רעיונות.pdf")
    assert bodies(chats, 0)[2] == ("sticker", None)


def test_the_file(tmp_path: Path) -> None:
    output = tmp_path / "out" / "chats.json"
    summary = write(output, places.BUSINESS, read(made_up.studio(), tmp_path), now=START + timedelta(days=90))
    document = json.loads(output.read_text("utf-8"))

    assert list(document) == ["format", "version", "exportedAt", "source", "skipped", "chats"]
    assert (document["format"], document["version"]) == ("past-chats", 1)
    assert document["exportedAt"] == "2026-11-30T10:00:00.000Z"
    assert document["source"] == {"app": "whatsapp_business", "platform": "ios"}
    assert document["skipped"] == {"groups": 1, "noNumber": 1}
    dana = document["chats"][3]
    assert list(dana) == ["phone", "name", "messages"]
    assert dana["messages"][1] == {
        "key": dana["messages"][1]["key"],
        "fromStudio": True,
        "kind": "text",
        "body": "היי דנה! בטח. יש לך תמונה או רעיון לכיוון?",
        "sentAt": "2026-09-01T11:00:00.000Z",
    }
    assert document["chats"][1]["profileName"] == "Noa ✨"
    assert (summary.chats, summary.messages, summary.named) == (4, 17, 2)
    assert (summary.since, summary.until) == ("2026-09-01T10:00:00.000Z", "2026-10-31T12:00:00.000Z")
    assert [path.name for path in output.parent.iterdir()] == ["chats.json"]


def test_the_same_keys_on_every_export(tmp_path: Path) -> None:
    first, second = (read(made_up.studio(), tmp_path / name) for name in ("first", "second"))
    keys = [[message.key for message in chat.messages] for chat in first.chats]
    assert keys == [[message.key for message in chat.messages] for chat in second.chats]


def test_the_visible_and_the_hidden_chat_of_one_number_become_one(tmp_path: Path) -> None:
    number = "972500000001"
    phone = Phone(
        talks=[
            Talk(person(number), [Line(text="ראשונה", key="A"), Line(text="שנייה", key="B", at=START + timedelta(hours=1))]),
            Talk(
                "111@lid",
                [
                    Line(text="שנייה", key="B", at=START + timedelta(hours=1)),
                    Line(text="שלישית", key="C", at=START + timedelta(hours=2)),
                ],
            ),
        ],
        contacts=[Contact(person(number), "מאיה", lid="111@lid")],
    )
    chats = read(phone, tmp_path)
    assert [(chat.phone, chat.name) for chat in chats.chats] == [("+972500000001", "מאיה")]
    assert [body for _, body in bodies(chats)] == ["ראשונה", "שנייה", "שלישית"]


def test_a_hidden_id_two_numbers_claim_is_left_out(tmp_path: Path) -> None:
    phone = Phone(
        talks=[Talk("111@lid", [Line(text="של מי זה?")])],
        hidden_pairs={"111": "972500000001"},
        hidden_accounts={"111@lid": "972500000002"},
    )
    chats = read(phone, tmp_path)
    assert (chats.chats, chats.no_number) == ([], 1)


def test_hidden_numbers_of_older_whatsapp(tmp_path: Path) -> None:
    phone = Phone(talks=[Talk("111@lid", [Line(text="היי")])], hidden_pairs={"111": "+972 50-000-0001"})
    assert [chat.phone for chat in read(phone, tmp_path).chats] == ["+972500000001"]


def test_a_number_is_never_a_name(tmp_path: Path) -> None:
    number = person("972500000001")
    for index, partner in enumerate(("\u200e+972\u00a050\u2011000\u20110001", "+972 50-000-0001", "972500000001", "", None)):
        phone = Phone(talks=[Talk(number, [Line(text="היי")], partner_name=partner)])
        assert read(phone, tmp_path / str(index)).chats[0].name is None


def test_a_name_whatsapp_shows_without_an_address_book(tmp_path: Path) -> None:
    files = made_up.write_databases(
        Phone(talks=[Talk(person("972500000001"), [Line(text="היי")], partner_name="סטודיו 54")]), tmp_path
    )
    chats = read_chats({places.CHATS: files[places.CHATS]})
    assert chats.chats[0].name == "סטודיו 54"


def test_what_is_not_a_message(tmp_path: Path) -> None:
    talk = Talk(
        person("972500000001"),
        [
            Line(made_up.SYSTEM, "x"),
            Line(made_up.DELETED, "נמחקה"),
            Line(made_up.VOTE, "x"),
            Line(59, "x"),
            Line(text="בלי תאריך", at=None),
            Line(text="תאריך ריק", at=made_up.APPLE),
            Line(text="   "),
            Line(99, None),
            Line(text="נשארת"),
        ],
    )
    assert bodies(read(Phone(talks=[talk]), tmp_path)) == [("text", "נשארת")]


def test_polls_and_unknown_messages(tmp_path: Path) -> None:
    talk = Talk(
        person("972500000001"),
        [
            Line(made_up.POLL, "", receipt=made_up.poll_receipt("מתי נוח?", "ראשון", "שני")),
            Line(made_up.GIF, at=START + timedelta(minutes=1)),
            Line(99, "משהו חדש", at=START + timedelta(minutes=2)),
        ],
    )
    assert bodies(read(Phone(talks=[talk]), tmp_path)) == [
        ("other", "מתי נוח?\n• ראשון\n• שני"),
        ("video", None),
        ("other", "משהו חדש"),
    ]


def test_long_and_odd_text(tmp_path: Path) -> None:
    talk = Talk(
        person("972500000001"),
        [
            Line(text="א" * 70_000),
            Line(text='<b>1 < 2</b> & "3"\r\nשורה', at=START + timedelta(minutes=1)),
        ],
    )
    long, odd = (body for _, body in bodies(read(Phone(talks=[talk]), tmp_path)))
    assert long is not None and len(long) == 65_536
    assert odd == '<b>1 < 2</b> & "3"\nשורה'
