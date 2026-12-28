# chat-export-engine

Gets the WhatsApp chats out of an iPhone and writes them as one `past-chats` file. It is a program of its own: the desktop app
(one folder up) starts it, sends it one line of JSON and reads lines of JSON until it ends. The commands and what they answer
are described in `chat_export_engine/__main__.py`.

## What it stands on

- [pymobiledevice3](https://github.com/doronz88/pymobiledevice3) talks to the iPhone over the cable, as Finder does for a backup.
- [Whatsapp-Chat-Exporter](https://github.com/KnugiHK/WhatsApp-Chat-Exporter) reads WhatsApp's databases.
- [pyiosbackup](https://github.com/matan1008/pyiosbackup) opens encrypted backups.

An iPhone only gives its whole backup and not a part of it. The engine takes what is WhatsApp's own databases and drops the rest
as it arrives, so photos and other apps are never written to this computer. Its working folder is gone before it says how it
ended, however it ended.

## Working on it

```sh
uv sync                              # Python 3.12 and everything it needs, as locked in uv.lock
uv run pytest                        # against a made-up iPhone (tests/fake_iphone.py) and made-up backups
uv run ruff check . && uv run ruff format --check .
uv run python build.py dist          # dist/chat-export-engine: a folder that runs without Python
ENGINE=dist/chat-export-engine/chat-export-engine uv run pytest tests/test_engine.py     # the same tests on what was packed
```

The iPhone of the tests can also be started by hand, for the app to talk to:

```sh
PYTHONPATH=.:tests uv run python tests/fake_iphone.py --port 27099 --trust-after 5 --passcode 5 --seconds 60
USBMUXD_SOCKET_ADDRESS=127.0.0.1:27099 CHAT_EXPORT_ENGINE=$PWD/dist/chat-export-engine/chat-export-engine flutter run
```

Everything in the tests is invented. No real chat, number or backup belongs in this repository.

## Licence

pymobiledevice3 is under the GNU General Public License 3, so this folder is too (`LICENSE`). Whoever gets the packed program
is entitled to this source. The desktop app is a separate program that only exchanges messages with it.
