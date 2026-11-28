# YouTube Download API — How to Use

A free API by **FAK LABS** that turns a YouTube link into a direct download link for MP3 audio or MP4 video. No API key, no login — just a `GET` request.

- **Base URL:** `https://youtube-download-api.14-14.workers.dev/`
- **Website:** https://faizankhichi.me/
- **Downloader:** https://zorasave.faizankhichi.me/

---

## Quick start

```bash
curl "https://youtube-download-api.14-14.workers.dev/?url=https://www.youtube.com/watch?v=dQw4w9WgXcQ&format=mp3"
```

Response:

```json
{
  "success": true,
  "title": "Unknown",
  "downloadUrl": "https://youtube-download-api.14-14.workers.dev/dl?u=...&exp=1795881129&sig=...&v=dQw4w9WgXcQ&f=mp3&k=dl",
  "format": "mp3",
  "quality": "128",
  "videoId": "dQw4w9WgXcQ",
  "thumbnail": "https://youtube-download-api.14-14.workers.dev/dl?u=...&exp=1795881129&sig=...&v=dQw4w9WgXcQ&f=jpg&k=thumb",
  "directUrl": "https://youtube-download-api.14-14.workers.dev/dl?u=...&exp=1795881129&sig=...&v=dQw4w9WgXcQ&f=mp3&k=dl",
  "expiresAt": "2026-11-28T15:52:09.000Z",
  "expiresInSeconds": 10800,
  "websiteUrl": "https://faizankhichi.me/",
  "downloaderUrl": "https://zorasave.faizankhichi.me/"
}
```

Then download the file with the `downloadUrl`:

```bash
curl -L -o "song.mp3" "<downloadUrl>"
```

---

## Endpoints

| Method | Endpoint | What it does |
| ------ | -------- | ------------ |
| `GET` | `/?url=<YouTube link>&format=mp3\|mp4&quality=<quality>` | Get a download link for a video |
| `GET` | `/health` | Check the API is up (`{"status":"ok", ...}`) |
| `GET` | `/dl?...` | The signed download link itself (returned by `/`, not called directly) |

---

## Parameters (`GET /`)

| Parameter | Required | Default | Notes |
| --------- | -------- | ------- | ----- |
| `url` | Yes | — | Any YouTube link: `watch?v=`, `youtu.be/`, `/shorts/`, `/embed/`, `/live/` |
| `format` | No | `mp3` | `mp3` for audio, `mp4` for video |
| `quality` | No | `128` for mp3, `720` for mp4 | mp3: `128`, `320` · mp4: `360`, `480`, `720`, `1080` |

Examples:

```bash
# MP3 audio, best quality
curl "https://youtube-download-api.14-14.workers.dev/?url=https://www.youtube.com/watch?v=dQw4w9WgXcQ&format=mp3&quality=320"

# MP4 video, 1080p
curl "https://youtube-download-api.14-14.workers.dev/?url=https://youtu.be/dQw4w9WgXcQ&format=mp4&quality=1080"

# A Short
curl "https://youtube-download-api.14-14.workers.dev/?url=https://www.youtube.com/shorts/dQw4w9WgXcQ&format=mp3"
```

---

## Response fields

| Field | Meaning |
| ----- | ------- |
| `success` | `true` when a download link was found |
| `title` | Video title (sometimes `"Unknown"` — the file still downloads fine) |
| `downloadUrl` | Signed link to the file — use this to download |
| `directUrl` | Same signed link as `downloadUrl` |
| `thumbnail` | Signed link to the video thumbnail image |
| `format`, `quality` | The format and quality you asked for |
| `videoId` | The 11-character YouTube video ID |
| `expiresAt`, `expiresInSeconds` | When the signed links stop working (3 hours / `10800` seconds) |
| `websiteUrl`, `downloaderUrl` | FAK LABS website and the ZoraSave downloader |

Response headers on every reply include `X-Powered-By: FAK LABS`, `X-Website` and `X-Downloader`.

