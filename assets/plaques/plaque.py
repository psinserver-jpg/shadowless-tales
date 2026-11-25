import sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
font_path, out_dir = sys.argv[1], sys.argv[2]
W,H=1200,400
def plaque(text,name):
    img=Image.new('RGB',(W,H),(0,0,0))
    d=ImageDraw.Draw(img)
    # Frame: dark red outer rim, green band, a run of small white-and-red dancheong lozenges, gold fillet.
    d.rectangle([0,0,W-1,H-1],fill=(92,34,26))
    d.rectangle([14,14,W-15,H-15],fill=(38,84,72))
    step=26
    for x in range(30,W-30,step):
        for y in (21,H-22):
            d.ellipse([x-7,y-5,x+7,y+5],fill=(206,196,170)); d.ellipse([x-3,y-2,x+3,y+2],fill=(160,48,36))
    for y in range(44,H-40,step):
        for x in (21,W-22):
            d.ellipse([x-5,y-7,x+5,y+7],fill=(206,196,170)); d.ellipse([x-2,y-3,x+2,y+3],fill=(160,48,36))
    d.rectangle([32,32,W-33,H-33],fill=(176,130,58))
    d.rectangle([38,38,W-39,H-39],fill=(20,18,17))
    # Letters, right to left as on a real hyeonpan: the first character sits at the right.
    f=ImageFont.truetype(font_path,250)
    chars=list(text)[::-1]
    slot=(W-120)/len(chars)
    glyphs=Image.new('L',(W,H),0); g=ImageDraw.Draw(glyphs)
    for i,ch in enumerate(chars):
        cx=60+slot*(i+.5); 
        box=g.textbbox((0,0),ch,font=f)
        g.text((cx-(box[0]+box[2])/2,H/2-(box[1]+box[3])/2),ch,font=f,fill=255,stroke_width=2,stroke_fill=255)
    shade=Image.new('RGB',(W,H),(70,48,18))
    img.paste(shade,(5,5),glyphs.filter(ImageFilter.GaussianBlur(2)))
    gold=Image.new('RGB',(W,H),(0,0,0)); gd=ImageDraw.Draw(gold)
    for y in range(H):  # a little sheen from top to bottom on the gilt
        t=y/H; gd.line([(0,y),(W,y)],fill=(int(236-40*t),int(196-46*t),int(104-40*t)))
    img.paste(gold,(0,0),glyphs)
    img.save(f'{out_dir}/{name}.png')
for text,name in [('光化門','gwanghwamun'),('勤政殿','geunjeongjeon'),('思政門','sajeongmun')]:plaque(text,name)
