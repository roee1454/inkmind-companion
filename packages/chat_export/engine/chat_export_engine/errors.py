"""What can go wrong, as codes the desktop app has a screen for (see `ExportProblem` in its lib/export/problem.dart)."""

from enum import StrEnum


class Problem(StrEnum):
    NO_DRIVER = "no_driver"
    """Nothing on this computer talks to iPhones (Apple's driver on Windows, usbmuxd on Linux)."""
    UNPLUGGED = "unplugged"
    NOT_TRUSTED = "not_trusted"
    """The person tapped "Don't Trust", or never answered."""
    LOCKED = "locked"
    CANCELLED_ON_PHONE = "cancelled_on_phone"
    PHONE_REFUSED = "phone_refused"
    PASSWORD_NEEDED = "password_needed"
    WRONG_PASSWORD = "wrong_password"
    WHATSAPP_MISSING = "whatsapp_missing"
    WHATSAPP_ENCRYPTED = "whatsapp_encrypted"
    """WhatsApp is on the iPhone, but its chats are left out of the backup: its own encrypted backup is on."""
    NO_CHATS = "no_chats"
    NO_SPACE = "no_space"
    NOT_A_BACKUP = "not_a_backup"
    NO_ACCESS = "no_access"
    UNEXPECTED = "unexpected"


class EngineError(Exception):
    def __init__(self, problem: Problem, detail: str = "") -> None:
        super().__init__(detail or problem.value)
        self.problem = problem
        self.detail = detail