---

## Signed links expire after 3 hours

Every URL in the response is signed and stops working after **3 hours**. If a download fails with `410 Download link expired`, just call the API again for the same video to get a fresh link. Always fetch a fresh link right before downloading — don't store links for later.

When you save a file, the suggested filename is branded, for example `FAK LABS - dQw4w9WgXcQ.mp3` (or `FAK LABS - <title>.mp3` when the title is known).

---

## Caching

Repeat requests for the same video, format and quality are served from a 1-hour cache instead of fetching again. Check the `X-Cache` response header: `HIT` means it came from the cache, `MISS` means it was fetched fresh. A cached link always has at least 2 hours left on it, because the cache lives 1 hour and the links live 3.

---

## Rate limits

Fair-use limits per IP address — normal use will never hit them:

| Where | Limit |
| ----- | ----- |
| Download API (`GET /`) | **60 requests per minute** and **300 per hour** |
| File downloads (`/dl`) | **120 requests per minute** |

Every response carries `X-RateLimit-Limit`, `X-RateLimit-Remaining` and `X-RateLimit-Reset` headers so you can see your remaining budget. Over the limit you get:

```json
{
  "success": false,
  "error": "Too many requests. Please slow down and try again in a moment.",
  "retryAfterSeconds": 23
}
```

HTTP `429`, with a `Retry-After` header. Wait that many seconds and try again.

---

## Errors

| Status | Meaning | What to do |
| ------ | ------- | ---------- |
| `400` | Missing `?url=` or the link isn't a valid YouTube URL | Fix the `url` parameter |
| `429` | Rate limit hit | Wait `retryAfterSeconds` and retry |
| `503` | The video couldn't be downloaded right now (`"All download sources failed"`) | Try again later, or try a different video |
| `403` (`/dl`) | Bad signature on the download link | Get a fresh link from the API |
| `410` (`/dl`) | Download link expired (3 hours passed) | Get a fresh link from the API |
| `502` (`/dl`) | The file couldn't be fetched | Get a fresh link from the API |

---

## Code examples

Runnable examples live in [`examples/`](examples/):

**JavaScript** — [`examples/download.js`](examples/download.js):

```js
const api = "https://youtube-download-api.14-14.workers.dev";
const res = await fetch(`${api}/?url=${encodeURIComponent("https://www.youtube.com/watch?v=dQw4w9WgXcQ")}&format=mp3`);
const data = await res.json();
if (!data.success) throw new Error(data.error);
console.log("Download:", data.downloadUrl);
console.log("Expires:", data.expiresAt);
```

**Python** — [`examples/download.py`](examples/download.py):

```python
import requests

api = "https://youtube-download-api.14-14.workers.dev"
data = requests.get(api, params={
    "url": "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
    "format": "mp3",
}).json()
if not data["success"]:
    raise SystemExit(data["error"])
print("Download:", data["downloadUrl"])
print("Expires:", data["expiresAt"])
```

**cURL** — [`examples/download.sh`](examples/download.sh):

```bash
API="https://youtube-download-api.14-14.workers.dev"
URL=$(curl -s "$API/?url=https://www.youtube.com/watch?v=dQw4w9WgXcQ&format=mp3" \
  | python3 -c "import json,sys; print(json.load(sys.stdin)['downloadUrl'])")
curl -L -o "FAK LABS - dQw4w9WgXcQ.mp3" "$URL"
```

---

## Tips

- **Always fetch a fresh link before downloading.** Links expire after 3 hours.
- **Handle `503` with a retry.** Some videos fail temporarily — wait a bit and ask again.
- **Watch the `429`.** If you build something on this API, read `X-RateLimit-Remaining` and back off when it gets low.
- **The title can be `"Unknown"`.** The download still works; the filename just falls back to the video ID.

---

## License

MIT — see [LICENSE](LICENSE). Made by [FAK LABS](https://faizankhichi.me/).
