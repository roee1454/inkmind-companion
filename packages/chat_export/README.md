# Chat Export

A desktop program for Windows, Mac and Linux that takes the WhatsApp chats out of an iPhone and into one file, which the companion
app imports as past chats. Whoever uses it connects the iPhone, presses one button and gets the file in the downloads folder.

It has no brand of its own on purpose: neutral name and icon, the companion app's design system.

## How it works

1. The app (Flutter, this folder) starts the engine (Python, [`engine/`](engine/README.md)) as a process beside it, and they talk in
   lines of JSON. The engine sees when an iPhone is plugged in, unlocked and trusts the computer, and the app shows what to do next.
2. The engine asks the iPhone for a backup, as Finder does, keeps WhatsApp's databases and drops everything else as it arrives.
3. It reads the databases and writes the file. The app moves it to the downloads folder. Nothing goes over the network, and the
   working folder is removed.

A backup that Finder or iTunes already made works too, without a phone.

```
lib/export/     the engine's process and events, the session that turns them into steps, the folders
lib/system/     the computer's own tools, one file for each system
lib/screens/    one view for each step, and the words for each problem
lib/widgets/    the layout of a step, the drawn phone
engine/         what talks to the iPhone and reads WhatsApp's databases
icon/           the icon and the script that draws it for each system
```

### What it runs on each computer

| | Windows | Mac | Linux |
|---|---|---|---|
| talking to an iPhone | Apple's service. Missing: `winget` installs Apple's package. Stopped: starts it | built in | `usbmuxd`. Missing: `pkexec` with pacman, apt, dnf or zypper |
| showing the file | `explorer /select` | `open -R` | the file manager over D-Bus, or `xdg-open` |
| staying awake while copying | `SetThreadExecutionState` | `caffeinate` | `systemd-inhibit` |

## Working on it

Pack the engine once ([its README](engine/README.md)), and then:

```sh
export CHAT_EXPORT_ENGINE=$PWD/engine/dist/chat-export-engine/chat-export-engine
flutter run                                              # with an iPhone on the cable
flutter test                                             # the steps, the tools of each system, every screen in three windows
PICTURES=/tmp/screens flutter test test/screens_test.dart   # also leaves a picture of every screen
```

Without an iPhone, start the made-up one of the engine's tests and point the app at it with `USBMUXD_SOCKET_ADDRESS`.
`integration_test/` takes the app from that phone to the file.

The `chat-export` workflow builds, tests and packs it on Windows and Linux. A merge to main replaces the downloads at the
[chat-export-latest release](https://github.com/roee1454/inkmind-companion/releases/tag/chat-export-latest).
The Mac file is built only by hand (Actions > chat-export > Run workflow, with `mac`), and joins the same release. GitHub is short of
free Macs and drops a job that waited 15 minutes: run it again, best before 08:00 in Israel.

## Known gaps

- **A real iPhone:** not tried yet. All of it was tested against a made-up iPhone and made-up databases.
- **A Mac:** its build has never run, because GitHub had no free Mac (2026-12-28). There is no Mac file until it does.
- **Not signed:** Windows says that it does not know the program (More info, Run anyway), and a Mac refuses it until it is allowed in
  System Settings, Privacy & Security. Signing needs a paid Apple developer account, and a certificate for Windows.
- **Android phones** are not supported, and neither are photos, recordings and groups.
- **The whole phone is read** although little is kept, so a full phone takes long. An iPhone does not offer less.
