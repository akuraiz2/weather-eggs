"""Showcase: Voltwing Drake (Thunder). Writes storm_drake.json next to this file.
Badass + cubie details: armour plates, small scale cubes, glowing slit eyes, no face plate."""
import json, math, os
P=[142,92,255]; PD=[86,50,170]; PL=[190,160,255]; AR=[38,30,72]; AR2=[58,46,104]
G=[255,225,77]; GD=[214,150,30]; W=[236,236,248]; INK=[20,15,43]
parts=[]
def box(n,s,p,c,r=(0,0,0),neon=False): parts.append({"n":n,"s":list(s),"p":list(p),"r":list(r),"c":c,"neon":neon})
def rot(v,rx,ry,rz):  # Rx*Ry*Rz applied to v (Rz first)
    x,y,z=v; a=math.radians(rz); x,y=x*math.cos(a)-y*math.sin(a),x*math.sin(a)+y*math.cos(a)
    a=math.radians(ry); x,z=x*math.cos(a)+z*math.sin(a),-x*math.sin(a)+z*math.cos(a)
    a=math.radians(rx); y,z=y*math.cos(a)-z*math.sin(a),y*math.sin(a)+z*math.cos(a)
    return (x,y,z)
# torso + chest + belly plates
box("Body",(3.2,2.4,4.6),(0,3.3,0.5),P)
box("Chest",(2.8,2.2,1.4),(0,3.4,-1.9),PD)
for i,z in enumerate((-1.3,0.1,1.5)): box("Belly",(2.4,0.35,1.2),(0,2.05,z),PL)
# back armour: two dark plates + a grid of little scale cubes (the cubie detail)
box("Plate",(3.4,0.4,1.8),(0,4.6,-0.9),AR); box("Plate",(3.2,0.4,1.8),(0,4.55,1.1),AR2)
for ix,x in enumerate((-1.1,-0.37,0.37,1.1)):
    for iz,z in enumerate((-1.5,-0.9,-0.3,0.5,1.1,1.7)):
        box("Scale",(0.5,0.3,0.42),(x,4.92,z),PD if (ix+iz)%2 else P)
# spine crystals, big to small, diamond-turned
for i,(y,z,s) in enumerate(((5.6,-1.8,0.75),(5.5,-0.6,0.7),(5.4,0.6,0.62),(5.3,1.7,0.52),(4.9,2.9,0.42))):
    box("Spike",(s,s*1.4,s),(0,y,z),PL,(0,45,0)); box("SpikeCore",(s*0.45,s*1.5,s*0.45),(0,y+0.05,z),G,(0,45,0),True)
# neck + head
box("Neck",(1.9,1.8,1.6),(0,4.6,-2.8),PD,(-20,0,0)); box("Neck",(1.7,1.6,1.3),(0,5.3,-3.5),P,(-10,0,0))
box("Head",(2.3,1.7,2.2),(0,6.1,-4.5),P)
box("Snout",(1.7,0.95,2.1),(0,5.55,-6.6),P); box("MouthLine",(1.75,0.1,1.6),(0,5.12,-6.75),INK); box("SnoutTop",(1.2,0.28,1.9),(0,6.05,-6.55),AR2)
box("NoseHorn",(0.35,0.5,0.35),(0,6.35,-7.2),GD,(-25,0,0))
box("Jaw",(1.4,0.45,2.0),(0,4.9,-6.4),PD)
for x in (-0.55,-0.2,0.2,0.55): box("Tooth",(0.18,0.28,0.18),(x,5.2,-7.3),W)
for x in (-0.6,0.6): box("Fang",(0.22,0.5,0.22),(x,5.15,-7.05),W)
for sx in (-1,1):
    box("Nostril",(0.2,0.15,0.1),(sx*0.35,5.75,-7.66),INK)
    box("Brow",(1.1,0.4,0.9),(sx*0.62,7.05,-5.25),AR,(0,0,sx*-20))
    box("Eye",(0.9,0.32,0.14),(sx*0.6,6.55,-5.65),G,(0,0,sx*-20),True)
    box("EyeShade",(1.0,0.14,0.12),(sx*0.6,6.78,-5.66),INK,(0,0,sx*-20))
    box("EyeGlow",(0.36,0.14,0.06),(sx*0.55,6.55,-5.73),W,(0,0,sx*-20),True)
    box("Frill",(0.25,0.35,1.1),(sx*1.25,5.7,-3.9),AR2,(0,sx*25,0)); box("Frill",(0.2,0.3,0.9),(sx*1.3,6.15,-3.7),GD,(0,sx*30,0))
    # horns: 4 stepped cubes curling back
    for k,(dx,y,z,s,rx) in enumerate(((0.75,6.95,-4.1,0.55,-25),(0.95,7.4,-3.6,0.45,-45),(1.1,7.7,-3.0,0.36,-60),(1.2,7.85,-2.45,0.27,-75))):
        box("Horn",(s,s,s*1.6),(sx*dx,y,z),GD if k<3 else G,(rx,0,0),k==3)
    box("Ear",(0.25,0.6,0.7),(sx*1.25,6.6,-3.8),PD,(0,sx*20,sx*-25))
