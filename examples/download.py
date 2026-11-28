# Get a YouTube download link with the FAK LABS YouTube Download API.
# Run: python3 download.py
# No API key needed. Requires: requests (pip install requests)

import requests

API = "https://youtube-download-api.14-14.workers.dev"


def get_download(video_url, fmt="mp3", quality=None):
    params = {"url": video_url, "format": fmt}
    if quality:
        params["quality"] = quality
    res = requests.get(API, params=params, timeout=120)
    data = res.json()
    if not data["success"]:
        raise SystemExit(f"HTTP {res.status_code}: {data['error']}")
    return data


if __name__ == "__main__":
    data = get_download(
        "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
        fmt="mp3",
        quality="320",
    )
    print("Title:    ", data["title"])
    print("Download: ", data["downloadUrl"])
    print("Thumbnail:", data["thumbnail"])
    print("Expires:  ", data["expiresAt"])
