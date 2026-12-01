# Renders the built-in Dhikr Arabic text to MIP-safe bitmaps (4 grey levels, transparent background).
# Requires Pillow with libraqm (Arabic shaping) and the Noto Naskh Arabic font (SIL OFL, see docs/fonts/).
# Usage (library set):  python3 scripts/render_arabic.py 30 190 resources/drawables
# Usage (counter set):  python3 scripts/render_arabic.py 24 170 resources/drawables ct_ plain
# Usage (paused set):   python3 scripts/render_arabic.py 24 170 resources/drawables cd_ dim
# Styles: plain = white on transparent (for black backgrounds); pill = blended onto the
# pill green 0x005500 using palette colours; dim = greys up to 0xAA (paused screens).
from PIL import Image, ImageDraw, ImageFont
import sys, json
import os
FONT=os.environ.get("ARABIC_FONT", os.path.expanduser("~/fonts/NotoNaskhArabic.ttf"))
PHRASES = {
 "subhanallah":   "سُبْحَانَ اللَّهِ",
 "alhamdulillah": "الْحَمْدُ لِلَّهِ",
 "allahuakbar":   "اللَّهُ أَكْبَرُ",
 "astaghfirullah":"أَسْتَغْفِرُ اللَّهَ",
 "tahlil":        "لَا إِلَٰهَ إِلَّا اللَّهُ",
 "tasbihhamd":    "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ",
 "salawat":       "اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ",
}
LEVELS=[0x00,0x55,0xAA,0xFF]
PILL_GREEN=(0,85,0)
def snap(c): return min(LEVELS,key=lambda L:abs(L-c))
def render(text, size, maxw, style="plain"):
    font=ImageFont.truetype(FONT,size,layout_engine=ImageFont.Layout.RAQM)
    # shrink until it fits the width
    while True:
        l,t,r,b=font.getbbox(text,direction="rtl",language="ar")
        if r-l<=maxw or size<=10: break
        size-=1; font=ImageFont.truetype(FONT,size,layout_engine=ImageFont.Layout.RAQM)
    w,h=r-l+4,b-t+4
    img=Image.new("L",(w,h),0); d=ImageDraw.Draw(img)
    d.text((2-l,2-t),text,font=font,fill=255,direction="rtl",language="ar")
    # quantise to MIP greys; black becomes transparent
    out=Image.new("RGBA",(w,h),(0,0,0,0)); px=img.load(); op=out.load()
    for y in range(h):
        for x in range(w):
            raw=px[x,y]
            if style=="pill":
                if snap(raw)==0: continue
                a=raw/255.0
                op[x,y]=tuple(snap(round(g*(1-a)+255*a)) for g in PILL_GREEN)+(255,)
            elif style=="dim":
                v=snap(round(raw*0xAA/255))
                if v: op[x,y]=(v,v,v,255)
            else:
                v=snap(raw)
                if v: op[x,y]=(v,v,v,255)
    return out,size
if __name__=="__main__":
    size=int(sys.argv[1]); maxw=int(sys.argv[2]); outdir=sys.argv[3]
    prefix=sys.argv[4] if len(sys.argv)>4 else ""
    style=sys.argv[5] if len(sys.argv)>5 else "plain"
    import os; os.makedirs(outdir,exist_ok=True)
    meta={}
    for k,t in PHRASES.items():
        im,s=render(t,size,maxw,style); im.save(f"{outdir}/arabic_{prefix}{k}.png"); meta[k]=(im.size,s)
    print(json.dumps(meta))
