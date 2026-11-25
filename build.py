"""Build the editable studio place using Python's standard library."""
from pathlib import Path
from math import sin, cos, radians, pi, atan2, degrees, hypot, ceil
from random import Random
import xml.etree.ElementTree as E

ROOT = Path(__file__).resolve().parent
doc = E.Element('roblox', version='4')
rng = Random(309)
def prop(obj, typ, key, val):
    e = E.SubElement(obj.find('Properties'), typ, name=key)
    if isinstance(val, dict):
        for k,v in val.items(): E.SubElement(e,k).text = str(v)
    else: e.text = str(val)
    return e
def item(parent, cls, name):
    obj = E.SubElement(parent,'Item',{'class':cls})
    E.SubElement(obj,'Properties')
    prop(obj,'string','Name',name)
    return obj
def vec(x,y,z): return dict(X=x,Y=y,Z=z)
def frame(x,y,z,yaw=0,tilt=0):
    a,b=radians(yaw),radians(tilt)
    return dict(X=x,Y=y,Z=z,R00=cos(a)*cos(b),R01=-cos(a)*sin(b),R02=sin(a),R10=sin(b),R11=cos(b),R12=0,R20=-sin(a)*cos(b),R21=sin(a)*sin(b),R22=cos(a))
def color(code):
    return {k:int(code[n:n+2],16)/255 for k,n in zip('RGB',(0,2,4))}
M={'wood':512,'plank':528,'slate':800,'stone':816,'brick':848,'metal':1088,'neon':288,'grass':1280,'sand':1296,'smooth':272,'fabric':1312,'glass':1568,'rust':1040,'cobble':880,'mud':1344,'pebble':864,'marble':784,'limestone':821}
def part(name,x,y,z,w,h,d,c,mat='wood',yaw=0,tilt=0,solid=True,cls='Part',shape=None):
    p=item(group,cls,name)
    prop(p,'bool','Anchored','true')
    prop(p,'bool','CanCollide',str(solid).lower())
    prop(p,'bool','CanQuery',str(solid).lower())
    prop(p,'Vector3','size',vec(w,h,d))
    prop(p,'CoordinateFrame','CFrame',frame(ox+x,y,z,yaw,tilt))
    prop(p,'Color3uint8','Color3uint8',int('ff'+c,16))
    prop(p,'token','Material',M[mat])
    prop(p,'token','TopSurface',0);prop(p,'token','BottomSurface',0)
    if shape is not None:prop(p,'token','shape',shape)
    return p
def beam(name,start,end,width,c,mat='wood',depth=None,round_bar=False):
    x,y,z=start
    dx,dy,dz=(v-u for u,v in zip(start,end))
    length=hypot(dx,dy,dz)
    return part(name,x+dx/2,y+dy/2,z+dz/2,length,width,depth or width,c,mat,
                -degrees(atan2(dz,dx)),degrees(atan2(dy,hypot(dx,dz))),
                solid=False,shape=2 if round_bar else None)
def rod(name,a,b,width,c,mat='wood'):
    return beam(name,a,b,width,c,mat,round_bar=True)
def glass(name,x,y,z,w,h,d,opacity=.48):
    p=part(name,x,y,z,w,h,d,'91A7A5','glass',solid=False)
    prop(p,'float','Transparency',1-opacity)
    prop(p,'float','Reflectance',.14)
    return p
def lamp(p,c='FFC483',distance=22,bright=1.4):
    l=item(p,'PointLight','Lantern light');prop(l,'bool','Shadows','true');prop(l,'Color3','Color',color(c));prop(l,'float','Range',distance);prop(l,'float','Brightness',bright)
def lantern(x,z,height=7):
    part('Lantern footing',x,0.28,z,1.5,.56,1.5,'525358','stone')
    part('Lantern post',x,height/2,z,.42,height,.42,'4D342E')
    p=part('Paper lantern',x,height,z,1.6,2.15,1.6,'FFB875','neon',solid=False); lamp(p)
    for y in [height-1.1,height, height+1.1]:part('Lantern trim',x,y,z,1.8,.16,1.8,'482E2D',solid=False)
    for s in [-.73,.73]:
        for t in [-.73,.73]:part('Lantern ribs',x+s,height,z+t,.09,2.2,.09,'684235',solid=False)
def sign(name,txt,x,y,z,w,h,bg='293B3C',fg='F2DAA9',yaw=180):
    p=part(name,x,y,z,w,h,.22,bg,yaw=yaw,solid=False)
    for face in [5,2]:
        g=item(p,'SurfaceGui','Sign face');prop(g,'token','Face',face);prop(g,'Vector2','CanvasSize',dict(X=round(w*66),Y=round(h*66)))
        label=item(g,'TextLabel','Lettering');prop(label,'UDim2','Size',dict(XS=.94,XO=0,YS=.91,YO=0));prop(label,'UDim2','Position',dict(XS=.03,XO=0,YS=.045,YO=0))
        prop(label,'bool','AutoLocalize','false');prop(label,'float','BackgroundTransparency',1);prop(label,'bool','TextScaled','true');prop(label,'bool','TextWrapped','true');prop(label,'token','Font',2)
        prop(label,'string','Text',txt);prop(label,'Color3','TextColor3',color(fg))
    return p
PLAQUES={'光化門':'77385524178222','勤政殿':'81415918908515','思政門':'109888169906478'}
def plaque(text,x,y,z,w,h,yaw=180):
    # A hyeonpan: gilt hanja on black inside a painted frame, from an image (Roblox has no brush script).
    p=part('Hyeonpan '+text,x,y,z,w,h,.3,'141211',yaw=yaw)
    for face in [5,2]:
        d=item(p,'Decal','Hyeonpan face');prop(d,'token','Face',face)
        prop(d,'Content','Texture',{'url':'rbxassetid://'+PLAQUES[text]})
    return p
def interaction(p,key,title,action):
    q=item(p,'ProximityPrompt',key);prop(q,'bool','AutoLocalize','false');prop(q,'string','ObjectText',title);prop(q,'string','ActionText',action)
    prop(q,'float','HoldDuration',.35);prop(q,'token','Style',1);prop(q,'float','MaxActivationDistance',9);prop(q,'bool','RequiresLineOfSight','false')
def note(key,x,y,z,yaw=0):
    # A scrap of paper that can be read; the text lives in Chapters.notes.
    p=part('Note',x,y,z,.9,.04,1.2,'DCD2B6','smooth',yaw=yaw,solid=False)
    part('Note ink',x,y+.025,z,.6,.01,.8,'4A4037','smooth',yaw=yaw,solid=False)
    interaction(p,key,'쪽지','읽기')
    return p
def hidespot(kind,x,z,yaw):
    # A place to hide. The prompt part faces out along its LookVector; the director uses that to let you out.
    if kind=='wardrobe':
        body=part('Hiding place',x,3.3,z,3.2,6.6,2.0,'5B3A2A','wood',yaw=yaw)
        a=radians(yaw);fx,fz=-sin(a),-cos(a);rx,rz=cos(a),-sin(a)
        for k in [-1,1]:
            part('Wardrobe door',x+fx*1.02+rx*k*.78,3.4,z+fz*1.02+rz*k*.78,1.5,5.8,.06,'6E4632','wood',yaw=yaw,solid=False)
            part('Brass pull',x+fx*1.07+rx*k*.15,3.6,z+fz*1.07+rz*k*.15,.08,.5,.05,'B08C4A','metal',yaw=yaw,solid=False)
        for y in [4.6,4.9,5.2]:part('Vent slat',x+fx*1.06,y,z+fz*1.06,2.6,.06,.04,'1A120E','wood',yaw=yaw,solid=False)
        label,action='옷장','숨기'
    elif kind=='locker':
        body=part('Hiding place',x,3.6,z,2.0,7.2,1.8,'52605A','metal',yaw=yaw)
        a=radians(yaw);fx,fz=-sin(a),-cos(a)
        part('Locker door',x+fx*.92,3.6,z+fz*.92,1.8,7.0,.05,'5E6D66','metal',yaw=yaw,solid=False)
        for y in [6.1,6.35,6.6]:part('Vent slat',x+fx*.96,y,z+fz*.96,1.2,.08,.04,'161A19','metal',yaw=yaw,solid=False)
        sign('Locker label','청소함',x+fx*.98,5.3,z+fz*.98,1.3,.35,'D8D0B6','2E2A26',yaw=yaw+180)
        label,action='청소 도구함','숨기'
    else:
        body=part('Hiding place',x,3.4,z,4.2,6.6,.12,'4B3A3A','fabric',yaw=yaw,solid=False)
        rod('Curtain rail',(x,6.8,z-2.2),(x,6.8,z+2.2),.08,'8E9186','metal')
        label,action='커튼','뒤에 숨기'
    interaction(body,'Hide',label,action)
    return body
def ground(w,d,c,mat='grass'): part('Ground',0,-1,0,w,2,d,c,mat)
def wall(name,x,z,w,d,h,c='56575A'):part(name,x,h/2,z,w,h,d,c,'stone')
def bounds(w,d,h=9):
    for z in [-d/2,d/2]:wall('Boundary wall',0,z,w,1,h)
    for x in [-w/2,w/2]:wall('Boundary wall',x,0,1,d,h)
def roof(x,y,z,w,d,k=1,paint=False):
    # Each tiled course follows two pitches. The outer courses turn up at the gable ends.
    # k scales the tiles themselves, so a monumental roof keeps its proportions without thousands of parts.
    rise=d*.18
    bays=ceil(w/(.94*k))
    spacing=w/bays
    for side in [-1,1]:
        for j in range(bays):
            dx=-w/2+(j+.5)*spacing
            lift=(abs(dx)/(w*.5))**8*.83*k
            profile=[(0,y+rise+.56*k),(.54,y+1.04*k+lift*.35),(1,y+.42*k+lift)]
            for n in range(2):
                t0,h0=profile[n];t1,h1=profile[n+1]
                z0=z+side*d*.5*t0;z1=z+side*d*.5*t1
                beam('Pan tile',(x+dx,h0,z0),(x+dx,h1,z1),.27*k,'414A4B','slate',spacing+.06*k)
                rod('Cover tile',(x+dx+spacing*.43,h0+.18*k,z0),(x+dx+spacing*.43,h1+.18*k,z1),.30*k,'58605F','slate')
            if j%2==0:
                # Palace rafters are painted (단청): green shafts, and each end a gold-ringed disc.
                tip=(x+dx,y+.12*k+lift,z+side*d*.51)
                rod('Rafter',(x+dx,y+.28*k,z+side*d*.27),tip,.34*k,'2F5D50' if paint else '8D7760')
                if paint:
                    ex,ey,ez=tip
                    rod('Rafter end',(ex,ey-.012*k,ez-side*.02),(ex,ey,ez+side*.06*k),.4*k,'C9A64A','smooth')
                    rod('Rafter end',(ex,ey,ez+side*.06*k),(ex,ey+.004*k,ez+side*.09*k),.22*k,'B5473A','smooth')
    rod('Ridge cap',(x-w*.51,y+rise+.85*k,z),(x+w*.51,y+rise+.85*k,z),.78*k,'69706D','slate')
    for side in [-1,1]:
        rod('Gable ornament',(x+side*w*.49,y+rise+.78*k,z),(x+side*w*.525,y+rise+1.35*k,z),.58*k,'626967','slate')
def pavilion(x,z,w,d,y=7.4):
    for dx in [-w*.40,w*.40]:
        for dz in [-d*.38,d*.38]:
            part('Foundation stone',x+dx,.36,z+dz,1.44,.72,1.44,'86847C','stone')
            rod('Lacquered pillar',(x+dx,.55,z+dz),(x+dx,y,z+dz),.92,'674B3B')
            part('Column cap',x+dx,y-.75,z+dz,1.55,.52,1.35,'6F5644')
            part('Bracket block',x+dx,y-.40,z+dz,2.15,.27,1.48,'85735A')
    for side in [-1,1]:
        part('Eave purlin',x,y-.1,z+side*d*.38,w,.66,.58,'70573F')
        part('Crossbeam',x+side*w*.4,y-.2,z,.68,.64,d,'79664D')
    for dx in [-w*.38,0,w*.38]:
        for side in [-1,1]:
            rod('Roof truss',(x+dx,y,z+side*d*.46),(x+dx,y+d*.18+.4,z),.42,'69533E')
    roof(x,y,z,w+2,d+2)
def bench(x,z):
    part('Bench',x,1.6,z,7,.4,1.8,'805A45','plank')
    part('Backrest',x,2.5,z+.84,7,1.7,.25,'684D40')
    for dx in [-2.5,2.5]:part('Bench leg',x+dx,.75,z,.4,1.5,1.2,'454B4E','metal')
