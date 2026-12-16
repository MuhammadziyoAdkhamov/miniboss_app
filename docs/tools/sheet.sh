# sheet.sh chiqish nom1 nom2 ...
D="$(cd "$(dirname "$0")" && pwd)"; cd "$D"; out=$1; shift
python -c "
import sys; from PIL import Image
ims=[Image.open(n+'.png') for n in sys.argv[1:]]
c=Image.new('RGB',(540*len(ims),1170))
[c.paste(x,(540*i,0)) for i,x in enumerate(ims)]
c.save('$out.png')" "$@"
