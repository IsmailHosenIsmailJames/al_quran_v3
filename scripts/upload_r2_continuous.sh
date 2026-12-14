#!/usr/bin/env bash
set -euo pipefail

# Uploads the 6 Continuous Mode reciters (.m4a + surah_segments.json.txt + surahs_meta.json)
# to Cloudflare R2 (~3.20 GB total, fits well inside the 10 GB free tier).
#
# Prerequisites:
#   - wrangler CLI (`npm install -g wrangler` or `npx wrangler`) authenticated (`npx wrangler login`)
#     OR rclone configured with an `r2` remote (recommended for 684+ files parallel upload).
#
# Usage:
#   BUCKET_NAME=your-r2-bucket ./scripts/upload_r2_continuous.sh
#   # Or with rclone remote `r2`:
#   USE_RCLONE=1 RCLONE_REMOTE=r2 BUCKET_NAME=your-r2-bucket ./scripts/upload_r2_continuous.sh

BUCKET_NAME="${BUCKET_NAME:-}"
R2_PREFIX="${R2_PREFIX:-recitation}"
USE_RCLONE="${USE_RCLONE:-0}"
RCLONE_REMOTE="${RCLONE_REMOTE:-r2}"

if [[ -z "$BUCKET_NAME" ]]; then
  echo "Error: set BUCKET_NAME=<your-cloudflare-r2-bucket>" >&2
  exit 1
fi

SLUGS=(
  "mishari_rashid_alafasy_murattal"
  "abdur_rahman_as_sudais_murattal"
  "maher_al_muaiqly_murattal"
  "saad_al_ghamdi_murattal"
  "yasser_ad_dussary_murattal"
  "abdul_basit_abdus_samad_murattal"
)

AUDIO_ROOT="recitation/audio_compressed/aac_48k"
TS_ROOT="recitation/timestamps/timestamps"

for slug in "${SLUGS[@]}"; do
  echo "=== Uploading $slug ==="
  if [[ "$USE_RCLONE" == "1" ]]; then
    rclone copy "$AUDIO_ROOT/$slug" "$RCLONE_REMOTE:$BUCKET_NAME/$R2_PREFIX/audio/aac_48k/$slug" \
      --include "*.m4a" --transfers=16 --checkers=16 \
      --header-upload="Cache-Control: public, max-age=31536000, immutable"
    rclone copyto "$TS_ROOT/$slug/surah_segments.json.txt" \
      "$RCLONE_REMOTE:$BUCKET_NAME/$R2_PREFIX/timestamps/$slug/surah_segments.json.txt" \
      --header-upload="Cache-Control: public, max-age=604800"
    rclone copyto "$TS_ROOT/$slug/surahs_meta.json" \
      "$RCLONE_REMOTE:$BUCKET_NAME/$R2_PREFIX/timestamps/$slug/surahs_meta.json" \
      --header-upload="Cache-Control: public, max-age=604800"
  else
    for f in "$AUDIO_ROOT/$slug/"*.m4a; do
      base="$(basename "$f")"
      npx wrangler r2 object put "$BUCKET_NAME/$R2_PREFIX/audio/aac_48k/$slug/$base" \
        --file="$f" --content-type="audio/mp4" \
        --cache-control="public, max-age=31536000, immutable" --remote
    done
    npx wrangler r2 object put "$BUCKET_NAME/$R2_PREFIX/timestamps/$slug/surah_segments.json.txt" \
      --file="$TS_ROOT/$slug/surah_segments.json.txt" --content-type="text/plain; charset=utf-8" \
      --cache-control="public, max-age=604800" --remote
    npx wrangler r2 object put "$BUCKET_NAME/$R2_PREFIX/timestamps/$slug/surahs_meta.json" \
      --file="$TS_ROOT/$slug/surahs_meta.json" --content-type="application/json" \
      --cache-control="public, max-age=604800" --remote
  fi
done

echo "Done! All 6 reciters uploaded to $BUCKET_NAME/$R2_PREFIX"
