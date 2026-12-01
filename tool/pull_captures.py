"""Fetch PNG files rendered by Flutter on an Android device."""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import sys
import time
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen


def main(base_url):
    root = Path(__file__).resolve().parent.parent
    screens = json.loads((root / "assets/design/catalog.json").read_text(encoding="utf-8"))
    expected = [
        f"{theme}/{item['key']}.png" for theme in ("light", "dark") for item in screens
    ]
    for attempt in range(140):
        try:
            with urlopen(f"{base_url}/done.json", timeout=3) as reply:
                receipt = json.load(reply)
            break
        except (HTTPError, URLError, OSError, json.JSONDecodeError):
            if attempt % 10 == 9:
                print("Waiting for Flutter to finish rendering.", flush=True)
            time.sleep(3)
    else:
        raise TimeoutError("Timed out waiting for Android screenshots.")

    if receipt["captured"] != len(expected) or receipt["errors"]:
        raise RuntimeError(f"Android capture failed: {receipt}")

    def download(name):
        with urlopen(f"{base_url}/{name}", timeout=15) as reply:
            data = reply.read()
        if not data.startswith(b"\x89PNG\r\n\x1a\n"):
            raise ValueError(f"Invalid PNG for {name}")
        destination = root / "docs/screenshots" / name
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_bytes(data)

    with ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(download, expected))

    with urlopen(Request(f"{base_url}/captures", method="DELETE"), timeout=15):
        pass
    print(f"Saved {len(expected)} Flutter screenshots.")


if __name__ == "__main__":
    main(sys.argv[1])
