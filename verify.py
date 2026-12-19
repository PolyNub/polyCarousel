"""Offline Lua parser and mock image regression tests. No Resolve session required."""
from pathlib import Path
import ctypes as ct,sys
lib=ct.CDLL(sys.argv[1] if len(sys.argv)>1 else r'C:\Program Files\Blackmagic Design\DaVinci Resolve\lua5.1.dll')
lib.luaL_newstate.restype=ct.c_void_p
L=ct.c_void_p(lib.luaL_newstate())
lib.luaL_openlibs(L)
lib.lua_tolstring.restype=ct.c_char_p
def run(src):
    if lib.luaL_loadstring(L,src.encode()) or lib.lua_pcall(L,0,0,0,0):
        raise ValueError(lib.lua_tolstring(L,-1,None))
run('''
function FuRegisterClass() end
local inputs={}
local values={}
self={AddControlPage=function() end,AddInput=function(_,name,id,a)
 assert(not inputs[id],id)
 inputs[id]=true
 return {attrs=a,SetAttrs=function(obj,attrs)
  for k,v in pairs(attrs) do obj.attrs[k]=v end
 end,GetValue=function()
  if a.LINKID_DataType=="Image" or a.LINKID_DataType=="Mask" then return values[id] end
  if a.LINKID_DataType=="Point" then return {X=a.INP_DefaultX,Y=a.INP_DefaultY} end
  return {Value=values[id] or a.INP_Default}
 end}
end,AddOutput=function() return {Set=function(_,req,img) values.result=img end} end}
function Pixel() return {R=0,G=0,B=0,A=0} end
function Image(a)
 local o={Width=a.IMG_Like.Width,Height=a.IMG_Like.Height}
 function o:Clear() self.bg=Pixel() end
 function o:Fill(p) self.bg=p end
 function o:Blur(dst) dst.bg=self.bg end
 function o:GetPixel(x,y,p)
  assert(x>=0 and y>=0 and x<self.Width and y<self.Height)
  local c=self[y*self.Width+x] or self.bg
  p.R,p.G,p.B,p.A=c.R,c.G,c.B,c.A
 end
 function o:SetPixel(x,y,p)
  assert(x>=0 and y>=0 and x<self.Width and y<self.Height)
  assert(p.A>=0 and p.A<=1.00001)
  self[y*self.Width+x]={R=p.R,G=p.G,B=p.B,A=p.A}
 end
 o:Clear();return o
end
''' + Path('polyCarousel.fuse').read_text()+'''
Create()
assert(not controls.Pitch.attrs.IC_Visible)
for mode=0,13 do
 NotifyChanged(controls.Mode,{Value=mode},0)
 assert(controls.Pitch.attrs.IC_Visible==(mode==7))
 assert(controls.VertexCount.attrs.IC_Visible==(mode==8))
 assert(vertices[1].attrs.PC_Visible==(mode==8))
 assert(controls.StackRot.attrs.IC_Visible==(mode==4))
 assert(controls.Straight.attrs.IC_Visible==(mode==13))
end
NotifyChanged(controls.Look,{Value=1},0)
assert(controls.CoverYaw.attrs.IC_Visible and not controls.Straight.attrs.IC_Visible)
NotifyChanged(controls.Hover,{Value=1},0)
assert(controls.WaveAmp.attrs.IC_Visible and controls.ContinuousWave.attrs.IC_Visible)
assert(not controls.WaveSpeed.attrs.IC_Visible)
NotifyChanged(controls.ContinuousWave,{Value=1},0)
assert(controls.WaveSpeed.attrs.IC_Visible)
NotifyChanged(controls.Hover,{Value=0},0)
assert(not controls.WaveAmp.attrs.IC_Visible and not controls.WaveSpeed.attrs.IC_Visible)
local function make(w,h,r)
 local o=Image({IMG_Like={Width=w,Height=h}})
 o:Fill({R=r,G=.4,B=.5,A=1});return o
end
values.Canvas=make(64,36,0)
local defaults=settings({})
for _,key in ipairs({"Corners","Line","Shade","FadeAway","Mirror","LightActive","DimAway","MonoAway"}) do assert(defaults[key]==0,key) end
assert(defaults.ZoomActive==0 and defaults.Shrink==0 and defaults.WrapFade==0)
local c=settings({})
local items={{id=1},{id=2},{id=3},{id=4}}
local function card(i,t)
 for _,b in ipairs(layout(c,items,1920,1080,t,120)) do if b.id==i then return b end end
end
for _,m in ipairs({0,1,2,4,7,9,11,12}) do
 c.Mode=m;c.WrapFade=0;assert(card(3,0).a==1)
 c.WrapFade=1;assert(card(3,0).a==0)
end
c.WrapFade=0;c.Intro=8;assert(card(1,0).a==0);c.Intro=0
c.Mode=0;c.Target=1;c.Target2=10
local h=card(2,0);assert(h.x>960 and h.y==540)
c.Morph=1;local v=card(2,0);assert(math.abs(v.x-960)<1e-4 and v.y>540)
c.Morph2=1;local third=card(2,0)
c.Mode=10;c.Morph=0;c.Morph2=0
local direct=card(2,0);assert(math.abs(third.x-direct.x)+math.abs(third.y-direct.y)<1e-5)
c.Mode=0;c.Hover=1;c.ManualOffset=1;c.WavePhase=90;c.WaveCount=0
assert(math.abs(card(1,0).y-594)<.001)
c.Damping=1;assert(math.abs(card(2,0).y-(540+54/math.exp(1)))<.001)
assert(math.abs(card(1,120).y-card(1,0).y)<.001)
assert(c.ContinuousWave==0)
c.WavePhase=0;c.WaveCount=1;c.Damping=0
assert(card(2,0).y==card(2,15).y)
local startY=card(2,0).y
c.Scroll=.5;assert(card(2,0).y<startY and card(2,0).y>540)
c.Scroll=1;assert(card(3,15).y==startY and card(2,15).y==540)
c.Scroll=0;c.ManualOffset=0;c.Steps=1
assert(card(2,0).y==card(2,12).y and card(3,30).y==startY)
c.ContinuousWave=1;assert(math.abs(card(2,0).y-card(2,12).y)>1)
assert(visibleFor("Pitch",7) and not visibleFor("Pitch",3))
assert(visibleFor("StackX",4) and not visibleFor("StackX",2))
local sc={ZoomActive=.4,Shrink=.2,ScaleEase=1}
for _,n in ipairs({2,3,5,12}) do
 local prev=scaleFactor(sc,0,n)
 assert(prev==1.4)
 for j=1,100 do
  local d=n*j/200
  local v=scaleFactor(sc,d,n)
  assert(v<=prev and v>0)
  prev=v
  sc.ScaleEase=0
  assert(math.abs(scaleFactor(sc,d,n)-(1+.4*sat(1-d))/(1+.2*d))<1e-9)
  sc.ScaleEase=1
 end
 assert(math.abs(scaleFactor(sc,0,n)-scaleFactor(sc,.00001,n))<1e-8)
 assert(math.abs(scaleFactor(sc,n/2,n)-scaleFactor(sc,n/2-.00001,n))<1e-8)
end
sc.Shrink=0
assert(scaleFactor(sc,.5,5)==1.2 and scaleFactor(sc,1,5)==1)
assert(scaleFactor(sc,.99999,5)-1<1e-8)
local rect=perimeter({{0,1},{1,1},{1,0},{0,0}},200,100)
local x,y=rect(1/3)
assert(x==100 and y==50)
assert(rect(-1)==rect(0) and rect(0)==rect(1))
local mask=Image({IMG_Like={Width=64,Height=36}})
for y=6,29 do for x=10,53 do if x<30 or y<18 then mask:SetPixel(x,y,{R=0,G=0,B=0,A=1}) end end end
local outline=assert(contour(mask))
assert(#outline>40)
assert(contour(Image({IMG_Like=mask}))==nil)
values.ManualOffset=1;values.Scroll=-1.5;values.Look=5
local manual=settings({})
assert(manual.CropMode==0)
for _,f in ipairs({0,24,72,119}) do assert(position(manual,5,f,120)==-1.5) end
for _,ratio in ipairs({1697/2400,1,1.33,16/9}) do
 local sx,sy=framing({Width=ratio,Height=1},532,400,manual)
 assert(sx>=1 and sy>=1 and math.abs((532/sx)/(400/sy)-ratio)<.00001)
end
values.ManualOffset=0;values.Scroll=0;values.Look=0
self.Comp={}
Process({Time=24})
assert(values.result)
values.Last=119
Process({})
assert(not next(values.result, "bg") or values.result.bg.A==0)
for _,i in ipairs({1,2,4,6,12}) do
 values["Item"..i]=make(8+i,10,i/12)
 values["Title"..i]=make(24,12,1)
end
for mode=0,13 do
 values.Mode=mode
 for direction=0,1 do for step=0,1 do for curve=0,4 do
  values.Travel=direction;values.Steps=step;values.Curve=curve
  local c=settings({})
  assert(math.abs(math.abs(position(c,5,120,120))-5)<1e-6)
  assert(math.abs(position(c,5,30,120)-position(c,5,60,240))<1e-6)
  values.Now=0;Process({});local first=values.result
  values.Now=120;Process({})
  local visible=0
  for k=0,64*36-1 do
   local a,b=first[k] or first.bg,values.result[k] or values.result.bg
   assert(math.abs(a.R-b.R)+math.abs(a.A-b.A)<.00001)
   visible=visible+a.A
  end
  assert(visible>1)
 end end end
end
values.Mode=8;values.PolygonPath=mask; Process({}); assert(values.result)
values.PolygonPath=nil
values.Canvas=make(36,64,0)
values.Now=23;values.Labels=1;values.Shutter=1;values.FocusBlur=6;values.Mirror=.2
values.Seed=27;values.FlipOrder=1;values.Morph=.35
for i=0,6 do values.Look=i;values.BackdropMode=i%4;Process({}) end
function ordered() return function(t) return t end end
for _,k in ipairs({"GroupOperator","GroupInfo","InstanceInput","InstanceOutput","TextPlus","Background","OrbitCarousel","OperatorInfo","Input"}) do _G[k]=function(t) return t end end
Fuse={OrbitCarousel=OrbitCarousel}
local doc='''+Path('polyCarousel.setting').read_text()+'''
local g=doc.Tools.polyCarousel
for _,v in pairs(g.Inputs) do
 assert(g.Tools[v.SourceOp],v.SourceOp)
 if v.SourceOp=="CarouselEngine" then assert(inputs[v.Source],v.Source)
 else assert(g.Tools[v.SourceOp].Inputs[v.Source],v.Source) end
end
for k,v in pairs(g.Tools.CarouselEngine.Inputs) do
 assert(inputs[k],k)
 if v.SourceOp then assert(g.Tools[v.SourceOp]) end
end
''')
print('Lua parse, references, style, polygon contour, wave, morph, fade, 280 loop and timing cases, empty canvas and 7 portrait renders passed')