# legs: thigh with armour cap, shin, foot, 3 claws
for sx in (-1,1):
    for zl,front in ((-1.2,True),(2.0,False)):
        box("Leg",(1.2,1.5,1.4),(sx*1.55,2.4,zl),P)
        box("Shoulder",(1.4,0.45,1.6),(sx*1.6,3.25,zl),AR)
        box("Leg",(0.9,1.3,1.0),(sx*1.6,1.1,zl-0.1),PD)
        box("Foot",(1.1,0.45,1.4),(sx*1.6,0.22,zl-0.3),AR2)
        for cx in (-0.35,0,0.35): box("Claw",(0.18,0.2,0.4),(sx*1.6+cx,0.12,zl-1.1),W)
        box("Rune",(0.08,0.5,0.15),(sx*2.16,2.5,zl),G,(0,0,0),True)
# tail: 4 shrinking segments, then a lightning-bolt tip (3 boxes zig-zag)
for i,(y,z,s) in enumerate(((3.4,3.3,1.4),(3.7,4.6,1.1),(4.1,5.7,0.85),(4.6,6.6,0.6))):
    box("Tail",(s,s,1.4),(0,y,z),P if i%2==0 else PD,(-10-i*6,0,0))
box("TailBolt",(0.5,0.9,0.25),(0.15,5.3,7.1),G,(0,0,-25),True); box("TailBolt",(0.5,0.25,0.25),(0,5.75,7.1),G,(0,0,0),True)
box("TailBolt",(0.45,0.9,0.25),(-0.15,6.15,7.1),G,(0,0,-25),True)
# lightning cracks on the flanks
for sx in (-1,1):
    for (y,z,rz) in ((3.6,-0.6,30),(3.25,0.1,-30),(2.9,0.8,30)):
        box("Crack",(0.06,0.75,0.12),(sx*1.62,y,z),G,(0,0,0),True)
# chest core
box("Core",(0.7,0.7,0.2),(0,3.5,-2.62),G,(0,0,45),True); box("CoreRim",(1.05,1.05,0.15),(0,3.5,-2.58),AR,(0,0,45))
# wings: arm bones + 3 stepped membrane panels + gold edge, tilted up and swept back
for sx in (-1,1):
    rz, ry = sx*48, sx*-32
    base=(sx*1.5,4.7,-0.6)
    def place(n,s,local,c,neon=False):
        lx,ly,lz=local; v=rot((sx*lx,ly,lz),0,ry,rz)
        box(n,s,(base[0]+v[0],base[1]+v[1],base[2]+v[2]),c,(0,ry,rz),neon)
    place("Wing",(2.6,0.45,0.45),(1.3,0.1,0),AR)            # arm bone
    place("Wing",(2.2,0.38,0.38),(3.7,0.1,0.2),AR2)         # finger bone
    place("Wing",(0.45,0.45,0.45),(4.95,0.1,0.3),G,True)    # wing tip gem
    for k,(lx,lz,w,d) in enumerate(((1.4,1.2,2.6,2.0),(3.2,1.0,1.8,1.6),(4.4,0.75,1.0,1.1))):
        place("Wing",(w,0.14,d),(lx,-0.05,lz),PL if k!=1 else P)
        place("Wing",(w,0.16,0.12),(lx,-0.02,lz+d/2),G,True)  # glowing trailing edge
# floating sparks
for (x,y,z,s) in ((2.6,7.2,-3.0,0.22),(-2.9,6.4,1.4,0.18),(1.8,8.4,0.6,0.16),(-1.6,8.0,-4.6,0.2),(3.2,5.4,3.6,0.15)):
    box("Spark",(s,s,s),(x,y,z),G,(45,45,0),True)
json.dump({"id":"Showcase_VoltwingDrake","parts":parts},open(os.path.join(os.path.dirname(__file__),"storm_drake.json"),"w"))
print(len(parts),"boxes")
