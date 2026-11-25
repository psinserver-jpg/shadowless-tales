# Red-over-blue taegeuk for the hongsalmun, on a transparent ground, with a dark rim.
import sys
from PIL import Image, ImageDraw
out=sys.argv[1]; S=1024; R=470; c=S//2; k=4  # draw large, then downsample for smooth edges
big=Image.new('RGBA',(S*k,S*k),(0,0,0,0)); d=ImageDraw.Draw(big)
C,Rk=c*k,R*k
red,blue,rim=(196,44,40,255),(34,72,150,255),(30,26,24,255)
d.ellipse([C-Rk-40*k//4,C-Rk-40*k//4,C+Rk+40*k//4,C+Rk+40*k//4],fill=rim)
d.ellipse([C-Rk,C-Rk,C+Rk,C+Rk],fill=blue)
d.pieslice([C-Rk,C-Rk,C+Rk,C+Rk],180,360,fill=red)
h=Rk//2
d.ellipse([C-Rk,C-h,C,C+h],fill=red)
d.ellipse([C,C-h,C+Rk,C+h],fill=blue)
big.resize((S,S),Image.LANCZOS).save(out)