def tree(x,z,s):
    # Bare winter crowns show through moonlight, with a few wind-bent pines among them.
    bark=rng.choice(['4F4841','595048','4A433D'])
    pine=rng.random()<.31
    bend=rng.uniform(-1.35,1.35)*s
    for start,end,thick in [((x,0,z),(x+.4*s,4*s,z),.69),((x+.4*s,4*s,z),(x+bend,8.2*s,z+.42*s),.45)]:
        rod('Trunk',start,end,thick*s,bark)
    for j in range(5):
        a=j*2.4+rng.uniform(-.35,.35)
        y=(3.3+j*.95)*s
        tip=(x+bend+cos(a)*(3.8-j*.37)*s,y+(2.1 if pine else 2.8)*s,z+sin(a)*3.1*s)
        rod('Bough',(x+.33*bend,y,z),tip,.24*s,bark)
        for side in [-1,1]:
            end=(tip[0]+cos(a+side*.8)*1.35*s,tip[1]+(1 if pine else 2.1)*s,tip[2]+sin(a+side*.8)*1.5*s)
            rod('Twig',tip,end,.11*s,bark)
        if pine:
            part('Pine needles',tip[0],tip[1]+.55*s,tip[2],4.2*s,1.16*s,2.65*s,
                 rng.choice(['38473C','344739','405042']),'grass',yaw=degrees(a),tilt=rng.uniform(-9,12),solid=False,shape=0)
def scenery(ex=41,ez=48):
    for i in range(41):
        x=rng.uniform(-78,78);z=rng.uniform(-75,75)
        if abs(x)<ex and abs(z)<ez:continue
        tree(x,z,rng.uniform(.87,1.75))
    for i in range(14):
        x=-122+i*19
        part('Distant ridge',x,-12,-111+rng.uniform(-9,9),rng.uniform(54,87),rng.uniform(35,74),50,
             '3D4A50','slate',yaw=rng.uniform(-18,18),tilt=rng.uniform(-17,17),solid=False,shape=0)
def puddle(x,z,w,d,level):
    p=part('Rain puddle',x,level,z,w,.055,d,'4E5654','glass',yaw=rng.uniform(-12,12),solid=False,shape=0)
    prop(p,'float','Transparency',.30);prop(p,'float','Reflectance',.24)
def clockface(x,y,z):
    rod('Clock rim',(x,y,z),(x,y,z+.37),3.7,'464C48','metal')
    rod('Clock face',(x,y,z+.38),(x,y,z+.43),3.33,'CEC9AE','smooth')
    for j in range(12):
        a=j*pi/6
        beam('Hour mark',(x+sin(a)*1.32,y+cos(a)*1.32,z+.48),
             (x+sin(a)*1.49,y+cos(a)*1.49,z+.48),.08,'43433C','metal')
    for dx,dy in [(-.45,.69),(-.21,1.12)]:
        beam('Stopped clock hand',(x,y,z+.50),(x+dx,y+dy,z+.50),.10,'322F28','metal')
def wires(x,zs):
    for z in zs:
        rod('Utility pole',(x,0,z),(x,17,z),.54,'747066','stone')
        part('Crossarm',x,15.7,z,4.7,.26,.22,'504E48','metal')
        for dx in [-1.8,0,1.8]:
            rod('Insulator',(x+dx,15.8,z),(x+dx,16.4,z),.31,'A6A593','glass')
    for z0,z1 in zip(zs,zs[1:]):
        for dx in [-1.8,0,1.8]:
            points=[(x+dx,16.4-1.45*sin(pi*i/5),z0+(z1-z0)*i/5) for i in range(6)]
            for a,b in zip(points,points[1:]):rod('Overhead wire',a,b,.065,'302F2E','metal')
ws=item(doc,'Workspace','Workspace')
prop(ws,'bool','StreamingEnabled','false')
camera=item(ws,'Camera','Camera')
camera.set('referent','StationCamera')
prop(camera,'CoordinateFrame','CFrame',frame(0,9,180))
prop(camera,'CoordinateFrame','Focus',frame(0,9,130))
prop(ws,'Ref','CurrentCamera','StationCamera')
group=item(ws,'Folder','Station');ox=0
# The station grounds now run south past a grand station house into a forecourt (z 78..200).
part('Ground',0,-1,70,300,2,340,'304344','grass')
# The original scenery is still generated so the shared random stream stays the same for the
# chapters built after it, but it is discarded: the forecourt would put trees in the plaza.
kept=group;group=E.Element('Item');scenery(53,58);group=kept
# The platforms keep their low walls; the palace courtyard beyond is closed by its own galleries.
for x in [-50,50]:wall('Boundary wall',x,-7.5,1,95,5)
wall('Boundary wall',0,-55,100,1,5)
part('Platform',0,-.04,0,59,.45,67,'676760','stone')
for x in [-27,-25]:
    part('Rail',x,.37,-8,.17,.24,93,'444952','metal')
for z in range(-54,38,3):part('Sleeper',-26,.26,z,4,.19,1,'524941')
# The line ends here: Muyeong is a terminus.
part('Buffer stop',-26,1.2,38.8,4.6,1.6,1,'5A2622','metal')
for x in [-27.6,-24.4]:part('Buffer beam',x,1.25,38.2,.7,.7,.4,'2A2A2A','metal')
part('Buffer stripes',-26,1.2,38.25,4.4,.5,.06,'D8B16B','smooth',solid=False)
for x in range(-20,23,3):part('Warning stripe',x,.25,-22,2,.08,.4,'D8B16B','smooth',solid=False)
pavilion(0,-6,41,17,10)
sign('Station nameboard','무 영 역',0,8.1,2.3,12,2.7)
sign('Timetable','막차  23:58',0,5,-13,15,1.4)
for x,n,t in [(-11,'제1장','우물 속의 달'),(11,'제2장','마지막 출석')]:
    part('Ticket counter',x,1.7,-6,6,3.4,3,'533F38','plank')
    sign('Destination',n+'\n'+t,x,4.8,-5.4,7,3.3,'304A49' if x<0 else '563E40')
    lantern(x+4,-8,5.2)
for x in [-15,15]:bench(x,17);lantern(x,22)
s=part('Arrival',0,.45,170,6,.5,5,'77756B','stone',cls='SpawnLocation')
prop(s,'bool','Neutral','true');prop(s,'int','Duration',0)
# An enclosed ticket office and platform fittings give the station a human scale.
part('Station plaster',0,4.3,-12,38,8.6,.64,'AEAA96','stone')
for x in [-18,-11,-4,4,11,18]:part('Timber stud',x,4.3,-11.62,.42,8.6,.42,'68523F')
for x in [-11,11]:
    part('Ticket booth wall',x,3.4,-7,8.8,6.8,.4,'807057','plank')
    part('Ticket hatch',x,4.85,-6.72,6.7,3.1,.19,'262C2B')
    for dx in [-3.46,3.46]:part('Window frame',x+dx,4.9,-6.55,.18,3.4,.26,'918066')
    part('Counter ledge',x,3.46,-5.7,8,.28,3.3,'87725C','plank')
    for y in [3.37,6.5]:part('Sash rail',x,y,-6.5,7,.18,.22,'988569')
clockface(0,5.35,-11.24)
wires(-24,[-53,-18,17])
# A night train idles on the far rail. It is not on the timetable.
part('Night train body',-26,3.5,-1,4.6,5.4,24,'2F3A3A','metal')
part('Night train roof',-26,6.45,-1,4.2,.5,23.6,'252C2C','metal')
part('Night train skirt',-26,1.05,-1,4.7,.5,24.1,'1E2424','metal')
for z in range(-10,9,4):
    part('Night train window',-23.68,4.4,z+.5,.1,1.6,2.6,'C9B37A','neon',solid=False)
for z in [-10,8]:part('Bogie',-26,.75,z,3.6,1.1,4,'1E2222','metal')
p=part('Headlamp',-26,2.6,-13.05,1.2,1.2,.2,'F4EBC8','neon',solid=False);lamp(p,'F4EBC8',30,1.2)
sign('Night train door','제3장\n다음 역',-23.55,3.6,-1,3.2,2.4,'3B2F3E',yaw=90)
for z in range(-31,32,4):
    part('Platform curb',-21,.24,z,.72,.18,3.94,'A4A18F','stone')
    part('Tactile paving',-20.2,.245,z,1.05,.09,3.9,'AD9259','brick',solid=False)
for x,z,w,d in [(-5,10,4.8,1.6),(13,12,5,2),(-17,-3,3.6,1.2)]:
    puddle(x,z,w,d,.24)
# Lobby expansion: the station grounds now run to a waiting hall, an entrance plaza and a closed far platform.
lrng=Random(55)
part('Platform',39.75,-.04,-7.25,20.5,.45,94.5,'676760','stone')
part('Platform',0,-.04,-44,59,.45,21,'676760','stone')
part('Platform',0,-.04,36.75,59,.45,6.5,'676760','stone')
part('Ballast',-40,-.02,-8,20.5,.3,93,'4A4842','pebble')
for z in range(-52,37,4):
    if abs(z)>32:
        part('Platform curb',-21,.24,z,.72,.18,3.94,'A4A18F','stone')
        part('Tactile paving',-20.2,.245,z,1.05,.09,3.9,'AD9259','brick',solid=False)
# Platform 2, closed years ago: a low stone deck across the tracks, weeds and a dead lamp.
part('Far platform',-43,.5,0,11,1,86,'5C5B55','stone')
part('Far platform edge',-37.6,1.05,0,.6,.15,86,'8E8C80','stone')
for i in range(70):
    part('Weeds',-43+lrng.uniform(-5,5),1.2,lrng.uniform(-42,42),.14,lrng.uniform(.6,1.4),lrng.uniform(.4,.9),lrng.choice(['5B6346','4E5A40','6B6A4C']),'grass',yaw=lrng.uniform(0,180),tilt=lrng.uniform(-15,15),solid=False)
sign('Closed platform','2번 승강장\n운행 중지',-44,4.2,-20,6,1.8,'2B2F2E','9C8F78',yaw=90)
for dz in [-2.4,2.4]:rod('Sign post',(-44,1,-20+dz),(-44,3.4,-20+dz),.18,'3A3A36','metal')
for z in [-34,6,34]:
    rod('Dead lamp post',(-45,1,z),(-45,8,z),.3,'3B3D3A','metal')
    part('Broken lamp shade',-44.4,8,z,1.4,.5,1,'2A2C2B','metal',tilt=-25,solid=False)
