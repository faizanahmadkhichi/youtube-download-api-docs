// Get a YouTube download link with the FAK LABS YouTube Download API.
// Run: node download.js
// No API key needed.

const api = "https://youtube-download-api.14-14.workers.dev";

async function getDownload(videoUrl, format = "mp3", quality) {
  const params = new URLSearchParams({ url: videoUrl, format });
  if (quality) params.set("quality", quality);
  const res = await fetch(`${api}/?${params}`);
  const data = await res.json();
  if (!data.success) {
    throw new Error(`HTTP ${res.status}: ${data.error}`);
  }
  return data;
}

(async () => {
  const data = await getDownload(
    "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
    "mp3",
    "320"
  );
  console.log("Title:      ", data.title);
  console.log("Download:   ", data.downloadUrl);
  console.log("Thumbnail:  ", data.thumbnail);
  console.log("Expires:    ", data.expiresAt);
  console.log("Cache:       repeat requests within 1h come from cache");
})();
