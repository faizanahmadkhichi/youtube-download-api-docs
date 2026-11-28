#!/usr/bin/env bash
# Get a YouTube download link with the FAK LABS YouTube Download API.
# Run: bash download.sh
# No API key needed.

API="https://youtube-download-api.14-14.workers.dev"
VIDEO="https://www.youtube.com/watch?v=dQw4w9WgXcQ"

# 1. Ask the API for a download link (MP3, 320kbps).
JSON=$(curl -s "$API/?url=$VIDEO&format=mp3&quality=320")

# 2. Pull the signed download URL out of the JSON.
URL=$(printf '%s' "$JSON" | python3 -c "import json,sys; print(json.load(sys.stdin)['downloadUrl'])")
TITLE=$(printf '%s' "$JSON" | python3 -c "import json,sys; print(json.load(sys.stdin).get('title') or 'download')")

# 3. Download the file. Links expire after 3 hours, so fetch fresh each time.
curl -L -o "FAK LABS - $TITLE.mp3" "$URL"
echo "Saved: FAK LABS - $TITLE.mp3"
