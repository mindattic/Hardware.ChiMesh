"""Put the ChiMesh channel key (PSK) from the MindAttic Vault onto a USB node.

Called by provision-node.ps1; not meant to be run by hand. The `meshtastic`
command only takes a PSK as a command-line argument, which any other program on
the PC can read while it runs. This helper uses Meshtastic's Python API instead:
it reads the key from the Vault itself, so the key is never an argument, an
environment variable or a pipe, and it never prints the key.

Usage:  python channel_psk.py check|write|verify [--port COMx]

  check   the Vault holds a usable key and this Python has the meshtastic
          package. Opens no serial port.
  write   set channel 0's PSK to the Vault key (no write if it already matches).
  verify  read channel 0 back and compare it with the Vault key.

Exit codes: 0 ok, 2 usage, 10 no key in the Vault, 11 key unusable,
13 no meshtastic package in this Python, 14 node not readable,
15 the node's key is not the Vault key.
"""

import base64
import binascii
import contextlib
import hmac
import io
import json
import logging
import os
import sys

VAULT_NAME = "MindAttic:Vault:Tokens:chimeshPsk"
TOKEN = "chimeshPsk"

# Meshtastic's public default key. Its "simpleN" keys differ only in the last byte.
PUBLIC_KEY_PREFIX = base64.b64decode("1PG7OiApB1nwvP+rz05pAQ==")[:15]


class Failure(Exception):
    """A failure with a message that is safe to print."""

    def __init__(self, code, message):
        super().__init__(message)
        self.code = code


def vault_file():
    # Same rule as VaultPaths.RoamingRoot: the override is used verbatim.
    root = os.environ.get("MINDATTIC_VAULT_ROAMING_ROOT", "").strip()
    if not root:
        root = os.path.join(os.environ.get("APPDATA", ""), "MindAttic")
    return os.path.join(root, "Tokens", "tokens.json")


def read_key():
    path = vault_file()
    missing = Failure(
        10,
        f"no channel key in the Vault. Add a token named {TOKEN} ({VAULT_NAME}) in {path}, "
        "on the Vault app's Credentials tab under Tokens.",
    )
    try:
        with open(path, encoding="utf-8-sig") as handle:
            tokens = json.load(handle)
    except FileNotFoundError:
        raise missing from None
    except OSError:
        raise Failure(11, f"could not open {path}.") from None
    except ValueError:
        # Never pass on the parser's own error: it holds the file's text.
        raise Failure(11, f"{path} is not valid JSON.") from None

    value = None
    if isinstance(tokens, dict):
        # The Vault matches token names without regard to case.
        value = next((v for k, v in tokens.items() if k.lower() == TOKEN.lower()), None)
    if value is None or (isinstance(value, str) and not value.strip()):
        raise missing

    wanted = f"{VAULT_NAME} must be 32 random bytes (or 16) written as base64"
    if not isinstance(value, str):
        raise Failure(11, wanted + ".")
    text = value.strip()
    if text.startswith("base64:"):
        text = text[len("base64:"):]
    try:
        key = base64.b64decode(text, validate=True)
    except (binascii.Error, ValueError):
        raise Failure(11, wanted + "; it is not valid base64.") from None
    if len(key) not in (16, 32):
        raise Failure(11, f"{wanted}; it decodes to {len(key)} bytes.")
    if key[:15] == PUBLIC_KEY_PREFIX or len(set(key)) == 1:
        raise Failure(11, f"{VAULT_NAME} holds a publicly known key. Generate a random one.")
    return key


def load_meshtastic():
    try:
        import meshtastic.serial_interface as serial_interface
    except ImportError:
        raise Failure(
            13, "this Python has no meshtastic package. Run:  pip install --upgrade meshtastic"
        ) from None
    return serial_interface


@contextlib.contextmanager
def primary_channel(serial_interface, port):
    """Open the node and yield (node, channel 0)."""
    unreadable = Failure(
        14, "could not read the node's channels over USB. Check the cable, or name the port with -Port COMx."
    )
    interface = None
    # The library prints as it goes and its messages can include channel
    # settings, so everything it says is dropped.
    sink = io.StringIO()
    with contextlib.redirect_stdout(sink), contextlib.redirect_stderr(sink):
        try:
            try:
                interface = serial_interface.SerialInterface(devPath=port)
                # With no device found the constructor returns half-built, without
                # a localNode; with several it exits.
                node = interface.localNode
                channel = node.channels[0]
            except (Exception, SystemExit):
                raise unreadable from None
            yield node, channel
        finally:
            if interface is not None:
                with contextlib.suppress(Exception):
                    interface.close()


def write(serial_interface, port, key):
    with primary_channel(serial_interface, port) as (node, channel):
        if hmac.compare_digest(channel.settings.psk, key):
            return "the node already has the Vault's channel key"
        channel.settings.psk = key
        node.writeChannel(0)
    return "channel key sent to the node"


def verify(serial_interface, port, key):
    with primary_channel(serial_interface, port) as (_, channel):
        matches = hmac.compare_digest(channel.settings.psk, key)
    if not matches:
        raise Failure(15, "channel 0's key on the node is NOT the Vault's key.")
    return "channel 0's key read back and matches the Vault"


def main(argv):
    logging.disable(logging.CRITICAL)
    action = argv[0] if argv else ""
    options = argv[1:]
    if action not in ("check", "write", "verify") or (
        options and (len(options) != 2 or options[0] != "--port")
    ):
        raise Failure(2, "usage: channel_psk.py check|write|verify [--port COMx]")
    port = options[1] if options else None

    # The package first: provision-node.ps1 uses 13 to try the next Python.
    serial_interface = load_meshtastic()
    key = read_key()
    if action == "check":
        return "the Vault has a channel key"
    return (write if action == "write" else verify)(serial_interface, port, key)


if __name__ == "__main__":
    try:
        print(main(sys.argv[1:]))
    except Failure as failure:
        print(failure)
        sys.exit(failure.code)
    except Exception as error:  # pylint: disable=broad-except
        # The type only: an error's text or traceback could carry the key.
        print(f"channel key step failed ({type(error).__name__}).")
        sys.exit(14)
