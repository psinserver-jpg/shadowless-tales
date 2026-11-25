import sys,json,struct,os
src,out=sys.argv[1],sys.argv[2]
png=open(src,'rb').read()
w,h=3.0,1.0
pos=struct.pack('<12f',-w/2,-h/2,0, w/2,-h/2,0, w/2,h/2,0, -w/2,h/2,0)
nrm=struct.pack('<12f',*([0,0,1]*4))
uv=struct.pack('<8f',0,1, 1,1, 1,0, 0,0)
idx=struct.pack('<6H',0,1,2,0,2,3)+b'\0\0'
pad=lambda b:b+b'\0'*((4-len(b)%4)%4)
bins=[pos,nrm,uv,idx,pad(png)]
offs=[];o=0
for b in bins:offs.append(o);o+=len(b)
blob=b''.join(bins)
name=os.path.splitext(os.path.basename(src))[0]
g={"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],
 "nodes":[{"mesh":0,"name":name}],
 "meshes":[{"name":name,"primitives":[{"attributes":{"POSITION":0,"NORMAL":1,"TEXCOORD_0":2},"indices":3,"material":0}]}],
 "materials":[{"name":name,"pbrMetallicRoughness":{"baseColorTexture":{"index":0},"metallicFactor":0,"roughnessFactor":1},"doubleSided":True}],
 "textures":[{"source":0}],"images":[{"bufferView":4,"mimeType":"image/png"}],
 "buffers":[{"byteLength":len(blob)}],
 "bufferViews":[{"buffer":0,"byteOffset":offs[0],"byteLength":48},{"buffer":0,"byteOffset":offs[1],"byteLength":48},
   {"buffer":0,"byteOffset":offs[2],"byteLength":32},{"buffer":0,"byteOffset":offs[3],"byteLength":12},{"buffer":0,"byteOffset":offs[4],"byteLength":len(png)}],
 "accessors":[{"bufferView":0,"componentType":5126,"count":4,"type":"VEC3","min":[-w/2,-h/2,0],"max":[w/2,h/2,0]},
   {"bufferView":1,"componentType":5126,"count":4,"type":"VEC3"},{"bufferView":2,"componentType":5126,"count":4,"type":"VEC2"},
   {"bufferView":3,"componentType":5123,"count":6,"type":"SCALAR"}]}
j=json.dumps(g).encode();j+=b' '*((4-len(j)%4)%4)
data=struct.pack('<III',0x46546C67,2,12+8+len(j)+8+len(blob))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(blob),0x004E4942)+blob
open(out,'wb').write(data)