part('Abandoned bench',-46,1.6,15,1.6,.35,6,'5A4A3E','plank',yaw=0,tilt=6)
part('Abandoned bench back',-46.7,2.4,15,.25,1.5,6,'51443A','plank',tilt=12)
# Signal on the main line, stuck at red.
rod('Signal mast',(-22.4,0,-46),(-22.4,9,-46),.32,'2F3130','metal')
part('Signal head',-22.4,8.6,-46,1.1,2.4,.8,'1A1B1A','metal')
p=part('Red aspect',-22.4,9.2,-45.58,.6,.6,.1,'D23A2A','neon',solid=False);lamp(p,'FF4A3A',16,1.1)
part('Dark aspect',-22.4,8.2,-45.58,.6,.6,.1,'232B26','smooth',solid=False)
# Waiting hall on the east side: benches, a vending machine still lit, a board of missing posters.
pavilion(39,-20,15,11,7.4)
part('Hall floor',39,.2,-20,14,.06,10,'5E594F','plank',solid=False)
for z in [-23,-17]:bench(38.5,z)
part('Vending machine',46.6,2.6,-24,1.6,5.2,2.6,'7A2E2A','metal')
p=part('Vending glow',45.78,3.2,-24,.05,3.2,2.0,'D9E6E0','neon',solid=False);lamp(p,'CFE3DD',12,.7)
for k in range(8):part('Drink can',45.74,2.2+(k//4)*.9,-24.8+(k%4)*.5,.03,.5,.32,lrng.choice(['B83A2E','2E5E9A','D8A23A','3C7A4A']),'smooth',solid=False)
part('Notice board',46.75,3.6,-15.5,.3,3.2,4.8,'6B5641','wood')
for k in range(6):
    part('Missing poster',46.55,2.8+(k//3)*1.5,-17.3+(k%3)*1.6,.04,1.3,1.1,lrng.choice(['DCD3BC','D3C9AE','E3DCC8']),'smooth',solid=False)
    part('Poster photo',46.52,3.05+(k//3)*1.5,-17.3+(k%3)*1.6,.03,.5,.45,'3A3633','smooth',solid=False)
sign('Hall sign','대합실',39,6.4,-14.2,6,1.1,'293B3C')
# Phone booth, its handset off the hook.
part('Phone booth',44,3.6,10,3,7.2,3,'7C2A26','metal',solid=False)
glass('Booth glass',42.48,3.8,10,.06,5,2.4,.25)
p=part('Booth light',44,7.05,10,1.2,.12,1.2,'F1E6C4','neon',solid=False);lamp(p,'F1E6C4',10,.8)
part('Telephone',45.3,4.2,10,.4,1,.7,'1B1B1B','metal',solid=False)
rod('Hanging cord',(45.1,3.9,10.2),(44.6,1.6,10.4),.05,'111111','metal')
part('Handset',44.6,1.4,10.4,.25,.25,.8,'1B1B1B','smooth',yaw=30,solid=False)
# Entrance plaza behind the arrival point: ticket gates, a station pillar, bicycles left overnight.
for x in [-12,-7,-2,3,8,13]:
    part('Ticket gate',x,1.6,37,1,3.2,3,'5E6A6A','metal')
    part('Gate top light',x,3.25,37,.4,.08,.4,'3ACF6A','neon',solid=False)
    part('Gate flap',x+1.25,1.9,37,1.5,.8,.12,'8C2E2A','smooth',solid=False)
# ---- The palace court. Muyeong is a terminus, and the line ends in a court laid out like a
# Joseon palace: a stone gate that will not open, cloisters on four sides, a granite court with
# rank stones along the royal way, and a two-storey hall on a stepped terrace where the trains end.
# tree() and puddle() draw from the module stream; a private one keeps the later chapters unchanged.
shared_rng=rng;rng=Random(4412)
GRANITE=['8E897E','857F74','979184','7C776D','9C9586','8A8478']
RED,GREEN,PLASTER='7A3A2D','2F5D50','BDB6A2'
def hip(x,y,z,w,d,k=1,figures=0):
    # Hip skirts under each gable turn a gabled roof into the palace's hip-and-gable form.
    s=d*.34;a=radians(26)
    for side in [-1,1]:
        part('Hip roof',x+side*(w/2+s*.45-1*k),y+.4*k+.22*s,z,s,.42*k,d*1.03,'414A4B','slate',tilt=-side*26)
        for dz in [-1,1]:
            top=(x+side*w/2,y+d*.18+.7*k,z+dz*d*.08)
            low=(x+side*(w/2+s*cos(a)*.95-1*k),y+.5*k,z+dz*d*.52)
            rod('Hip ridge',top,low,.5*k,'69706D','slate')
            # The corner rafter (추녀) runs out under the hip and sweeps up past the eave line.
            cx,cz=x+side*(w/2+s*.9-1*k),z+dz*d*.56
            rod('Corner rafter',(x+side*(w/2-1.6*k),y+.15*k,z+dz*d*.38),(cx,y+.55*k,cz),.55*k,'2F5D50')
            rod('Corner rafter',(cx,y+.55*k,cz),(cx+side*.7*k,y+1.25*k,cz+dz*.55*k),.5*k,'2F5D50')
            part('Corner tile',cx+side*.2*k,y+1.05*k,cz+dz*.15*k,1.5*k,.3*k,1.5*k,'414A4B','slate',yaw=45*side*dz,tilt=-side*14,solid=False)
            rod('Wind bell cord',(cx+side*.7*k,y+1.2*k,cz+dz*.55*k),(cx+side*.7*k,y+.3*k,cz+dz*.55*k),.06,'2E2A26','metal')
            part('Wind bell',cx+side*.7*k,y+.12*k,cz+dz*.55*k,.34*k,.42*k,.34*k,'5E5A44','metal',solid=False)
            # Little guardian figures (잡상) file down the lower hip ridge; a dragon head caps the top.
            for f in range(figures):
                t=.5+f*.42/max(1,figures)
                fx,fy_,fz=(top[i]+(low[i]-top[i])*t for i in range(3))
                part('Japsang',fx,fy_+.42*k,fz,.36*k,.5*k,.36*k,'5E6563','slate',solid=False)
                part('Japsang head',fx,fy_+.78*k,fz-dz*.08*k,.3*k,.28*k,.34*k,'5E6563','slate',solid=False)
            if figures:
                part('Yongdu',top[0],top[1]+.5*k,top[2],.8*k,.9*k,.8*k,'5A615F','slate',solid=False)
def stairs(x,zedge,dirz,width,base,top,depth=1):
    n=max(2,round((top-base)/.4))
    for k in range(1,n):
        h=top-k*(top-base)/n
        part('Stone step',x,(base+h)/2,zedge+dirz*(k-.5)*depth,width,h-base,depth,'A39E91','stone')
def railing(a,b,y):
    # A granite balustrade between two points on one level, posts every few studs.
    (x0,z0),(x1,z1)=a,b
    n=max(1,round(hypot(x1-x0,z1-z0)/4))
    for i in range(n+1):
        t=i/n;px,pz=x0+(x1-x0)*t,z0+(z1-z0)*t
        part('Railing post',px,y+.7,pz,.5,1.4,.5,'B1AC9F','stone')
        part('Post cap',px,y+1.5,pz,.62,.22,.62,'A39E91','stone')
    for h in [.45,1.15]:rod('Railing bar',(x0,y+h,z0),(x1,y+h,z1),.22,'B1AC9F','stone')
def stone_lantern(x,z):
    # A granite 석등: square plinth, lotus pedestal, round shaft, a fire chamber with four
    # windows round a small flame, a broad cap and a jewel finial.
    G='8A8578'
    part('Lantern plinth',x,.3,z,2.2,.6,2.2,'7E796D','stone')
    part('Lotus base',x,.85,z,.5,1.9,1.9,G,'stone',tilt=90,shape=2)
    rod('Lantern shaft',(x,1.1,z),(x,3.3,z),.7,G,'stone')
    part('Lotus top',x,3.45,z,.4,1.8,1.8,G,'stone',tilt=90,shape=2)
    part('Lantern seat',x,3.75,z,1.6,.25,1.6,G,'stone')
    for dx,dz in [(-.62,-.62),(-.62,.62),(.62,-.62),(.62,.62)]:part('Lantern post',x+dx,4.45,z+dz,.36,1.2,.36,G,'stone')
    p=part('Flame',x,4.2,z,.22,.34,.22,'C27A3C','neon',solid=False);lamp(p,'FFB46A',18,.85)
    part('Chamber smoke',x,4.95,z,1.1,.2,1.1,'2A2723','slate',solid=False)
    part('Lantern cap',x,5.2,z,2.5,.3,2.5,G,'stone',solid=False)
    part('Lantern cap',x,5.5,z,1.7,.3,1.7,G,'stone',solid=False)
    part('Lantern cap',x,5.75,z,.9,.2,.9,G,'stone',solid=False)
    part('Finial',x,6.1,z,.6,.6,.6,G,'stone',solid=False,shape=0)
# Cloisters (회랑) close the court on all four sides; their outer walls are the boundary.
def gallery_x(x0,x1,zc,outer):
    xc,ln=(x0+x1)/2,x1-x0
    for x in range(round(x0)+2,round(x1)-1,8):
        for z in [zc-4,zc+4]:
            part('Foundation stone',x,.3,z,1.4,.6,1.4,'86847C','stone')
            rod('Gallery pillar',(x,.5,z),(x,8.2,z),.9,RED)
    for z in [zc-4,zc+4]:part('Gallery beam',xc,8.4,z,ln,.7,.8,GREEN)
    part('Gallery wall',xc,4.2,outer,ln,8.4,.8,PLASTER,'stone')
    # Dressed stone below, a timber rail across, and rain streaks: the wall has stood a long time.
    s_=-1 if outer>zc else 1
    part('Wall base',xc,.9,outer+s_*.45,ln,1.8,.2,'77736A','stone',solid=False)
    part('Wall rail',xc,5.2,outer+s_*.45,ln,.5,.16,'5A3E2E',solid=False)
    for x in range(round(x0)+2,round(x1)-1,8):part('Wall stud',x,4.6,outer+s_*.45,.4,7.4,.14,'5A3E2E',solid=False)
    part('Gallery floor',xc,.2,zc,ln,.12,9,'5E594F','plank',solid=False)
    roof(xc,8.6,zc,ln,11,2.2)
def gallery_z(xc,z0,z1,outer):
    zc,ln=(z0+z1)/2,z1-z0
    for z in range(round(z0)+4,round(z1)-1,8):
        for x in [xc-4,xc+4]:
            part('Foundation stone',x,.3,z,1.4,.6,1.4,'86847C','stone')
            rod('Gallery pillar',(x,.5,z),(x,8.2,z),.9,RED)
    for x in [xc-4,xc+4]:part('Gallery beam',x,8.4,zc,.8,.7,ln,GREEN)
    part('Gallery wall',outer,4.2,zc,.8,8.4,ln,PLASTER,'stone')
    s_=-1 if outer>xc else 1
    part('Wall base',outer+s_*.45,.9,zc,.2,1.8,ln,'77736A','stone',solid=False)
    part('Wall rail',outer+s_*.45,5.2,zc,.16,.5,ln,'5A3E2E',solid=False)
    for z in range(round(z0)+4,round(z1)-1,8):part('Wall stud',outer+s_*.45,4.6,z,.14,7.4,.4,'5A3E2E',solid=False)
    part('Gallery floor',xc,.2,zc,9,.12,ln,'5E594F','plank',solid=False)
    for s in [-1,1]:
        part('Gallery roof',xc+s*2.9,10.2,zc,6.6,.42,ln+1,'414A4B','slate',tilt=-s*24)
        for z in range(round(z0),round(z1)+1,4):
            rod('Cover tile',(xc+s*.3,11.75,z),(xc+s*6,9.25,z),.3,'58605F','slate')
    rod('Ridge cap',(xc,11.95,z0-.5),(xc,11.95,z1+.5),.75,'69706D','slate')
gallery_z(-75,40,200,-79.6);gallery_z(75,40,200,79.6)
gallery_x(-80,-10,44,40.4);gallery_x(10,80,44,40.4)
gallery_x(-80,-24,196,199.6);gallery_x(24,80,196,199.6)
for x in [-23,23]:wall('Boundary wall',x,200,2.4,1,8.4,PLASTER)
# The way through to the platforms: a small gate in the north cloister.
for x in [-8,8]:
    for z in [40,48]:rod('Gate pillar',(x,.3,z),(x,9.6,z),1.1,RED)
for z in [40,48]:part('Gate beam',0,9.8,z,18,.8,.9,GREEN)
roof(0,10,44,22,12,1.2,True);hip(0,10,44,22,12,1.2,3)
plaque('思政門',0,8.4,48.7,4.8,1.6)
sign('Way sign','승강장 가는 길',0,6.6,48.4,3.6,.7,'1E2B2C','E8C27A')
# The stone gate, in the manner of Gwanghwamun: three arched ways, all barred, and a two-storey
# gatehouse on top. Nobody leaves Muyeong by the road.
gz=200
for x0,x1 in [(-22,-12.5),(-7.5,-3.5),(3.5,7.5),(12.5,22)]:
    part('Gate masonry',(x0+x1)/2,4.75,gz,x1-x0,9.5,14,'8E8A7E','stone')
for xc,w,spring in [(-10,5,4.5),(0,7,5.5),(10,5,4.5)]:
    top=spring+w/2
    part('Gate masonry',xc,(top+9.5)/2,gz,w,9.5-top,14,'8E8A7E','stone')
    # Each way is filled flush with its barred door, rounded at the top like the arch above it.
    part('Gate door',xc,spring/2,gz,w,spring,13.6,'6A2E24')
    part('Arch',xc,spring,gz,13.6,w,w,'6A2E24',yaw=90,shape=2)
    rod('Door seam',(xc,.1,gz-6.85),(xc,spring+w/2-.2,gz-6.85),.12,'3A1A14','metal')
    for dx in [-w/4,w/4]:
        for y in [1.2,2.6,4]:
            if y<spring:part('Door stud',xc+dx,y,gz-6.85,.35,.35,.15,'B08C4A','metal',solid=False)
# Dressed granite blocks in staggered courses, kept off the doors.
doors=[(-12.5,-7.5,7),(-3.5,3.5,9),(7.5,12.5,7)]
def on_door(x,y):return any(a-.1<x<b+.1 and y<top for a,b,top in doors)
for r in range(8):
    y=(r+1)*1.18
    xs=[-22+r%2*1.3+k*2.6 for k in range(18)]
    run=[]
    for x in [-22+i*.5 for i in range(89)]:
        if on_door(x,y):
            if len(run)>1:part('Masonry course',(run[0]+run[-1])/2,y,gz-7.02,run[-1]-run[0],.1,.05,'6E6A61','stone',solid=False)
            run=[]
        else:run.append(x)
    if len(run)>1:part('Masonry course',(run[0]+run[-1])/2,y,gz-7.02,run[-1]-run[0],.1,.05,'6E6A61','stone',solid=False)
    for x in xs:
        if -22<x<22 and not on_door(x,y-.6) and y<9.4:part('Masonry joint',x,y-.59,gz-7.02,.1,1.08,.05,'6E6A61','stone',solid=False)
part('Gate deck',0,9.7,gz,44,.4,14,'77736A','stone')
for x in range(-21,22,3):
    for z in [gz-6.6,gz+6.6]:part('Parapet',x,10.6,z,2,1.4,.8,'8E8A7E','stone')
for x in [-15,-9,-3,3,9,15]:
    for z in [gz-4,gz+4]:rod('Gatehouse pillar',(x,9.9,z),(x,15.6,z),.9,RED)
for z in [gz-4,gz+4]:part('Gatehouse beam',0,15.7,z,32,.7,.8,GREEN)
roof(0,15.9,gz,38,16,1.3,True);hip(0,15.9,gz,38,16,1.3,3)
part('Gatehouse upper',0,19.4,gz,22,5,6,PLASTER,'stone')
for x in [-11,-5.5,0,5.5,11]:
    for z in [gz-3.05,gz+3.05]:part('Upper post',x,19.4,z,.5,5,.3,RED)
roof(0,21.9,gz,28,10,1.15,True);hip(0,21.9,gz,28,10,1.15,5)
plaque('光化門',0,19.6,gz-3.4,6.3,2.1)
# Haechi guard the inside of the gate.
for x in [-17,17]:
    part('Haechi plinth',x,.8,gz-12,3.4,1.6,4.6,'8E8A7E','stone')
    part('Haechi body',x,2.6,gz-12,2,2,3.6,'B1AC9F','stone')
    part('Haechi chest',x,3.4,gz-13.8,2,2.6,1.4,'B1AC9F','stone')
    part('Haechi head',x,4.9,gz-14.2,1.9,1.7,1.8,'B1AC9F','stone')
    part('Haechi mane',x,4.6,gz-13.2,2.4,1.9,.9,'A39E91','stone')
    rod('Haechi horn',(x,5.7,gz-14.4),(x,6.6,gz-14.9),.3,'A39E91','stone')
# Granite court (박석), laid unevenly, with the royal way and rank stones (품계석).
# Packed earth shows in the seams; each 7-stud bay is split into two or three rough slabs of
# weathered granite, a little out of level, so the court reads as hand-laid stone, not tiles.
part('Court bed',0,0,125.5,142,.1,149,'4A463E','mud',solid=False)
for i in range(20):
    for j in range(21):
        x,z=-66.5+i*7,51.5+j*7
        if abs(x)<61.5 and 50.5<z<113.5:continue
        if abs(x)<6.5 and z>110:continue
        along=rng.random()<.5
        cuts=[0]+sorted(rng.uniform(.25,.75) for _ in range(rng.choice([1,1,2])))+[1]
        for a,b in zip(cuts,cuts[1:]):
            span=(b-a)*7-.22
            mid=-3.5+(a+b)*3.5
            w,d=(span,6.75) if along else (6.75,span)
            px,pz=(x+mid,z) if along else (x,z+mid)
            part('Court stone',px+rng.uniform(-.08,.08),.06+rng.uniform(-.04,.05),pz+rng.uniform(-.08,.08),
                 w,.24,d,rng.choice(GRANITE),rng.choice(['stone','slate','stone']),
                 yaw=rng.uniform(-1.2,1.2),tilt=rng.uniform(-.8,.8))
part('Royal way',0,.19,151.5,4.4,.38,79,'9A9488','slate')
for x in [-4.7,4.7]:part('Side way',x,.13,151.5,5,.26,79,'928C80','slate')
ranks=['정일품','종일품','정이품','종이품','정삼품','종삼품','정사품','종사품','정오품','종오품','정육품','종육품']
for k,title in enumerate(ranks):
    z=118+k*6
    for x in [-9,9]:
        part('Rank stone base',x,.35,z,1.8,.5,1.3,'8E8A7E','stone')
        q=part('Rank stone',x,1.45,z,.9,1.8,.5,'B1AC9F','stone')
        if x<0:sign('Rank mark',title,x,1.7,z+.27,.75,1,'B1AC9F','3A3630')
for x,z in [(-18,126),(18,126),(-18,152),(18,152),(-18,178),(18,178)]:stone_lantern(x,z)
for x,z,w,d in [(-14,160,5,2),(22,118,6,2.4),(-28,96,4,1.6),(34,170,4,1.8)]:puddle(x,z,w,d,.19)
# The terrace (월대): two granite tiers with balustrades and stairs on the royal axis.
T1,T2=1.2,2.4
part('Terrace',0,T1/2,82,116,T1,56,'A39E91','stone')
part('Terrace',0,(T1+T2)/2,79,104,T2-T1,42,'A8A397','stone')
for x in [-4.4,0,4.4]:
    stairs(x,110,1,4.2,0,T1)
    stairs(x,100,1,4.2,T1,T2)
for x in [-19,19]:
    stairs(x,54,-1,10,0,T1)
    stairs(x,58,-1,10,T1,T2)
railing((-58,110),(-7,110),T1);railing((7,110),(58,110),T1)
railing((-58,54),(-24.5,54),T1);railing((-13.5,54),(13.5,54),T1);railing((24.5,54),(58,54),T1)
for x in [-58,58]:railing((x,54),(x,110),T1)
railing((-52,100),(-7,100),T2);railing((7,100),(52,100),T2)
railing((-52,58),(-24.5,58),T2);railing((-13.5,58),(13.5,58),T2);railing((24.5,58),(52,58),T2)
for x in [-52,52]:railing((x,58),(x,100),T2)
# Bronze vessels on the terrace: deumeu for water against fire, and tripod cauldrons.
for x in [-46,46]:
    part('Deumeu',x,T2+.8,96,1.6,2.6,2.6,'5A4A36','metal',tilt=90,shape=2)
for x in [-54,54]:
    part('Cauldron',x,T1+1.4,106,1.8,2.4,2.4,'4A3E30','metal',tilt=90,shape=2)
    for a in range(3):
        b=a*2*pi/3;rod('Cauldron leg',(x+cos(b)*.9,T1,106+sin(b)*.9),(x+cos(b)*.7,T1+.9,106+sin(b)*.7),.3,'3A3026','metal')
# The hall itself, after Geunjeongjeon: two storeys outside, one tall room inside.
hz=77;fy=T2
part('Hall floor',0,fy+.06,hz,84,.12,30,'6E685C','marble',solid=False)
lower=fy+15
for x in [-40,-26,-12,12,26,40]:
    for z in [63.5,90.5]:
        part('Foundation stone',x,fy+.3,z,2.8,.6,2.8,'86847C','stone')
        rod('Great pillar',(x,fy+.5,z),(x,lower,z),2.1,RED)
for x in [-40,40]:
    for z in [72.5,81.5]:
        part('Foundation stone',x,fy+.3,z,2.8,.6,2.8,'86847C','stone')
        rod('Great pillar',(x,fy+.5,z),(x,lower,z),2.1,RED)
# Lattice doors fill every bay but the centre front and the two side bays at the back.
def lattice(x,z,w,h,along_x=True):
    sx,sz=(w,.12) if along_x else (.12,w)
    # Hanji lit from inside glows a dim amber, not white; close-set bars (띠살) and banded rails
    # split each leaf, and every bay is four leaves.
    part('Lattice door',x,fy+h/2+.5,z,sx,h,sz,'8A6539','neon',solid=True)
    n=max(8,round(w/.8))
    for k in range(1,n):
        off=-w/2+k*w/n
        thick=.2 if k%(n//4 or 1)==0 else .09
        part('Lattice bar',x+(off if along_x else 0),fy+h/2+.5,z+(0 if along_x else off),thick if along_x else .2,h,.2 if along_x else thick,'3A2A1F',solid=False)
    for t in [.04,.3,.33,.36,.64,.67,.7,.96]:
        y=fy+.5+h*t
        part('Lattice bar',x,y,z,sx+.1 if along_x else .2,.1,sz+.1 if not along_x else .2,'3A2A1F',solid=False)
    part('Door sill',x,fy+.35,z,sx+.2 if along_x else .5,.7,sz+.2 if not along_x else .5,RED)
for x0,x1 in [(-40,-26),(-26,-12),(12,26),(26,40)]:lattice((x0+x1)/2,90.5,x1-x0-2.2,9)
for x0,x1 in [(-40,-26),(26,40)]:lattice((x0+x1)/2,63.5,x1-x0-2.2,9)
for x in [-40,40]:
    for z0,z1 in [(63.5,72.5),(72.5,81.5),(81.5,90.5)]:lattice(x,(z0+z1)/2,z1-z0-2.2,9,False)
# Above the doors: a painted lintel (창방) and plate (평방), then a band of bracket sets (공포)
# between the pillars against red-ochre panels, the way the eaves of a main hall are carried.
CHEONG,JU,HWANG,ORANGE='3C5F8C','B5473A','C9A64A','C8743A'
def bracket_band(ax,a0,a1,at,out,pillars):
    # ax 'x': the band runs along x at z=at; 'z': along z at x=at. out is the outward sign.
    L,mid=a1-a0,(a0+a1)/2
    def P(name,u,y,ln,h,dep,c,mat='wood',off=0):
        if ax=='x':return part(name,u,y,at+out*off,ln,h,dep,c,mat,solid=False)
        return part(name,at+out*off,y,u,dep,h,ln,c,mat,solid=False)
    P('Bracket wall',mid,(fy+11.4+lower)/2,L,lower-fy-11.4,.4,'6E3B30','stone')
    P('Lintel',mid,fy+10.05,L+1,1.1,.9,GREEN,off=.1)
    P('Plate',mid,fy+11,L+1.4,.8,1.3,'3A6656',off=.2)
    for u in pillars:
        for sgn in [-1,1]:
            for i,c in enumerate([JU,HWANG,CHEONG,HWANG]):
                P('Meoricho',u+sgn*(1.3+i*.34),fy+10.05,.3,1.12,.06,c,'smooth',off=.56)
    u=a0+1
    while u<=a1-1:
        for i,(w,h,dp) in enumerate([(.9,.7,1.1),(1.5,.6,1.9),(2.1,.6,2.7)]):
            P('Bracket set',u,fy+11.75+i*.62+h/2,w,h,dp,'2F5D50' if i!=1 else '3A6656',off=dp/2-.2)
            P('Bracket trim',u,fy+11.75+i*.62+.04,w+.04,.08,dp+.04,ORANGE,'smooth',off=dp/2-.2)
        u+=2.25
    P('Eave beam',mid,lower+.5,L+2,1.2,1.4,GREEN,off=.4)
    P('Dancheong band',mid,lower-.15,L+1.8,.32,.06,HWANG,'smooth',off=1.12)
for z,o in [(63.5,-1),(90.5,1)]:bracket_band('x',-41,41,z,o,[-40,-26,-12,12,26,40])
for x,o in [(-40,-1),(40,1)]:bracket_band('z',63.5,90.5,x,o,[63.5,72.5,81.5,90.5])
roof(0,lower+1.1,hz,92,40,2,True);hip(0,lower+1.1,hz,92,40,2,5)
upper=lower+12
part('Upper storey',0,(lower+upper)/2+1,hz,62,upper-lower,18,PLASTER,'stone')
for x in range(-30,31,6):
    for z in [hz-9.1,hz+9.1]:part('Upper post',x,(lower+upper)/2+1,z,.7,upper-lower,.5,RED)
for x in range(-27,28,6):
    for z in [hz-9.12,hz+9.12]:
        # The upper storey is roof space: its windows stay dark paper, barely catching the lamps below.
        part('Upper lattice',x,upper-2.5,z,4.4,3.6,.1,'8C7A5C','fabric',solid=False)
        for dx in [-1.47,0,1.47]:part('Lattice bar',x+dx,upper-2.5,z,.12,3.6,.16,'3A2A1F',solid=False)
        part('Lattice bar',x,upper-2.5,z,4.4,.12,.16,'3A2A1F',solid=False)
for z in [hz-9.4,hz+9.4]:part('Upper eave beam',0,upper+1,z,64,1,1,GREEN)
roof(0,upper+1.3,hz,74,28,1.8,True);hip(0,upper+1.3,hz,74,28,1.8,7)
plaque('勤政殿',0,upper-2,hz+9.5,10.8,3.6)
sign('Station nameboard','무 영 역',0,fy+13.6,90.9,10,1.6)
# Inside: a high room, an empty throne before the sun, moon and five peaks, and a departure board.
part('Coffered ceiling',0,lower+.2,hz,79,.5,26,'2C2622')
for x in range(-36,37,9):part('Ceiling beam',x,lower-.4,hz,.9,.7,26,'5E4532')
part('Coffer panel',0,lower-.1,hz,20,.12,10,'3E5A4A','smooth',solid=False)
part('Throne dais',0,fy+.5,66.5,16,1,6,'5E3A2A','wood')
part('Throne dais',0,fy+1.3,66,10,.6,4,'6E4632','wood')
part('Throne',0,fy+2.8,65.4,3.2,2.4,2.2,'8A3A2E','wood')
part('Throne back',0,fy+4.6,64.5,3.6,3.6,.5,'8A3A2E','wood')
sx,sy,sz=0,fy+7.6,63.75
part('Screen frame',sx,sy,sz,19,9.4,.3,'3A2A1E','wood')
part('Screen sky',sx,sy,sz+.18,18,8.6,.06,'2F4F6E','smooth',solid=False)
for px,s in [(-6.4,4.2),(-3.2,5.4),(0,6.6),(3.2,5.4),(6.4,4.2)]:
    part('Screen peak',sx+px,sy-4.3+s*.5,sz+.22,s,s,.06,'3E6A5A','smooth',tilt=45,solid=False)
part('Screen ground',sx,sy-3.7,sz+.26,18,1.2,.06,'2E4A3C','smooth',solid=False)
part('Screen moon',sx-6.6,sy+2.6,sz+.3,.1,1.6,1.6,'E8E6DA','neon',yaw=90,shape=2,solid=False)
part('Screen sun',sx+6.6,sy+2.6,sz+.3,.1,1.6,1.6,'C8402E','neon',yaw=90,shape=2,solid=False)
for px in [-5,5]:part('Screen waterfall',sx+px,sy-1.2,sz+.28,.3,3,.05,'DCE4E6','smooth',solid=False)
for px in [-8.2,8.2]:
    rod('Screen pine',(sx+px,sy-4,sz+.3),(sx+px,sy+.8,sz+.3),.4,'8A3A2E')
    part('Pine crown',sx+px,sy+1,sz+.32,2.2,1.4,.06,'2E5A3E','smooth',solid=False)
p=part('Throne glow',0,fy+6,67,.4,.4,.4,'F2C07A','neon',solid=False);prop(p,'float','Transparency',1);lamp(p,'E8A66A',20,.9)
for x in [-7,7]:rod('Board chain',(x,lower,86),(x,fy+13.8,86),.1,'2E2A26','metal')
sign('Departure board','출  발\n23:58   운행 취소\n23:58   운행 취소\n23:58   ———',0,fy+11.5,86,16,5.4,'141A1A','E8B85A')
for x in [-24,24]:
    rod('Lantern chain',(x,lower,hz+2),(x,fy+12,hz+2),.12,'2E2A26','metal')
    p=part('Paper lantern',x,fy+10.2,hz+2,3,4,3,'FFB875','neon',solid=False);lamp(p,'FFC483',32,1.2)
    for y in [fy+8.1,fy+10.2,fy+12.3]:part('Lantern trim',x,y,hz+2,3.3,.24,3.3,'482E2D',solid=False)
for x in [-30,-19,19,30]:
    for z in [79,86]:
        part('Bench',x,fy+1.6,z,7,.4,1.8,'805A45','plank')
        part('Backrest',x,fy+2.5,z+.84,7,1.7,.25,'684D40')
        for dx in [-2.5,2.5]:part('Bench leg',x+dx,fy+.75,z,.4,1.5,1.2,'454B4E','metal')
for x in [-39.4,39.4]:sign('Ticket window','매 표 소\n— 영업 종료 —',x,fy+5.5,hz,7,2.8,'293B3C','D9C49A',yaw=90)
# Night viewing: warm light thrown up the front of the hall, lanterns hung along the eaves.
for x in [-30,-10,10,30]:
    p=part('Uplight',x,T1+.3,103,1,.4,1,'3A3630','metal',solid=False);lamp(p,'FFB46A',30,1.1)
for x in range(-36,37,12):
    rod('Eave cord',(x,lower,91.3),(x,lower-2,91.3),.06,'2E2A26','metal')
    part('Eave lantern',x,lower-2.9,91.3,1.4,1.8,1.4,'B98450','neon',solid=False)
for z in range(56,196,16):
    for x in [-71.2,71.2]:
        rod('Eave cord',(x,8.1,z),(x,6.9,z),.05,'2E2A26','metal')
        part('Eave lantern',x,6.2,z,1.1,1.4,1.1,'A8784A','neon',solid=False)
# Departure gates: 홍살문 as they stand before shrines and royal tombs, in the open court on
# either side of the royal way. Two tall round red pillars on stone bases, a lower and an upper
# crossbeam, a row of square red arrows (살) rising from the lower beam past the top, and a
# red-and-blue taegeuk at the top centre with a trident above it. No roof, no doors.
# Walking in under one starts a short countdown, and everyone still standing inside when it
# runs out sets out together. 'Departure<n>' is the invisible zone the director reads.
TAEGEUK='133365065386010'
def departure(x,z,n,num,title,tint):
    face=1 if x<0 else -1  # toward the royal way
    RG='8E2B20'
    half=7                 # pillars stand 14 studs apart, about five metres
    low,up,top=17.5,22.5,24.4
    # A pad of dressed granite where the way passes under the gate.
    part('Departure stone',x,.14,z,10,.28,14.6,'A39E91','stone')
    for dz in [-7.45,7.45]:part('Departure curb',x,.2,z+dz,10.4,.4,.3,'8E8A7E','stone')
    for dx in [-5.15,5.15]:part('Departure curb',x+dx,.2,z,.3,.4,15.2,'8E8A7E','stone')
    for dz in [-half,half]:
        part('Gate base',x,.35,z+dz,2.6,.7,2.6,'86847C','stone')
        part('Gate plinth',x,1.15,z+dz,1.9,.9,1.9,'928D80','stone')
        rod('Hongsal pillar',(x,1.6,z+dz),(x,top,z+dz),1.15,RG)
        part('Pillar cap',x,top+.18,z+dz,.36,1.3,1.3,'2A2422','wood',tilt=90,shape=2)
    for y,w in [(low,.8),(up,.75)]:
        part('Hongsal beam',x,y,z,w,w,2*half+.9,RG)
    # The arrows: square red staves, each ending in a flat spearhead.
    k=-half+.75
    while k<=half-.7:
        part('Hongsal arrow',x,(low+top+.9)/2,z+k,.2,top+.9-low,.2,RG)
        part('Arrow head',x,top+1.15,z+k,.34,.34,.12,RG,yaw=90,tilt=45,solid=False)
        k+=.75
    # Taegeuk at the top centre, a trident above it.
    t=part('Taegeuk',x,up+2.1,z,.3,3.3,3.3,'1E1A18','smooth',shape=2,solid=False)
    for f in [0,3]:
        d=item(t,'Decal','Taegeuk face');prop(d,'token','Face',f)
        prop(d,'Content','Texture',{'url':'rbxassetid://'+TAEGEUK})
    rod('Trident shaft',(x,up+3.7,z),(x,up+7.4,z),.18,RG)
    part('Trident bar',x,up+5.6,z,.18,.18,1.7,RG)
    for dz in [-.8,.8]:rod('Trident prong',(x,up+5.6,z+dz),(x,up+6.8,z+dz),.16,RG)
    for dz,y in [(-.8,up+6.8),(0,up+7.4),(.8,up+6.8)]:
        part('Trident tip',x,y+.2,z+dz,.3,.3,.12,RG,yaw=90,tilt=45,solid=False)
    part('Tablet base',x+face*7,.5,z,1.2,1,3.4,'86847C','stone')
    sign('Departure tablet',num+'\n'+title,x+face*7,2.3,z,3.4,2.6,tint,'F2DAA9',yaw=90)
    zone=part('Departure'+str(n),x,3.6,z,10,7,14,'FFFFFF','smooth',solid=False)
    prop(zone,'float','Transparency',1)
departure(-46,128,1,'제1장','우물 속의 달','304A49')
departure(46,128,2,'제2장','마지막 출석','563E40')
departure(-46,168,3,'제3장','다음 역','3B2F3E')
# Bugaksan stands behind the hall, and ridges close every other side.
part('Mountain',0,-10,-300,340,340,340,'2E3B40','slate',solid=False,shape=0)
for i in range(26):
    a=2*pi*i/26+rng.uniform(-.08,.08)
    part('Distant ridge',cos(a)*250,-12,70+sin(a)*270,rng.uniform(60,95),rng.uniform(40,80),55,
         '3D4A50','slate',yaw=rng.uniform(-18,18),tilt=rng.uniform(-17,17),solid=False,shape=0)
rng=shared_rng
# Behind the station: a storage shed, crates and drums.
part('Storage shed',18,4,-46,12,8,8,'4F4740','plank')
part('Shed roof',18,8.3,-46,13,.6,9,'3A4244','slate')
part('Shed door',18,3.2,-41.95,4,6.4,.12,'3A332D','plank',solid=False)
for k in range(7):
    part('Crate',lrng.uniform(6,30),.9,lrng.uniform(-52,-38),1.8,1.8,1.8,lrng.choice(['7A6045','6B533C']),'plank',yaw=lrng.uniform(0,90))
for k in range(4):
    x,z=lrng.uniform(28,34),lrng.uniform(-52,-44)
    rod('Oil drum',(x,0,z),(x,2.6,z),1.6,lrng.choice(['4A3F36','5A2E28','3C4A44']),'rust')
note('Note1',37,1.82,-17,20)
note('Note2',-44,1.08,10,-10)
# More lanterns so the wider grounds are not one dark field.
for x,z in [(35,-6),(35,22),(35,-40),(-16,33),(16,33),(-14,-42),(26,-42),(44,34)]:lantern(x,z)
group=item(ws,'Folder','Village');ox=420
ground(176,160,'3E5148');scenery();bounds(78,88,5)
for z in [-44,44]:part('Wall cap',0,5.18,z,78.8,.52,1.9,'34414B','slate')
for x in [-39,39]:part('Wall cap',x,5.18,0,1.9,.52,88,'34414B','slate')
part('Village lane',0,.02,0,10,.12,86,'807868','sand',solid=False)
part('Well path',-13,.035,5,24,.13,5,'756F61','sand',solid=False)
for z in range(-35,37,4):part('Stepping stone',rng.uniform(-.6,.6),.12,z,3.4,.15,2.1,'8D8A7C','stone',yaw=rng.uniform(-17,17),solid=False)
for x,z in [(-26,28),(26,23),(26,-11),(-27,-18)]:
    pavilion(x,z,16,13)
    part('Hanok wall',x,3.1,z,12,6.2,9,'C1AC89','stone')
    for dx in [-4,-1.5,1.5,4]:
        part('Paper window',x+dx,3.5,z+4.54,2.2,3.2,.18,'BAA67F','smooth')
        for dy in [-.75,.05,.85]:part('Lattice',x+dx,3.5+dy,z+4.69,2.25,.11,.1,'624836',solid=False)
        part('Mullion',x+dx,3.5,z+4.7,.12,3.2,.1,'624836',solid=False)
for x,z in [(-7,30),(-14,7),(7,-13),(-10,-29),(10,-29),(11,13)]:lantern(x,z)
for i in range(12):
    a=i*pi/6
    part('Well stone',-23+3*cos(a),1.15,5+3*sin(a),1.63,2.3,1,'7B817E','stone',yaw=90-i*30)
part('Well water',-23,1.5,5,5,.15,5,'354E55','smooth',solid=False)
q=part('Hair ribbon',-23,2.44,8,2.2,.2,.8,'BA4845','fabric',yaw=-14,solid=False);interaction(q,'Ribbon','빨간 머리끈','리본 풀기')
pavilion(0,-33,22,12)
sign('Shrine sign','서 낭 당',0,6.25,-28.4,6.5,1.3)
for x,word,tag,hue in [(-6,'새','Bird','B89459'),(0,'물','Water','749FAD'),(6,'달','Moon','C8C0A1')]:
    part('Bell cord',x,5.45,-32,.14,2.5,.14,'78624A')
    q=part('Bell',x,3.8,-32,2.15,1.95,2.15,hue,'metal',solid=False,shape=0)
    sign('Bell marker',word,x,2.45,-30.85,1.8,1)
    interaction(q,tag,word+' 방울','울리기')
pavilion(0,38,13,6,6.8)
for x in [-2.3,2.3]:
    part('Sealed door',x,2.4,38,4.5,4.8,.48,'724737','plank',solid=False)
q=sign('Gate sign','무 영 마 을',0,4.7,38,8.2,1.3);interaction(q,'VillageExit','마을 문','문턱 넘기')
sign('Fingerpost','← 우물     서낭당 ↑',-8,3.8,18,9,1.3)
# Stone courses, the well windlass and domestic storage along the lanes.
for x,z in [(-26,28),(26,23),(26,-11),(-27,-18)]:
    part('Stone plinth',x,.32,z+.3,14,.62,11.5,'85847C','cobble')
    part('Porch',x,.87,z+5.6,13.6,.42,2.55,'8F7456','plank')
    for dx in [-5.9,0,5.9]:
        part('Timber frame',x+dx,3.3,z+4.6,.36,6.15,.33,'6F513A')
    for dx in [-3.35,3.35]:
        part('Lintel',x+dx,5.29,z+4.68,5.8,.24,.27,'6F533F')
        part('Threshold',x+dx,1.65,z+4.68,5.8,.2,.29,'69513E')
    for n in range(3):
        xx=x+(-4+n*1.6);zz=z-6.1+(n%2)*.45
        part('Earthenware jar',xx,1.15,zz,1.65,2.2,1.65,'53453C','slate',solid=False,shape=0)
        rod('Jar lid',(xx,1.95,zz),(xx,2.13,zz),1.38,'635247','slate')
for side in [-1,1]:
    x=-23+side*3.35
    rod('Well post',(x,.15,5),(x,6.65,5),.44,'756548')
rod('Windlass',(-26.7,5.9,5),(-19.3,5.9,5),.49,'766046')
for j in range(6):
    x=-23.4+j*.14
    rod('Wound rope',(x,5.9,5),(x+.12,5.9,5),.68,'98805F','fabric')
rod('Bucket rope',(-23,5.8,5.3),(-23,2.45,5.3),.095,'9B8767','fabric')
rod('Bucket',(-23,1.95,5.3),(-23,2.6,5.3),1,'706049')
for x,z in [(-7.4,6),(5.6,18),(-3.8,-18),(2.8,-6)]:puddle(x,z,3.2,1.2,.14)
for i in range(48):
    x=rng.choice([-1,1])*rng.uniform(5.5,13);z=rng.uniform(-37,36)
    part('Roadside gravel',x,.1,z,rng.uniform(.27,.72),rng.uniform(.18,.32),rng.uniform(.35,.8),'75786A','pebble',yaw=rng.uniform(-40,40),solid=False,shape=0)
wires(35,[-48,-8,31,65])
# Village detail pass. A separate generator keeps the older layout's random values unchanged.
drng=Random(77)
def jangseung(x,z,s,words,face):
    # Village guardian posts flank the gate, carved faces turned toward the lane.
    rod('Jangseung post',(x,0,z),(x,7.2,z),1.35,'6B5845')
    part('Guardian hat',x,7.45,z,1.6,.5,1.6,'2B2725','wood',solid=False)
    rod('Hat crown',(x,7.6,z),(x,8.6,z),1.0,'2B2725')
    fx=x-s*.62
    for dz in [-.3,.3]:
        part('Bulging eye',fx,6.2,z+dz,.35,.42,.38,'E9E1CF','smooth',solid=False,shape=0)
        part('Pupil',fx-s*.14,6.18,z+dz,.14,.2,.2,'141210','smooth',solid=False,shape=0)
        part('Brow',fx,6.6,z+dz,.2,.12,.5,'1A1715','smooth',yaw=0,tilt=-s*dz*30,solid=False)
    part('Nose',fx-s*.1,5.75,z,.35,.55,.3,face,'smooth',solid=False)
    part('Grin',fx,5.2,z,.16,.22,.75,'2A1311','smooth',solid=False)
    for dz in [-.22,0,.22]:part('Tooth',fx-s*.07,5.24,z+dz,.08,.14,.13,'E3DCC6','smooth',solid=False)
    part('Painted cheeks',fx+s*.05,5.7,z,.12,.25,1.05,face,'smooth',solid=False)
    sign('Guardian inscription',words,fx+s*.03,2.8,z,1.0,3.6,'6B5845','1E1714',yaw=90*s)
jangseung(-9,35.5,-1,'天\n下\n大\n將\n軍','8A2F28')
jangseung(9,35.5,1,'地\n下\n女\n將\n軍','5B6E8A')
# Yellow seals on the gate posts, written in red: the gate was shut from inside.
for x in [-5.2,5.2]:
    for k,y in enumerate([2.6,4.2]):
        sign('Paper talisman','勅\n令',x+(.35 if k else -.25),y,35.2,.6,1.4,'E3C259','A4231C',yaw=180)
# Bird poles before the shrine: the first line of the bell song.
for x,z,h in [(-15,-27,9.5),(-16,-21.5,8.2),(15,-27,9.1),(17,-22,7.8)]:
    lean=drng.uniform(-.5,.5)
    rod('Sotdae pole',(x,0,z),(x+lean,h,z+lean*.4),.32,'7A6650')
    bx,bz=x+lean,z+lean*.4
    part('Wooden bird',bx,h+.25,bz,1.5,.38,.42,'8F7656','wood',yaw=drng.uniform(-30,30),solid=False)
    part('Bird head',bx+.62,h+.45,bz,.4,.36,.34,'8F7656','wood',solid=False,shape=0)
    part('Beak',bx+.9,h+.45,bz,.28,.08,.1,'5C4936','wood',solid=False)
# A bare persimmon tree still holding fruit nobody picked.
px,pz=13,3
rod('Persimmon trunk',(px,0,pz),(px+.6,5.2,pz+.3),1.05,'4A3E35')
for j in range(7):
    a=j*.9+drng.uniform(-.2,.2);r=drng.uniform(2.6,4.4);y=drng.uniform(4.5,6.6)
    tip=(px+.6+cos(a)*r,y+drng.uniform(1,2.4),pz+.3+sin(a)*r)
    rod('Persimmon branch',(px+.6,y-1,pz+.3),tip,.32,'4A3E35')
    for k in range(3):
        fx,fy,fz=(tip[0]+drng.uniform(-.7,.7),tip[1]-drng.uniform(.2,1.1),tip[2]+drng.uniform(-.7,.7))
        part('Persimmon',fx,fy,fz,.48,.42,.48,'D4652A','smooth',solid=False,shape=0)
        part('Calyx',fx,fy+.22,fz,.3,.06,.3,'3F4A2C','smooth',solid=False)
for k in range(6):
    part('Fallen persimmon',px+drng.uniform(-3,3),.18,pz+drng.uniform(-3,3),.46,.3,.46,'9C3E1E','smooth',solid=False,shape=0)
# A washing line by the well; one small red skirt among the white cloth.
for x,z in [(-20,15),(-11,17.5)]:rod('Line post',(x,0,z),(x,5.2,z),.28,'6E5C48')
rod('Washing line',(-20,5.0,15),(-11,5.0,17.5),.05,'C4B9A2','fabric')
for t,(w,h,c) in zip([.15,.32,.5,.68,.85],[(1.4,2.2,'D8D2C2'),(1.1,1.8,'CFC8B6'),(.9,1.3,'A83A33'),(1.5,2.4,'D4CEBE'),(1.2,2.0,'C9C2AF')]):
    x=-20+9*t;z=15+2.5*t
    part('Hanging cloth',x,5.0-h/2,z,w,h,.06,c,'fabric',yaw=-15.5+drng.uniform(-6,6),tilt=drng.uniform(-3,3),solid=False)
# Rubber shoes left on every porch, toes pointing out toward the lane.
for x,z in [(-26,28),(26,23),(26,-11),(-27,-18)]:
    for dx in [-.35,.35]:
        part('Rubber shoe',x+dx+drng.uniform(-.1,.1),1.18,z+6.4,.42,.22,.95,'D9D6CC','smooth',yaw=drng.uniform(-12,12),solid=False)
    # Firewood stacked against the gable end.
    side=1 if x>0 else -1
    for row in range(4):
        for k in range(5):
            rod('Firewood',(x+side*8.2+(k-2)*.42,.25+row*.4,z-2.4),(x+side*8.2+(k-2)*.42,.25+row*.4,z+.6),.38,drng.choice(['6B5440','5E4A38','74604A']))
# Dry stone courses on the inner face of the village wall.
for z0,z1,xx,s in [(-43,43,-38.4,1),(-43,43,38.4,-1)]:
    z=z0
    while z<z1:
        L=drng.uniform(1.4,2.6)
        for row,y in enumerate([.6,1.7,2.8,3.9]):
            off=(L*.45 if row%2 else 0)
            part('Wall stone',xx+s*drng.uniform(0,.14),y,z+L/2+off,.5,drng.uniform(.9,1.15),L-.12,drng.choice(['6F716B','7B7C74','65675F','82827A']),'cobble',solid=False)
        z+=L
for x0,x1,zz,s in [(-38,38,-43.4,1),(-38,38,43.4,-1)]:
    x=x0
    while x<x1:
        L=drng.uniform(1.4,2.6)
        for row,y in enumerate([.6,1.7,2.8,3.9]):
            off=(L*.45 if row%2 else 0)
            part('Wall stone',x+L/2+off,y,zz+s*drng.uniform(0,.14),L-.12,drng.uniform(.9,1.15),.5,drng.choice(['6F716B','7B7C74','65675F','82827A']),'cobble',solid=False)
        x+=L
# Tufts of dead grass away from the lane.
for i in range(140):
    x=drng.choice([-1,1])*drng.uniform(6,37);z=drng.uniform(-42,42)
    part('Dry grass',x,.35,z,.12,drng.uniform(.5,1.1),drng.uniform(.4,.9),drng.choice(['6B6A4C','5E6346','7A7352']),'grass',yaw=drng.uniform(0,180),tilt=drng.uniform(-18,18),solid=False)
part('Offering box',11,.6,-27.4,2.2,1.2,1.2,'5A3B2A','wood')
note('Note1',11,1.24,-27.4,8)
note('Note2',24,1.12,28.6,-14)
# Hiding places along the lanes.
for x,z,yaw in [(-15.5,20,-90),(16.5,15,90),(18.5,-5,90),(-17,-11,-90),(15,-36,90)]:hidespot('wardrobe',x,z,yaw)
group=item(ws,'Folder','School');ox=840
ground(158,150,'2C4543');scenery();bounds(68,84,11)
part('School floor',0,.015,0,68,.14,84,'958875','plank')
part('Hall floor',0,.11,0,15.7,.1,83,'848C81','marble')
for x in [-7.5,7.5]:part('Floor border',x,.18,0,.18,.08,83,'C4B38A','smooth',solid=False)
for side in [-1,1]:
    for z,d in [(-31,22),(0,24),(31,22)]:
        x=side*8
        part('Lower plaster',x,2,z,.56,4,d,'B4B3A1','stone')
        part('Upper plaster',x,8.41,z,.56,2.05,d,'BDBBAA','stone')
        for dz in [-d/2+.38,0,d/2-.38]:
            part('Window pier',x,5.7,z+dz,.59,3.4,.82,'AAA998','stone')
        for y in [3.87,7.39]:
            part('Sill',x,y,z,.82,.21,d,'716653')
        for dz in [-d/4,d/4]:
            glass('Old window',x,5.64,z+dz,.10,3.32,d/2-.8,.25)
            part('Window bar',x,5.67,z+dz,.30,3.42,.11,'726B59')
        part('Chair rail',x-side*.04,3.13,z,.78,.13,d,'787F6D')
        part('Skirting',x,.33,z,.82,.42,d,'565C53')
        part('Green wainscot',x,1.55,z,.7,3.1,d,'5F7973','smooth')
    for z in [-16,16]:
        for dz in [-3.92,3.92]:
            part('Classroom jamb',side*8,3.9,z+dz,.75,7.8,.31,'81715B')
        part('Door head',side*8,7.77,z,.78,.42,8,'7F715D')
    wall('Classroom partition',side*21,0,26,.55,10,'ADAE9B')
for x,z,title in [(-22,17,'3학년 1반'),(22,17,'자습실'),(-22,-17,'방송실'),(22,-17,'숙직실')]:
    sign('Room sign',title,7.75*(1 if x>0 else -1),7.8,z,6.4,1.5,yaw=90 if x<0 else -90)
    p=part('Fluorescent light',x,9.6,z,6,.16,.75,'D0DEB8','neon',solid=False);lamp(p,'E7EABD',28,1.8)
    for xx in [x-4,x+3]:
        for zz in [z-5,z+5]:
            part('Desktop',xx,2.5,zz,3.8,.32,2.1,'A9845C','plank')
            for dx in [-1.5,1.5]:part('Desk leg',xx+dx,1.2,zz,.18,2.45,1.6,'596763','metal')
            part('Chair seat',xx,1.34,zz+1.85,1.78,.21,1.5,'856F52')
            part('Chair back',xx,2.22,zz+2.54,1.65,.7,.20,'816C52')
            for side in [-1,1]:
                rod('Front chair leg',(xx+side*.66,.15,zz+1.32),(xx+side*.63,1.3,zz+1.35),.105,'59665F','metal')
                rod('Rear chair leg',(xx+side*.7,.15,zz+2.64),(xx+side*.62,2.46,zz+2.52),.105,'59665F','metal')
    part('Chalkboard',x,5.1,(-40 if z<0 else 1),13,4.5,.4,'304D48','smooth')
    for a in [-7,0,7]:
        part('Exterior window',x+a,6,z//abs(z)*41.35,5.9,4.8,.24,'506C76','smooth',solid=False)
for z in [-34,-16,0,16,32]:
    p=part('Emergency light',0,10,z,3.8,.27,1,'E8D8AD','neon',solid=False);lamp(p,'D9DFC4',29,1.6)
part('School roof',0,11.7,0,68,.9,84,'4A5456','slate')
def deskprop(x,z,key,title,act,c):
    part('Lectern',x,1.6,z,5,3.2,2.6,'726148','plank')
    p=part(title,x,3.45,z,2.4,.44,1.4,c,'smooth',solid=False);interaction(p,key,title,act)
deskprop(-21,10,'Roll','찢어진 출석부','출석부 읽기','DCC99A')
deskprop(22,-10,'Power','비상 전원','스위치 올리기','BF624D')
for x,z,tag,word in [(-28,-24,'Voice1','강이솔'),(-21,-24,'Voice2','한여울'),(-14,-24,'Voice3','윤새봄')]:
    deskprop(x,z,tag,word,'이름 부르기','738780');sign('Microphone label',word,x,4.4,z-1,3.7,1)
for x in [-2.3,2.3]:
    part('Sealed door',x,3.1,-40,4.5,6.2,.48,'4A615B','metal',solid=False)
q=sign('Rear door','비 상 구',0,4.4,-39,7,2,'325749');interaction(q,'SchoolExit','북쪽 출구','학교 나가기')
sign('School directory','← 3학년 1반     자습실 →',0,8,20,12,1.4)
sign('School directory','← 방송실     숙직실 →',0,8,-10,12,1.4)
# Terrazzo joints, boilers, conduit and teaching equipment remain clear of the walking route.
for x in [-5,-2.5,0,2.5,5]:
    part('Terrazzo joint',x,.176,0,.032,.02,83,'5F6963','stone',solid=False)
for z in range(-40,41,4):
    part('Terrazzo joint',0,.177,z,15.3,.021,.035,'5D6761','stone',solid=False)
for x in [-6.85,6.85]:
    rod('Water pipe',(x,9.75,-40),(x,9.75,40),.24,'83897D','metal')
    for z in range(-36,38,9):
        rod('Pipe coupling',(x,9.75,z-.08),(x,9.75,z+.08),.37,'5B6158','rust')
for z in [-34,-16,0,16,32]:
    part('Reflector',0,10.23,z,4.5,.28,1.25,'8D9384','metal',solid=False)
    for dz in [-.44,.44]:
        rod('Fluorescent tube',(-1.98,9.99,z+dz),(1.98,9.99,z+dz),.14,'E5E5CC','neon')
    for dx in [-1.45,1.45]:
        rod('Lamp hanger',(dx,10.32,z),(dx,11.3,z),.08,'72766E','metal')
for side,z in [(-1,-5),(1,7),(-1,32),(1,-29)]:
    x=side*7.1
    for j in range(11):
        part('Radiator fin',x,1.65,z+j*.28,.56,2.24,.17,'72786C','metal',solid=False)
    for y in [.66,2.56]:
        rod('Radiator pipe',(x,y,z-.33),(x,y,z+3.23),.29,'625E51','rust')
for x,z in [(-22,17),(22,17),(-22,-17),(22,-17)]:
    board_z=-40 if z<0 else 1
    for y in [2.8,7.38]:part('Board frame',x,y,board_z,13.55,.2,.63,'7F7157')
    for dx in [-6.65,6.65]:part('Board corner',x+dx,5.1,board_z,.19,4.6,.64,'7F7157')
    part('Chalk tray',x,2.74,board_z+.31,12.7,.14,.87,'7C806F','metal')
    for j in range(3):
        part('Chalk',x-3+j*.68,2.85,board_z+.64,.31,.085,.085,'D8D3B8','limestone',yaw=17*j,solid=False)
for x,z in [(-28,-24),(-21,-24),(-14,-24)]:
    rod('Microphone base',(x,3.66,z),(x,3.83,z),.82,'3C4542','metal')
    rod('Gooseneck',(x,3.83,z),(x+.23,4.52,z-.12),.11,'454F4D','metal')
    rod('Microphone head',(x+.23,4.52,z-.12),(x+.23,4.64,z+.42),.33,'565D55','metal')
    for j in range(3):part('Mixer knob',x-.74+j*.26,3.73,z+.38,.13,.12,.14,'323D3B','metal',solid=False)
for j in range(3):
    x=21.4+j*.48
    part('Breaker lever',x,3.76,-10,.24,.22,.46,'393F3A','metal',tilt=8,solid=False)
for j in range(5):
    part('Register page',-21,3.692+j*.014,10,2.16,.013,1.28,'D6CAB0','smooth',yaw=j*.7,solid=False)
for x,z in [(-4,22),(4,-12),(3,5)]:
    part('Discarded school notice',x,.191,z,.87,.015,1.12,'BAB6A3','smooth',yaw=x*9,solid=False)
for x in [-4.2,4.2]:
    part('Fire door frame',x,3.5,-40,.32,7,.64,'5A6560','metal')
part('Fire door frame',0,7,-40,8.7,.38,.64,'606A64','metal')
# School detail pass: what a class leaves behind when it never comes back.
srng=Random(88)
# Shoe lockers by the entrance, a few doors hanging open, one pair of small shoes left inside.
for s in [-1,1]:
    for k in range(4):
        z=22.4+k*2.05
        part('Shoe locker',s*6.95,2.3,z,1.0,4.6,2.0,'6F7A70','metal')
        for row in range(4):
            y=.75+row*1.05
            if srng.random()<.22:
                part('Open locker door',s*6.2,y,z-.55,.05,.9,.9,'7C877C','metal',yaw=s*55,solid=False)
                part('Locker cavity',s*6.46,y,z,.04,.86,1.86,'1D2220','smooth',solid=False)
            else:
                part('Locker door',s*6.44,y,z,.04,.9,1.86,'7C877C','metal',solid=False)
                part('Name card',s*6.41,y+.25,z,.02,.16,.55,'D7D0BA','smooth',solid=False)
part('Child shoes',-6.25,1.85,26.5,.5,.22,.32,'C24B3F','smooth',solid=False)
part('Child shoes',-6.25,1.85,26.95,.5,.22,.32,'C24B3F','smooth',solid=False)
# Hall notices, a founder's portrait over the fire exit, a trophy case and an extinguisher.
for s,z,txt in [(-1,6,'복도에서\n뛰지 마시오'),(1,-4,'실종\n이 아이를\n보셨나요?'),(-1,-30,'소방 훈련\n월요일 9:00')]:
    sign('Hall notice',txt,s*7.6,6.0,z,2.2,2.4 if '실종' in txt else 1.6,'D8D0B6','2E2A26',yaw=90*-s)
part('Missing photo',7.46,6.55,-4,.03,.75,.62,'3A3734','smooth',solid=False)
part('Portrait frame',0,9.2,-39.62,3.2,2.4,.18,'4D3B2C','wood')
part('Portrait',0,9.2,-39.5,2.6,1.8,.04,'2B2A27','smooth',solid=False)
part('Portrait face',0,9.35,-39.46,.7,.9,.03,'8E8678','smooth',solid=False,shape=0)
part('Trophy case back',7.1,2.6,-23,.2,5.2,3.2,'4A3A2C','wood')
for y in [.5,5.0]:part('Trophy case shelf',6.6,y,-23,1.2,.9 if y<1 else .3,3.2,'4A3A2C','wood')
glass('Trophy glass',6.0,3.3,-23,.06,3.2,2.9,.25)
for k in range(3):
    rod('Trophy',(6.6,2.1+k*1.2,-24+k*.9),(6.6,2.75+k*1.2,-24+k*.9),.32,'B08C4A','metal')
part('Fire extinguisher',-7.3,1.1,-36,.5,1.5,.5,'A92E26','smooth',shape=None)
# Ceiling damage: fallen tiles, a dangling cable, a leak spreading across the terrazzo.
for x,z,yaw in [(2.4,8,22),(-3.1,-7,-35),(1.2,-21,8)]:
    part('Fallen ceiling tile',x,.24,z,2,.08,2,'A9A594','limestone',yaw=yaw,tilt=srng.uniform(-6,6),solid=False)
    part('Ceiling hole',x,11.24,z,2,.06,2,'0E0F0F','smooth',solid=False)
rod('Dangling cable',(2.4,11.2,8),(2.0,6.8,8.4),.07,'1C1C1A','metal')
part('Leak stain',-2.2,.19,25,3.6,.02,2.4,'3E4540','glass',yaw=12,solid=False)
puddle(-2.2,25,2.6,1.6,.2)
# Classrooms: chairs pushed back or knocked over, papers everywhere.
for x,z in [(-22,17),(22,17),(-22,-17),(22,-17)]:
    for k in range(4):
        cx=x+srng.uniform(-9,9);cz=z+srng.uniform(-8,8)
        part('Toppled chair seat',cx,.4,cz,1.7,.2,1.45,'856F52',yaw=srng.uniform(0,180),tilt=78,solid=False)
    for k in range(9):
        part('Loose worksheet',x+srng.uniform(-11,11),.2,z+srng.uniform(-10,10),.9,.012,1.2,srng.choice(['D7D0BA','CFC7AE','E0DACB']),'smooth',yaw=srng.uniform(0,180),solid=False)
    back_z=40.4 if z>0 else -.6
    # Cubbies along the back wall.
    for k in range(6):
        part('Cubby',x-8+k*3.2,1.6,back_z,3.0,3.2,.9,'8A7354','plank')
        for r in range(2):
            part('Cubby hole',x-8+k*3.2,1.0+r*1.25,back_z-(.46 if z>0 else -.46),2.6,1.0,.04,'2A231C','smooth',solid=False)
    # Children's drawings pinned above the cubbies.
    for k in range(7):
        part('Drawing',x-9+k*3,5.4+srng.uniform(-.3,.3),back_z-(.5 if z>0 else -.5),2.0,1.5,.03,srng.choice(['E3D8B8','D8CBA3','E9E0C8']),'smooth',solid=False)
        # Crayon stick figures: a family, and in every picture one child drawn in red.
        fz=back_z-(.53 if z>0 else -.53)
        for f in range(3):
            fx=x-9.55+k*3+f*.55
            ink='B8483B' if f==2 else srng.choice(['3E5E8E','3C6E46','2A2A2A'])
            hy=5.6+srng.uniform(-.08,.08)-(.15 if f==2 else 0)
            part('Crayon head',fx,hy,fz,.22,.22,.02,ink,'smooth',solid=False)
            part('Crayon body',fx,hy-.36,fz,.05,.45,.02,ink,'smooth',solid=False)
            part('Crayon arms',fx,hy-.25,fz,.38,.04,.02,ink,'smooth',solid=False)
        part('Crayon sun',x-8.4+k*3,5.95,fz,.3,.3,.02,'D9A33A','smooth',yaw=0,tilt=45,solid=False)
# Room 3-1: a doll left on the desk nearest the register.
part('Doll dress',-19,3.05,22,.55,.7,.4,'8C3B3B','fabric',solid=False)
part('Doll head',-19,3.65,22,.48,.5,.46,'D9CCB8','smooth',solid=False,shape=0)
part('Doll hair',-19,3.75,22.12,.52,.6,.3,'1E1A18','fabric',solid=False)
# Study Hall: an old pedal organ against the wall.
part('Organ case',30.5,1.9,30,2.2,3.8,5.4,'4B3324','wood')
part('Organ keys',29.2,2.95,30,.8,.12,4.6,'E7E0CC','smooth',solid=False)
for k in range(14):part('Black key',29.15,3.05,28+k*.3,.5,.1,.14,'161412','smooth',solid=False)
part('Music stand',30.2,4.4,30,.3,1.0,3.2,'3D2A1E','wood',solid=False)
part('Sheet music',30.0,4.45,30,.04,.9,1.4,'DDD5BF','smooth',tilt=0,solid=False)
# Duty Office: filing cabinets, a key board with one empty hook, a camp bed.
for k in range(3):
    part('Filing cabinet',33,2.4,-34+k*2.4,1.6,4.8,2.2,'6A7068','metal')
    for r in range(3):part('Drawer handle',32.15,1.2+r*1.4,-34+k*2.4,.1,.14,.7,'2E302C','metal',solid=False)
part('Key board',33.6,6.2,-22,.15,2.4,3.4,'6B5641','wood')
for k in range(8):
    if k!=5:part('Key tag',33.45,6.8-(k//4)*1,-23.2+(k%4)*.8,.04,.45,.3,'C9A85A','metal',solid=False)
part('Camp bed',28,1.0,-35,6.5,.3,2.6,'5D6450','fabric')
for dx in [-3,3]:part('Bed leg',28+dx,.45,-35,.15,.9,2.4,'3B3E38','metal',solid=False)
part('Folded blanket',30,1.3,-35,1.8,.3,2.2,'6F4B3E','fabric',solid=False)
# PA Room: speakers high on the wall and a shelf of cassette tapes.
for z in [-30,-10]:
    part('Wall speaker',-33.4,8.4,z,.9,1.6,1.3,'2B2D2B','metal')
    part('Speaker grille',-32.93,8.4,z,.04,1.2,.9,'5A5C57','metal',solid=False)
part('Tape shelf',-33.3,4.2,-35,1.2,.2,5,'6B5641','wood')
for k in range(12):
    part('Cassette',-33.2,4.5,-37.2+k*.38,.6,.42,.2,srng.choice(['2B2B2E','5C2E2A','2E3B55']),'smooth',solid=False)
note('Note1',33,4.86,-31.6,0)
note('Note2',-26,.2,-33,35)
# Cleaning lockers in the hall and in every room.
for x,z,yaw in [(-6.9,-8,-90),(6.9,4,90),(-33,4,-90),(33,8,90),(-33,-8,-90),(33,-12,90)]:hidespot('locker',x,z,yaw)
# Chapter III: three carriages of a night train that never stops at Muyeong.
group=item(ws,'Folder','Train');ox=1260
train=group
part('Trackbed',0,-9,0,170,2,210,'161B1D','slate')
part('Carriage floor',0,-.25,0,10,.5,92,'4D4A42','smooth')
part('Aisle runner',0,.03,0,3,.06,89,'5A3B34','smooth',solid=False)
part('Carriage ceiling',0,9.25,0,16,.5,92,'B5B2A2','smooth')
alcoves=[30,0,-30]
def carriage_wall(s,z0,z1):
    d=z1-z0;zc=(z0+z1)/2
    part('Lower panel',s*5,1.6,zc,.4,3.2,d,'5E7068','smooth')
    part('Upper panel',s*5,7.95,zc,.4,2.6,d,'C4C0AE','smooth')
    glass('Night window',s*5.05,4.9,zc,.12,3.4,d,.3)
    b=part('Window barrier',s*5.35,4.5,zc,.2,9,d,'000000',solid=True);prop(b,'float','Transparency',1)
    for z in range(ceil(z0)+1,int(z1),4):part('Window pillar',s*5,4.9,z,.45,3.4,.5,'4F5C56','metal')
    part('Window sill',s*4.7,3.25,zc,.5,.15,d,'7D776A','metal')
for s in [-1,1]:
    edges=[-45]+[v for zc in sorted(alcoves) for v in (zc-2.2,zc+2.2)]+[45]
    for z0,z1 in zip(edges[::2],edges[1::2]):carriage_wall(s,z0,z1)
    for zc in alcoves:
        part('Vestibule wall',s*7.6,4.5,zc,.4,9,4.8,'5A675F','smooth')
        for dz in [-2.2,2.2]:part('Vestibule wall',s*6.3,4.5,zc+dz,2.6,9,.4,'6A766D','smooth')
        part('Vestibule floor',s*6.3,-.25,zc,2.8,.5,4.4,'3E3C37','metal')
        part('Vestibule ceiling',s*6.3,9.25,zc,2.8,.5,4.4,'9E9C8E','smooth')
        part('Side door',s*7.35,3.4,zc,.12,6.8,3.6,'4F5A55','metal',solid=False)
        part('Door window',s*7.3,5.2,zc,.08,2,2.6,'111619','glass',solid=False)
part('End wall',0,4.6,45.2,10.8,9.6,.6,'59665F','smooth')
for x in [-3.85,3.85]:part('End wall',x,4.6,-45.2,3.1,9.6,.6,'59665F','smooth')
part('End wall',0,7.95,-45.2,4.6,2.9,.6,'59665F','smooth')
part('Door backing',0,4.6,-46,10.8,9.6,.4,'111414','smooth')
for z in [-15,15]:
    for x in [-3.3,3.3]:part('Gangway wall',x,4.5,z,3.4,9,.6,'59665F','smooth')
    part('Gangway header',0,8,z,3.2,2,.6,'59665F','smooth')
    for x in [-1.75,1.75]:part('Gangway bellows',x,3.5,z,.3,7,2.2,'1E2222','smooth',solid=False)
for car,(z0,z1) in zip(['3호차','2호차','1호차'],[(15,45),(-15,15),(-45,-15)]):
    zc=next(a for a in alcoves if z0<a<z1)
    for s in [-1,1]:
        for b0,b1 in [(z0+1,zc-2.4),(zc+2.4,z1-1)]:
            if s==1 and car=='1호차' and b0<-40:b0=-39.5
            bc=(b0+b1)/2;bl=b1-b0
            part('Bench seat',s*4.05,1.5,bc,1.9,.5,bl,'3F5E58','smooth')
            part('Bench back',s*4.82,2.65,bc,.3,1.9,bl,'3A5550','smooth')
            part('Bench base',s*4.15,.62,bc,1.5,1.25,bl,'2E3533','metal')
            rod('Luggage rack',(s*4.25,7.15,b0),(s*4.25,7.15,b1),.12,'8E9186','metal')
            rod('Luggage rack',(s*3.75,7.15,b0),(s*3.75,7.15,b1),.12,'8E9186','metal')
    for x in [-2.2,2.2]:
        rod('Grab rail',(x,8.75,z0+.6),(x,8.75,z1-.6),.14,'A1A396','metal')
        for z in range(int(z0)+3,int(z1)-1,3):
            rod('Strap',(x,8.75,z),(x,7.75,z),.08,'C9C2A6','fabric')
            part('Strap ring',x,7.55,z,.14,.45,.45,'C9C2A6','smooth',solid=False,shape=0)
    sign('Car number',car,0,7.75,z1-.6 if car!='3호차' else z0+.6,2.4,.7,'1D2626','D7C68F',yaw=180 if car!='3호차' else 0)
    for z in range(int(z0)+3,int(z1),6):
        p=part('Ceiling lamp',0,8.92,z,.55,.16,3.2,'DCE3C8','neon',solid=False);lamp(p,'DCE3C8',13,.32)
sign('Route map','무영 ─── ○ ─── ○ ─── ?',0,6.9,15.45,6,.8,'D8D2BE','2E3A37',yaw=0)
sign('Notice','다른 승객의 발밑을\n보지 마십시오',-4.72,5.6,-6,3.2,1.4,'C9C0A2','4A2A26',yaw=90)
sign('Notice','표가 없는 승객은\n내리실 수 없습니다',4.72,5.6,8,3.4,1.4,'C9C0A2','4A2A26',yaw=-90)
# Seat 7, rear carriage: the stub that starts the chapter.
for n,z in [(5,41),(6,38.5),(7,36),(8,33.5)]:
    sign('Seat number',str(n),-4.65,4.05,z,.8,.6,'202826','D8CFA8',yaw=90)
q=part('Ticket stub',-4,1.79,36,.95,.06,.55,'D9C9A0','smooth',yaw=12,solid=False)
interaction(q,'Stub','7번 좌석 표 조각','표 읽기')
# Emergency brake in the front carriage, and the front door that opens only after it.
part('Brake housing',4.75,5,-42,.35,1.5,1.1,'6C2A24','metal')
q=part('Emergency brake',4.4,4.55,-42,.35,.95,.3,'C2362C','smooth',solid=False)
interaction(q,'Brake','비상 제동 손잡이','당기기')
sign('Brake label','비상',4.62,6.05,-42,1.6,.45,'C2362C','F2E6CF',yaw=-90)
p=part('Door glow',0,3.2,-45.6,4.6,6.4,.1,'F2EBD5','neon',solid=False)
for x in [-1.15,1.15]:part('Sealed door',x,3.2,-44.75,2.3,6.4,.3,'4F5A55','metal',solid=False)
q=sign('Front door sign','다음 역',0,7.3,-44.55,5,1,'1D2626','D7C68F');interaction(q,'TrainExit','앞문','내리기')
part('Conductor window',0,5,44.85,4,2.2,.1,'111619','glass',solid=False)
note('Note1',-4,7.3,24,90)
note('Note2',4.05,1.79,-12,-20)
# Curtains drawn across every door vestibule: the only cover on the train.
for s in [-1,1]:
    for zc in alcoves:hidespot('curtain',s*5.15,zc,90 if s>0 else -90)
# Passengers. The server chooses which one casts no shadow each time it starts.
pfold=item(train,'Folder','Passengers')
looks=[('hat','2F3233'),('hair','4A4440'),('paper','3C3A44'),('bowed','5A4C3E'),('hat','2D3B39'),('hair','3B3236')]
def passenger(i,s,z,look,coat):
    global group
    group=item(pfold,'Folder',f'Passenger{i}')
    skin='958D7D'
    t=part('Torso',s*4.3,3.05,z,.85,1.9,1.45,coat,'smooth',solid=False)
    interaction(t,f'Passenger{i}','승객','표 달라고 하기')
    for dz in [-.36,.36]:
        part('Thigh',s*3.45,1.95,z+dz,1.5,.48,.55,coat,'smooth',solid=False)
        part('Shin',s*2.75,.98,z+dz,.46,1.62,.5,'2A2B2B','smooth',solid=False)
        part('Shoe',s*2.55,.16,z+dz,.95,.32,.55,'1B1A19','smooth',solid=False)
    for dz in [-.95,.95]:
        part('Arm',s*4.05,2.85,z+dz,.5,1.5,.42,coat,'smooth',solid=False)
        part('Hand',s*3.3,2.3,z+dz*.55,.45,.25,.35,skin,'smooth',solid=False)
    hy,hx=(4.25,s*3.95) if look=='bowed' else (4.55,s*4.25)
    part('Head',hx,hy,z,1.05,1.15,1.05,skin,'smooth',solid=False,shape=0)
    if look=='hat':
        part('Hat crown',hx,hy+.62,z,1.05,.5,1.05,'1E1F1F','smooth',solid=False)
        part('Hat brim',hx,hy+.4,z,1.6,.08,1.6,'1E1F1F','smooth',solid=False)
    elif look=='hair':
        part('Long hair',hx+s*.25,hy-.3,z,.5,1.9,1.15,'1C1B1A','smooth',solid=False)
        part('Hair crown',hx+s*.05,hy+.25,z,1.1,.6,1.12,'1C1B1A','smooth',solid=False)
    elif look=='paper':
        part('Newspaper',s*3.25,3.3,z,.08,1.5,1.9,'D2CDB8','smooth',solid=False)
    # A wall sconce behind each shoulder throws the passenger's silhouette across the aisle floor.
    f=part('Wall sconce',s*4.7,5.6,z+2.3,.3,.5,.5,'E9DDB4','neon',solid=False)
    glow=item(f,'PointLight','Sconce light');prop(glow,'bool','Shadows','true');prop(glow,'Color3','Color',color('F3E2B8'))
    prop(glow,'float','Range',13);prop(glow,'float','Brightness',1.9)
    group=train
for i,(s,z) in enumerate([(1,24),(-1,20),(-1,9),(1,-7),(1,-24),(-1,-37)],1):
    look,coat=looks[i-1]
    passenger(i,s,z,look,coat)
lighting=item(doc,'Lighting','Lighting')
prop(lighting,'string','TimeOfDay','03:18:00')
for k,v in [('Brightness',2.35),('ExposureCompensation',.15),('EnvironmentDiffuseScale',.52),('EnvironmentSpecularScale',.75),('ShadowSoftness',.32)]:
    prop(lighting,'float',k,v)
for k,c in [('Ambient','4B5058'),('OutdoorAmbient','737F89')]:prop(lighting,'Color3',k,color(c))
prop(lighting,'bool','GlobalShadows','true')
# Future lighting: every lantern, lamp and torch casts real shadows.
prop(lighting,'token','Technology',4)
atm=item(lighting,'Atmosphere','Dawn mist')
for key,value in [('Density',.30),('Offset',.08),('Haze',1.5),('Glare',.07)]:prop(atm,'float',key,value)
prop(atm,'Color3','Color',color('B4C1C8'));prop(atm,'Color3','Decay',color('828993'))
b=item(lighting,'BloomEffect','Lantern bloom')
for k,v in [('Intensity',.19),('Size',16),('Threshold',1.55)]:prop(b,'float',k,v)
grade=item(lighting,'ColorCorrectionEffect','Night grade')
prop(grade,'float','Saturation',-.14);prop(grade,'float','Contrast',.035)
prop(grade,'Color3','TintColor',color('FAF8F2'))
material=item(doc,'MaterialService','MaterialService')
prop(material,'bool','Use2022Materials','true')
rs=item(doc,'ReplicatedStorage','ReplicatedStorage')
item(rs,'RemoteEvent','ChapterSignal')
def script(parent,cls,name,filename):
    s=item(parent,cls,name)
    prop(s,'ProtectedString','Source',(ROOT/'src'/filename).read_text())
script(rs,'ModuleScript','Chapters','Chapters.luau')
ss=item(doc,'ServerScriptService','ServerScriptService')
script(ss,'Script','ChapterDirector','Director.server.luau')
script(ss,'Script','Dressing','Dressing.server.luau')
sp=item(doc,'StarterPlayer','StarterPlayer');prop(sp,'float','CameraMaxZoomDistance',12)
sc=item(sp,'StarterPlayerScripts','StarterPlayerScripts')
script(sc,'LocalScript','ChapterScreen','Screen.client.luau')
script(sc,'LocalScript','Dread','Dread.client.luau')
output=ROOT/'Shadowless Tales.rbxlx'
# External assets: models brought in from the Creator Store live in ServerStorage.ExternalAssets.
# When Studio saves the place, the folder is harvested into assets/external_assets.rbxmx so a
# rebuild never loses it. Scripts inside third-party models are always stripped.
ASSETS=ROOT/'assets'/'external_assets.rbxmx'
SCRIPTS={'Script','LocalScript','ModuleScript'}
def strip_scripts(node):
    for child in list(node):
        if child.tag=='Item' and child.get('class') in SCRIPTS:node.remove(child)
        else:strip_scripts(child)
def harvest():
    if not output.exists():return
    try:old=E.parse(output).getroot()
    except E.ParseError:return
    for store in old.findall("Item[@class='ServerStorage']"):
        for folder in store.findall("Item[@class='Folder']"):
            if folder.findtext("Properties/string[@name='Name']")!='ExternalAssets':continue
            strip_scripts(folder)
            # Non-ASCII part names get re-encoded on every Studio round trip; keep them plain.
            for name in folder.iter('string'):
                if name.get('name')=='Name' and name.text and not name.text.isascii():
                    name.text=' '.join(name.text.encode('ascii','ignore').decode().split()) or 'Part'
            keys={e.text for e in folder.iter('SharedString')}
            pack=E.Element('roblox',version='4');pack.append(folder)
            shared=old.find('SharedStrings')
            if shared is not None and keys:
                keep=E.SubElement(pack,'SharedStrings')
                for s in shared:
                    if s.get('md5') in keys:keep.append(s)
            ASSETS.parent.mkdir(exist_ok=True)
            E.ElementTree(pack).write(ASSETS,encoding='utf-8',xml_declaration=True)
            return
harvest()
if ASSETS.exists():
    pack=E.parse(ASSETS).getroot()
    storage=item(doc,'ServerStorage','ServerStorage')
    for folder in pack.findall('Item'):storage.append(folder)
    shared=pack.find('SharedStrings')
    if shared is not None:doc.append(shared)
E.ElementTree(doc).write(output, encoding='utf-8',xml_declaration=True)
print(output.name, '·',len(doc.findall('.//Item')),'instances')
