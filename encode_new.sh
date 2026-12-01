#!/bin/bash
# 把 成品影片/新版_可可老師/ 的成片轉成網頁用 720p（videos/<冊小寫><課>.mp4，例 d1-1.mp4）並擷取封面（posters/）。
#   bash encode_new.sh           全部（只轉比網頁版新的）
#   bash encode_new.sh C         只轉 C 冊
#   bash encode_new.sh D 1-3 2-4 只轉 D冊1-3、2-4（強制重轉）
# 每一課網頁上只留最新一版（同名覆蓋）。轉完要到 index.html 的 BOOKS 改該冊 updated 日期，再 git commit / push。
SRC="/c/Users/LENOVO/Desktop/KIBO影片製作/成品影片/新版_可可老師"
OUT="/c/Users/LENOVO/Desktop/KIBO影片製作/成品影片網頁"
BOOK="${1:-[A-D]}"; shift; ONLY=" $* "
mkdir -p "$OUT/videos" "$OUT/posters"
for f in "$SRC"/${BOOK}冊*.mp4; do
  [ -f "$f" ] || continue
  base=$(basename "$f" .mp4); n=$(echo "$base" | sed -E 's/^[A-D]冊([0-9])-([0-9]).*/\1-\2/')
  id=$(echo "${base:0:1}" | tr 'A-D' 'a-d')$n; o="$OUT/videos/$id.mp4"
  if [ "$ONLY" != "  " ]; then [[ "$ONLY" == *" $n "* ]] || continue
  elif [ -f "$o" ] && [ "$o" -nt "$f" ]; then continue; fi
  ffmpeg -hide_banner -loglevel error -y -i "$f" -vf "scale=-2:720" -c:v libx264 -preset medium -crf 24 -maxrate 1300k -bufsize 2600k \
    -pix_fmt yuv420p -c:a aac -b:a 96k -movflags +faststart "$OUT/videos/$id.tmp.mp4" && mv -f "$OUT/videos/$id.tmp.mp4" "$o"
  ffmpeg -hide_banner -loglevel error -y -ss 16 -i "$f" -frames:v 1 -vf "scale=640:-2" -q:v 4 "$OUT/posters/$id.jpg"
  echo "$id $(ffprobe -v error -show_entries format=duration -of csv=p=0 "$o")"
done
echo ALL_DONE
