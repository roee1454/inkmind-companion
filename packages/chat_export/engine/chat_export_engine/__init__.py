"""Gets the WhatsApp chats out of an iPhone and writes them as one past-chats file."""

import os

__version__ = "1.0.0"

# Whatsapp-Chat-Exporter draws progress bars on the terminal, and reads this when it is imported.
os.environ.setdefault("TQDM_DISABLE", "1")
