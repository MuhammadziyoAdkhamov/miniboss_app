# ishlatish: ph.sh nom [amal...]   amal: t:x,y  l:x,y(uzoq)  s:y1,y2(surish)  w:sek  k:KEY  i:matn
A="$LOCALAPPDATA/Android/Sdk/platform-tools/adb.exe"; D="$(cd "$(dirname "$0")" && pwd)"; n=$1; shift
DEV="${DEV:-$("$A" devices | awk 'NR==2{print $1}')}"
for a in "$@"; do v=${a#*:}; case $a in
 t:*) "$A" -s "$DEV" shell input tap ${v/,/ };;
 l:*) "$A" -s "$DEV" shell input swipe ${v/,/ } ${v/,/ } 900;;
 s:*) "$A" -s "$DEV" shell input swipe 540 ${v%,*} 540 ${v#*,} 400;;
 k:*) "$A" -s "$DEV" shell input keyevent $v;;
 i:*) "$A" -s "$DEV" shell input text "$v";;
 w:*) sleep $v; continue;; esac; sleep 1; done
"$A" -s "$DEV" exec-out screencap -p > "$D/$n.png"
python - "$(cygpath -w "$D/$n.png")" <<'P'
import sys; from PIL import Image
p=sys.argv[1]; im=Image.open(p).convert("RGB"); im.resize((540,1170)).save(p)
P
