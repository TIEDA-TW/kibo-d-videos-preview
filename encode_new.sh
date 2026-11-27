#!/bin/bash
# 把 成品影片/新版_可可老師/*.mp4 轉成網頁用 720p（videos/new），並擷取封面（posters/new）
SRC="/c/Users/LENOVO/Desktop/KIBO影片製作/成品影片/新版_可可老師"
OUT="/c/Users/LENOVO/Desktop/KIBO影片製作/成品影片網頁"
for f in "$SRC"/*.mp4; do
  base=$(basename "$f" .mp4); id=$(echo "$base" | sed -E 's/^D冊([0-9])-([0-9]).*/d\1-\2/')
  ffmpeg -hide_banner -loglevel error -y -i "$f" -vf "scale=-2:720" -c:v libx264 -preset medium -crf 24 -maxrate 1300k -bufsize 2600k \
    -pix_fmt yuv420p -c:a aac -b:a 96k -movflags +faststart "$OUT/videos/new/$id.tmp.mp4" && mv "$OUT/videos/new/$id.tmp.mp4" "$OUT/videos/new/$id.mp4"
  ffmpeg -hide_banner -loglevel error -y -ss 6 -i "$f" -frames:v 1 -vf "scale=640:-2" -q:v 4 "$OUT/posters/new/$id.jpg"
  echo "$id $(ffprobe -v error -show_entries format=duration -of csv=p=0 "$OUT/videos/new/$id.mp4")"
done
echo ALL_DONE
