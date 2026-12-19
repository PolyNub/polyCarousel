FuRegisterClass("OrbitCarousel", CT_Tool, {
 REGS_Name="polyCarousel", REG_Fuse_NoEdit=true, REG_Fuse_NoReload=true, REGS_Category="Carousel",
 REGS_OpIconString="Orb", REG_NoObjMatCtrls=true, REG_NoMotionBlurCtrls=true, REG_TimeVariant=true,
})
local min,max,abs,cos,sin,floor,pi=math.min,math.max,math.abs,math.cos,math.sin,math.floor,math.pi
local function sat(t) return max(0,min(t,1)) end
local function mix(a,b,t) return a+(b-a)*t end
-- Mode numbers are persisted in .setting files. Append new modes only.
local presetModes={2,1,3,4,0,0}
local shownFor={
 Radius={3,5,6,7,8,9,10,11,13},Angle={0,1,3,5,6,7,8,9,10,11,12,13},
 Orient={5},Tilt={3,6,7},Face={3,6,7},Pitch={7},Turns={7},Oval={3,5,6},
 CoverYaw={2},CoverSpread={2},StackX={4},StackY={4},StackRot={4},StackSlide={4},
 FanArc={9},FanTurn={9},EightHeight={10},SpiralTurns={11},SpiralInner={11},
 RibbonHeight={12},RibbonCycles={12},Straight={13},VertexCount={8}
}
local waveFields={ContinuousWave=true,WaveAmp=true,WaveSpeed=true,WaveCount=true,WavePhase=true,Damping=true}
local function visibleFor(id,mode)
 for _,m in ipairs(shownFor[id]) do if m==mode then return true end end
 return false
end
function Create()
 controls={}; media={}; labels={}
 self:AddInput(banner,"Brand",{LINKID_DataType="Text",INPID_InputControl="LabelControl",
  LBLC_MultiLine=true,IC_NoLabel=true,IC_NoReset=true,INP_External=false,INP_Passive=true,IC_ControlPage=-1})
 vertices={}; pathMode=2; pathLook=0; pathCount=5; hoverOn=false; waveContinuous=false
 polygon=self:AddInput("Polygon Path","PolygonPath",{LINKID_DataType="Image",LINK_Main=26,INP_Required=false})
 canvas=self:AddInput("Canvas","Canvas",{LINKID_DataType="Image",LINK_Main=1})
 for i=1,12 do
  media[i]=self:AddInput("Item "..i,"Item"..i,{LINKID_DataType="Image",LINK_Main=i+1,INP_Required=false})
  labels[i]=self:AddInput("Caption "..i,"Title"..i,{LINKID_DataType="Image",LINK_Main=i+13,INP_Required=false})
 end
 for _,page in ipairs({"Layout","Motion","Style","Items","Background","Advanced"}) do
  self:AddControlPage(page)
  for _,s in ipairs(specs) do
   if s[1]==page then
    local a={LINKID_DataType="Number",INP_Default=s[4],INPID_InputControl="SliderControl",INPS_Description=s[6]}
    local lo,hi=s[5]:match("^([%d.-]+),([%d.-]+)$")
    if lo then
     a.INP_MinScale=tonumber(lo); a.INP_MaxScale=tonumber(hi)
     a.INP_MinAllowed=tonumber(lo); a.INP_MaxAllowed=tonumber(hi)
     if s[2]=="Scroll" then a.INP_MinAllowed=-100000;a.INP_MaxAllowed=100000 end
     a.INP_Integer=s[2]=="Samples" or s[2]=="Seed"
    elseif s[5]=="check" then a.INPID_InputControl="CheckboxControl"; a.INP_Integer=true
    else
     a.INPID_InputControl="ComboControl"; a.INP_Integer=true
     for item in s[5]:gmatch("[^,]+") do table.insert(a,{CCS_AddString=item}) end
    end
    local id=s[2]
    if id=="Mode" or id=="Look" or id=="VertexCount" or id=="Hover" or id=="ContinuousWave" then a.INP_DoNotifyChanged=true end
    if shownFor[id] then a.IC_Visible=visibleFor(id,2) end
    if waveFields[id] then a.IC_Visible=false end
    if s[2]=="VertexCount" then a.INP_Integer=true;a.IC_Visible=false end
    controls[s[2]]=self:AddInput(s[3],s[2],a)
   end
  end
  if page=="Layout" then
   local starts={{.5,.82},{.82,.59},{.70,.19},{.30,.19},{.18,.59},{.2,.72},{.25,.78},{.3,.8},{.34,.81},{.38,.82},{.42,.83},{.46,.83}}
   for i,v in ipairs(starts) do
    vertices[i]=self:AddInput("Vertex "..i,"Vertex"..i,{LINKID_DataType="Point",INPID_InputControl="OffsetControl",
     INPID_PreviewControl="PointControl",PCID_PrevPoint=i>1 and ("Vertex"..(i-1)) or nil,
     INP_DefaultX=v[1],INP_DefaultY=v[2],IC_Visible=false,PC_Visible=false})
   end
  end
 end
 out=self:AddOutput("Output","Output",{LINKID_DataType="Image",LINK_Main=1})
end
function NotifyChanged(inp,param,time)
 if not param or not controls then return end
 if inp==controls.Mode then pathMode=param.Value
 elseif inp==controls.Look then pathLook=param.Value
 elseif inp==controls.Hover or inp==controls.ContinuousWave then
  if inp==controls.Hover then hoverOn=param.Value==1 else waveContinuous=param.Value==1 end
  for id in pairs(waveFields) do
   if controls[id] then controls[id]:SetAttrs({IC_Visible=hoverOn and (id~="WaveSpeed" or waveContinuous)}) end
  end
  return
 elseif inp==controls.VertexCount then pathCount=param.Value
 else return end
 local mode=presetModes[pathLook] or pathMode
 local show=mode==8
 for id in pairs(shownFor) do
  if controls[id] then controls[id]:SetAttrs({IC_Visible=visibleFor(id,mode)}) end
 end
 for i,v in ipairs(vertices) do
  local visible=show and i<=pathCount
  v:SetAttrs({IC_Visible=visible,PC_Visible=visible})
 end
end
local function ease(t,c)
 if t<=0 or t>=1 or c.Curve==0 then return t end
 if c.Curve==1 then return t*t*(3-2*t) end
 if c.Curve==2 then return 1+(t-1)^2*(2.70158*t-1) end
 if c.Curve==3 then return 1-2^(-10*t)*cos(20*pi*t/3) end
 local function bez(u,a,b) return u*(3*(1-u)^2*a+3*u*(1-u)*b+u*u) end
 local l,h=0,1
 for j=1,16 do local m=(l+h)/2; if bez(m,c.X1,c.X2)<t then l=m else h=m end end
 return bez((l+h)/2,c.Y1,c.Y2)
end
local function position(c,n,f,len)
 if c.ManualOffset==1 then return c.Scroll end
 local t=f/len
 local p=t*c.Cycles*n
 if c.Loop==0 then p=sat(f/max(1,len-1)*c.Cycles)*(n-1) end
 if c.Steps==1 then
  local k=floor(p)
  p=k+ease(sat(1-(1-p+k)*(1+c.Hold/c.Move)),c)
 elseif c.Steps==2 then p=0 end
 return (p+c.Scroll)*(1-2*c.Travel)+(c.Loop==0 and c.Travel*(n-1) or 0)
end
-- Follow the exterior of a solid Fusion mask clockwise. Sample a sparse
-- grid to find the shape, then visit only boundary pixels at full resolution.
local function contour(img)
 local W,H=img.Width,img.Height
 local pixel=Pixel()
 local function filled(x,y)
  if x<0 or y<0 or x>=W or y>=H then return false end
  img:GetPixel(x,y,pixel)
  return pixel.A>=.5
 end
 local x,y
 for row=H-1,0,-max(1,floor(H/96)) do
  for col=0,W-1,max(1,floor(W/96)) do
   if filled(col,row) then x=col;y=row;break end
  end
  if x then break end
 end
 if not x then return end
 while filled(x,y+1) do y=y+1 end
 y=y+1
 local x0,y0=x,y
 local dx,dy={1,0,-1,0},{0,-1,0,1}
 local rx,ry={0,-1,-1,0},{-1,-1,0,0}
 local pts,dir={},1
 local stride=max(2,floor(max(W,H)/300))
 for j=0,20*(W+H) do
  if j%stride==0 then pts[#pts+1]={x/W,y/H} end
  x=x+dx[dir];y=y+dy[dir]
  if x==x0 and y==y0 then
   if #pts>=3 then
    -- Stable start at the highest vertex, including animated masks.
    local first=1
    for k=2,#pts do
     if pts[k][2]>pts[first][2] or (pts[k][2]==pts[first][2] and pts[k][1]<pts[first][1]) then first=k end
    end
    local sorted={}
    for k=1,#pts do sorted[k]=pts[(first+k-2)%#pts+1] end
    return sorted
   end
   return
  end
  local left=(dir+2)%4+1
  if not filled(x+rx[dir],y+ry[dir]) then dir=dir%4+1
  elseif filled(x+rx[left],y+ry[left]) then dir=left end
 end
end
local function perimeter(points,W,H)
 local edges,total={},0
 for i,v in ipairs(points) do
  local nextPt=points[i%#points+1]
  local dx,dy=(nextPt[1]-v[1])*W,(nextPt[2]-v[2])*H
  local length=math.sqrt(dx*dx+dy*dy)
  if length>1e-6 then
   edges[#edges+1]={x=(v[1]-.5)*W,y=(v[2]-.5)*H,dx=dx,dy=dy,start=total,len=length}
   total=total+length
  end
 end
 return function(t)
  local dist=(t%1)*total
  for _,e in ipairs(edges) do
   if dist<e.start+e.len then
    local u=(dist-e.start)/e.len
    return e.x+u*e.dx,e.y+u*e.dy
   end
  end
  return (points[1][1]-.5)*W,(points[1][2]-.5)*H
 end
end
local function path(mode,d,n,i,c,w,h)
 local a=2*pi*d/n+math.rad(c.Angle)
 local r=max(w,h)*c.Gap*c.Radius*max(.8,n/(2*pi))
 local x,y,z,rot,yaw,alpha=0,0,-abs(d),0,0,sat((n/2-abs(d))*2)
 if mode==9 then
  local theta=math.rad(c.FanArc)*d/n
  local turn=math.rad(c.Angle)
  local u,v=r*sin(theta),r*(cos(theta)-1)
  x=u*cos(turn)-v*sin(turn);y=u*sin(turn)+v*cos(turn)
  rot=turn-theta*c.FanTurn
 elseif mode==10 then
  x=r*sin(a); y=r*c.EightHeight*sin(2*a); z=cos(a);alpha=1
 elseif mode==11 then
  local t=d/n+.5
  local theta=2*pi*t*c.SpiralTurns+math.rad(c.Angle)
  local radius=r*mix(c.SpiralInner,1,t)
  x=radius*cos(theta);y=radius*sin(theta)
 elseif mode==12 then
  x=d*w*c.Gap;y=h*c.RibbonHeight*sin(2*pi*d*c.RibbonCycles/n+math.rad(c.Angle))
 elseif mode==13 then
  -- Arc length on a stadium with two semicircles and two straight runs.
  local L=c.Straight
  local u=(a/(2*pi)%1)*(2*L+2*pi)
  if u<L then x=u-L/2;y=1
  elseif u<L+pi then x=L/2+sin(u-L);y=cos(u-L)
  elseif u<2*L+pi then x=L/2-(u-L-pi);y=-1
  else local t=u-2*L-pi;x=-L/2-sin(t);y=-cos(t) end
  x=x*r;y=y*r;alpha=1
 elseif mode==8 then
  x,y=c.polygonAt(d/n+c.Angle/360)
  x=x*c.Radius;y=y*c.Radius;alpha=1
 elseif mode<=1 then
  local b=math.rad(c.Angle)+mode*pi/2
  local pitch=(mode==0 and w or h)*c.Gap
  x=d*pitch*cos(b); y=d*pitch*sin(b)
 elseif mode==2 then
  x=w*c.Gap*(d*c.CoverSpread+.32*max(-1,min(d,1))); yaw=-max(-1,min(d,1))*math.rad(c.CoverYaw)
 elseif mode==4 then
  x=w*c.Gap*(c.StackX*d+sin(pi*max(-1,min(1,d)))*c.StackSlide)
  y=h*c.StackY*abs(d); rot=math.rad(c.StackRot)*d
 elseif mode==5 then
  x=r*sin(a); y=-r*cos(a); z=cos(a); rot=a*c.Orient; alpha=1
 else
  local t=math.rad(c.Tilt)
  local b=0
  if mode==6 then b=math.asin((2*i-1)/n-1); a=a+i*2.399963-2*pi*(i-1)/n end
  local v=r*sin(b)
  if mode==7 then v=d*h*c.Pitch*.52; a=a*c.Turns else alpha=1 end
  x=r*sin(a)*cos(b); z=cos(a)*cos(b)
  y=v*cos(t)-r*z*sin(t); z=z*cos(t)+v/max(1,r)*sin(t)
  yaw=(1-c.Face)*math.asin(sin(a))*.93
 end
 if mode==3 or mode==5 or mode==6 then y=y*c.Oval end
 if c.WrapFade==0 then alpha=1 end
 return {x,y,z,rot,yaw,alpha}
end
-- Ease size independently of the motion curve and colour weighting.
local function scaleFactor(c,dist,n)
 local active=sat(1-dist)
 local strength=c.ScaleEase
 local weight=mix(active,active*active*(3-2*active),strength)
 -- Flatten the absolute-distance cusp at center and at the wrap seam.
 -- The cubic joins the original slope half a slot away.
 local edge=min(dist,n*.5-dist)
 local t=sat(2*edge)
 local adjustment=strength*edge*(1-t)^2
 local falloffDistance=dist+(dist<n*.25 and -adjustment or adjustment)
 return (1+c.ZoomActive*weight)/(1+c.Shrink*falloffDistance)
end
local function layout(c,items,W,H,f,len)
 local n=#items; local s=min(W,H); local cards={}
 if n==0 then return cards end
 local pos=position(c,n,f,len)
 local w=s*c.SizeCard*min(1,c.Ratio); local h=w/c.Ratio
 local phase=2*pi*f/len
 for i,item in ipairs(items) do
  local d=(i-1-pos+n/2)%n-n/2
  if n==1 and c.Mode~=8 and not (c.Morph>0 and c.Target==8) and not (c.Morph2>0 and c.Target2==8) then d=0 end
  local dist=n==1 and 0 or abs(d); local active=sat(1-dist)
  local P=path(c.Mode,d,n,i,c,w,h)
  if c.Morph>0 then
   local Q=path(c.Target,d,n,i,c,w,h)
   for k=1,6 do P[k]=mix(P[k],Q[k],c.Morph) end
  end
  if c.Morph2>0 then
   local Q=path(c.Target2,d,n,i,c,w,h)
   for k=1,6 do P[k]=mix(P[k],Q[k],c.Morph2) end
  end
  local function jitter(k) return 2*((sin(item.id*91+c.NoiseSeed*17+k)*11345.32)%1)-1 end
  local x=W*c.CX+P[1]+s*c.Drift*sin(phase)+w*c.JPos*jitter(1)
  local y=H*c.CY+P[2]+s*c.Drift*cos(phase)+w*c.JPos*jitter(2)
  if c.Hover==1 and c.WaveAmp>0 then
   -- A static wave belongs to the path, so successive cards inherit the
   -- same height at a given slot. Continuous mode retains the original timing.
   local angle=math.rad(c.WavePhase)+2*pi*d*c.WaveCount/n
   if c.ContinuousWave==1 then
    angle=phase*c.WaveSpeed+math.rad(c.WavePhase)+2*pi*(i-1)*c.WaveCount/n
   end
   y=y+H*c.WaveAmp*math.exp(-dist*c.Damping)*sin(angle)
  end
  local dx,dy=W*c.PX-x,H*c.PY-y
  local near=sat(1-math.sqrt(dx*dx+dy*dy)/(s*c.Reach))
  x=x+dx*near*c.Pull; y=y+dy*near*c.Pull
  local gate=1
  if c.Intro>0 then gate=sat((f-(i-1)*c.Stagger)/c.Intro) end
  if c.Outro>0 then gate=min(gate,sat((len-1-f-(n-i)*c.Stagger)/c.Outro)) end
  gate=gate*gate*(3-2*gate)
  y=y+s*c.EnterY*(1-gate)
  local scale=c.ImageScale*c["Scale"..item.id]*(1+jitter(3)*c.JScale)*(1+near*c.NearBoost)
  scale=scale*mix(c.EnterScale,1,gate)*scaleFactor(c,dist,n)
  local alpha=gate*P[6]/(1+c.FadeAway*dist)
  local angle=P[4]+math.rad(c.Roll+c.PerCard*(i-1)+c.JRot*jitter(4))
  cards[i]={x=x,y=y,w=w*scale,h=h*scale,z=P[3],rot=angle,yaw=P[5],a=alpha,
   active=active,dist=dist,item=item,id=item.id}
 end
 table.sort(cards,function(a,b)
  if a.z==b.z then return a.id<b.id end
  if c.Layer==1 then return a.z>b.z end
  return a.z<b.z
 end)
 return cards
end
local function blur(src,size)
 if size<.001 then return src end
 local dst=Image({IMG_Like=src})
 src:Blur(dst,{BLUR_Type=4,BLUR_Red=true,BLUR_Green=true,BLUR_Blue=true,BLUR_Alpha=true,
  BLUR_XSize=size,BLUR_YSize=size,BLUR_Blend=1,BLUR_Passes=2})
 return dst
end
local function sample(src,u,v,p)
 if u<0 or u>=1 or v<0 or v>=1 then return 0,0,0,0 end
 src:GetPixel(floor(u*src.Width),floor(v*src.Height),p)
 return p.R,p.G,p.B,p.A
end
-- Use identical UV bounds on CPU and GPU. Keep all four source corners
-- inside the rounded inner border, even for matching aspect ratios.
local function framing(src,w,h,c)
 local aspect=src.Width/src.Height
 if c.CropMode==1 then
  local r=aspect*h/w
  return min(1,1/r),min(1,r)
 end
 local small=min(w,h)
 local inset=min(.4*small,small*(c.Line+max(0,c.Corners-c.Line)*(1-1/math.sqrt(2)))+1)
 local height=min((w-2*inset)/aspect,h-2*inset)
 return w/(height*aspect),h/height
end
local function draw(dst,b,c)
 if b.a<=0 or min(b.w,b.h)<.01 then return end
 local W,H=dst.Width,dst.Height
 local p,q=Pixel(),Pixel()
 local function over(x,y,r,g,bl,a,k)
  if k<=0 or a<=0 then return end
  dst:GetPixel(x,y,q)
  local t=1-a*k
  q.R=r*k+t*q.R; q.G=g*k+t*q.G; q.B=bl*k+t*q.B; q.A=a*k+t*q.A
  dst:SetPixel(x,y,q)
 end
 local w,h=b.w,b.h
 local small=min(w,h); local radius=small*c.Corners
 local line=small*c.Line
 local ca,sa=cos(b.rot),sin(b.rot)
 local skew=sin(b.yaw)*.48; local width=w*cos(b.yaw)
 local shadow=c.Shade>0 and .12*small or 0
 local bx=.69*(abs(ca)*width+abs(sa)*h)+shadow+2
 local by=.69*(abs(sa)*width+abs(ca)*h)+shadow+2
 local left,right=max(0,floor(b.x-bx)),min(W-1,math.ceil(b.x+bx))
 local bot,top=max(0,floor(b.y-by)),min(H-1,math.ceil(b.y+by))
 if right<left or top<bot then return end
 local img=blur(b.item.img,c.FocusBlur*(1-b.active)/1080)
 local sx,sy=framing(img,w,h,c)
 local gain=(1+c.LightActive*b.active)*(1-c.DimAway*(1-b.active))
 local mono=c.MonoAway*(1-b.active)
 local function sdf(x,y)
  local dx,dy=abs(x)-w/2+radius,abs(y)-h/2+radius
  return min(0,max(dx,dy))+math.sqrt(max(dx,0)^2+max(dy,0)^2)-radius
 end
 for y=bot,top do
  for x=left,right do
   local dx,dy=x+.5-b.x,y+.5-b.y
   local u=(dx*ca+dy*sa)/width
   local den=1-skew*u
   if den>.1 then
    local xx,yy=w*u/den,(dy*ca-dx*sa)/den
    local sd=sdf(xx,yy)
    if shadow>0 and sd>-.5 then
     over(x,y,0,0,0,1,b.a*c.Shade*sat(.6-sdf(xx,yy+.035*small)/shadow))
    end
    if sd<.5 then
     local r,g,bl,a=sample(img,.5+xx/w*sx,.5+yy/h*sy,p)
     local l=(r*.2126+g*.7152+bl*.0722)*mono
     local edge=line>0 and sat(sd+line+.5) or 0
     local function color(v,e) return mix((v*(1-mono)+l)*gain,e,edge) end
     r,g,bl,a=color(r,c.EdgeR),color(g,c.EdgeG),color(bl,c.EdgeB),mix(a,1,edge)
     local k=b.a*sat(.5-sd)
     over(x,y,r,g,bl,a,k)
     if c.Mirror>0 then
      local ry=floor(2*b.y-h-y-2)
      if ry>=0 and ry<H then over(x,ry,r,g,bl,a,k*c.Mirror*sat(1-(y-b.y+h/2)*2/h)) end
     end
    end
   end
  end
 end
 local txt=b.item.txt
 if txt then
  local length=w*1.35
  local cy=b.y-h*.5+(c.Labels==1 and -.065 or .075)*w
  for y=max(0,floor(cy-w*.11)),min(H-1,math.ceil(cy+w*.11)) do
   for x=max(0,floor(b.x-length/2)),min(W-1,math.ceil(b.x+length/2)) do
    local r,g,bl,a=sample(txt,.5+(x-b.x)/length,.5+(y-cy)*txt.Width/(length*txt.Height),p)
    over(x,y,r,g,bl,a,b.a)
   end
  end
 end
end
local function background(dst,c,cards)
 local mode=c.BackdropMode
 dst:Clear()
 if mode==0 or (mode==3 and #cards==0) then return end
 local p=Pixel()
 if mode==1 then
  p.R=c.BaseR; p.G=c.BaseG; p.B=c.BaseB; p.A=1; dst:Fill(p); return
 end
 local img,sx,sy
 local W,H=dst.Width,dst.Height
 if mode==3 then
  local best=cards[1]
  for _,b in ipairs(cards) do if b.dist<best.dist then best=b end end
  img=blur(best.item.img,.045)
  local ratio=img.Width/img.Height*H/W
  sx=min(1,1/ratio); sy=min(1,ratio)
 end
 for y=0,H-1 do
  local t=y/max(1,H-1)
  p.R=mix(c.BaseR,c.TopTintR,t); p.G=mix(c.BaseG,c.TopTintG,t); p.B=mix(c.BaseB,c.TopTintB,t); p.A=1
  for x=0,W-1 do
   if img then sample(img,.5+((x+.5)/W-.5)*sx,.5+((y+.5)/H-.5)*sy,p) end
   dst:SetPixel(x,y,p)
  end
 end
end
local function settings(req)
 local c={}
 local reset=controls.ResetLook:GetValue(req).Value==1
 for _,s in ipairs(specs) do
  local key=s[2]
  if reset and key~="First" and key~="Last" and key~="Now" then c[key]=s[4]
  else c[key]=controls[key]:GetValue(req).Value end
 end
 local looks={
  {2,1,1,1,.25,.08,0},{1,1.26,.58,1,.4,0,2},{3,.66,1,1.1,.22,.24,2},
  {4,1.12,.78,1,.17,0,1},{0,.6,1.2,1.08,0,0,0},{0,1.3,1.15,1.2,.35,0,2}}
 local look=looks[c.Look]
 if look then
  c.Mode=look[1]; c.SizeCard=c.SizeCard*look[2]; c.Ratio=c.Ratio*look[3]; c.Gap=c.Gap*look[4]
  c.ZoomActive=c.ZoomActive*look[5]/.37; c.Mirror=max(c.Mirror,look[6])
  if c.BackdropMode==0 then c.BackdropMode=look[7] end
  if c.Look==4 then c.JRot=c.JRot+6 end
  if c.Look==5 then c.Shrink=0; c.FadeAway=0; c.DimAway=0; c.MonoAway=0; c.Steps=0 end
  if c.Look==6 then c.Labels=1 end
 end
 return c
end
-- One DVIP pass per visible layer. Fusion owns the textures and kernel cache.
local fields="float fw,fh,kind,cx,cy,cw,ch,cs,sn,skew,projected,sx,sy,radius,line,shade,shadow,opacity,gain,mono,er,eg,eb,mirror,br,bg,bb,tr,tg,tb;"
local kernel=[[
#define ORBIT_CLAMP(v) fminf(1.0f,fmaxf(0.0f,(v)))
__KERNEL__ void OrbitLayer(__CONSTANTREF__ OrbitArgs *p, __TEXTURE2D__ underTex, __TEXTURE2D__ cardTex, __TEXTURE2D_WRITE__ dst)
{
 DEFINE_KERNEL_ITERATORS_XY(x,y)
 if(x>=p->fw || y>=p->fh) return;
 float u=(x+0.5f)/p->fw, v=(y+0.5f)/p->fh;
 float4 col=to_float4(0.0f,0.0f,0.0f,0.0f);
 if(p->kind<3.5f){
  if(p->kind>2.5f){
   col=_tex2DVecN(cardTex,0.5f+(u-0.5f)*p->sx,0.5f+(v-0.5f)*p->sy,15);
  }else if(p->kind>0.5f){
   float t=p->kind>1.5f?v:0.0f;
   col=to_float4(p->br+(p->tr-p->br)*t,p->bg+(p->tg-p->bg)*t,p->bb+(p->tb-p->bb)*t,1.0f);
  }
 }else{
  col=_tex2DVecN(underTex,u,v,15);
  float dx=x+0.5f-p->cx,dy=y+0.5f-p->cy;
  if(p->kind>6.5f){
   float4 accum=to_float4(0.0f,0.0f,0.0f,0.0f);
   float total=0.0f;
   for(int tap=-12;tap<=12;tap++){
    float weight=13.0f-_fabs((float)tap);
    float a=fminf(1.0f-0.5f/p->fw,fmaxf(0.5f/p->fw,u+tap*p->sx));
    float b=fminf(1.0f-0.5f/p->fh,fmaxf(0.5f/p->fh,v+tap*p->sy));
    accum+=_tex2DVecN(cardTex,a,b,15)*weight;
    total+=weight;
   }
   col=accum*(1.0f/total);
  }else if(p->kind>5.5f){
   float4 nextCol=_tex2DVecN(cardTex,u,v,15);
   col=col+(nextCol-col)*p->opacity;
  }else if(p->kind>4.5f){
   float tx=0.5f+dx/p->cw,ty=0.5f+dy/p->ch;
   if(tx>=0.0f && tx<1.0f && ty>=0.0f && ty<1.0f){
    float4 labelPix=_tex2DVecN(cardTex,tx,ty,15);
    col=col*(1.0f-labelPix.w*p->opacity)+labelPix*p->opacity;
   }
  }else{
   for(int k=0;k<2;k++){
    if(k==1 && p->mirror<=0.0f) break;
    float yy=k==0?dy:-dy-p->ch-1.0f;
    float q=(dx*p->cs+yy*p->sn)/p->projected;
    float den=1.0f-p->skew*q;
    if(den<0.1f) continue;
    float lx=p->cw*q/den,ly=(yy*p->cs-dx*p->sn)/den;
    float ax=_fabs(lx)-p->cw*0.5f+p->radius;
    float ay=_fabs(ly)-p->ch*0.5f+p->radius;
    float mx=fmaxf(ax,0.0f), my=fmaxf(ay,0.0f);
    float sd=fminf(0.0f,fmaxf(ax,ay))+_sqrtf(mx*mx+my*my)-p->radius;
    if(k==0 && p->shade>0.0f && sd>-0.5f){
     float sy0=_fabs(ly+p->shadow*0.291667f)-p->ch*0.5f+p->radius;
     float sm=fmaxf(sy0,0.0f);
     float d=fminf(0.0f,fmaxf(ax,sy0))+_sqrtf(mx*mx+sm*sm)-p->radius;
     float sh=p->opacity*p->shade*ORBIT_CLAMP(0.6f-d/p->shadow);
     col=col*(1.0f-sh)+to_float4(0.0f,0.0f,0.0f,sh);
    }
    if(sd>=0.5f) continue;
    float tx=0.5f+lx/p->cw*p->sx,ty=0.5f+ly/p->ch*p->sy;
    float4 pix=to_float4(0.0f,0.0f,0.0f,0.0f);
    if(tx>=0.0f && tx<1.0f && ty>=0.0f && ty<1.0f) pix=_tex2DVecN(cardTex,tx,ty,15);
    float l=(pix.x*0.2126f+pix.y*0.7152f+pix.z*0.0722f)*p->mono;
    float g=(1.0f-p->mono)*p->gain;
    pix=to_float4(pix.x*g+l*p->gain,pix.y*g+l*p->gain,pix.z*g+l*p->gain,pix.w);
    float edge=p->line>0.0f?ORBIT_CLAMP(sd+p->line+0.5f):0.0f;
    pix=pix*(1.0f-edge)+to_float4(p->er,p->eg,p->eb,1.0f)*edge;
    float a=p->opacity*ORBIT_CLAMP(0.5f-sd);
    if(k==1) a*=p->mirror*ORBIT_CLAMP(-2.0f*yy/p->ch);
    col=col*(1.0f-pix.w*a)+pix*a;
   }
  }
 }
 _tex2DVec4Write(dst,x,y,col);
}
]]
local function pass(req,under,src,kind,c,b)
 local node=DVIPComputeNode(req,"OrbitLayer",kernel,"OrbitArgs",fields)
 local p=node:GetParamBlock(fields)
 local W,H=under.Width,under.Height
 p.fw=W;p.fh=H;p.kind=kind
 p.cx=0;p.cy=0;p.opacity=1
 if kind<=3 then
  p.br=c.BaseR;p.bg=c.BaseG;p.bb=c.BaseB
  p.tr=c.TopTintR;p.tg=c.TopTintG;p.tb=c.TopTintB
  local r=src.Width/src.Height*H/W
  p.sx=min(1,1/r);p.sy=min(1,r)
 elseif kind==7 then p.sx=b;p.sy=0
 elseif kind==8 then p.sx=0;p.sy=b
 elseif kind==6 then p.opacity=b
 else
  local w,h=b.w,b.h
  p.cx=b.x;p.cy=b.y;p.opacity=b.a
  if kind==5 then
   p.cy=b.y-h*.5+(c.Labels==1 and -.065 or .075)*w
   p.cw=w*1.35;p.ch=w*1.35*src.Height/src.Width
  else
   p.cw=w;p.ch=h;p.cs=cos(b.rot);p.sn=sin(b.rot)
   p.skew=sin(b.yaw)*.48;p.projected=w*cos(b.yaw)
   p.sx,p.sy=framing(src,w,h,c)
   local small=min(w,h)
   p.radius=small*c.Corners;p.line=small*c.Line
   p.shade=c.Shade;p.shadow=.12*small
   p.gain=(1+c.LightActive*b.active)*(1-c.DimAway*(1-b.active))
   p.mono=c.MonoAway*(1-b.active)
   p.er=c.EdgeR;p.eg=c.EdgeG;p.eb=c.EdgeB;p.mirror=c.Mirror
  end
 end
 node:SetParamBlock(p)
 node:AddSampler("RowSampler",TEX_FILTER_MODE_LINEAR,TEX_ADDRESS_MODE_BORDER,TEX_NORMALIZED_COORDS_TRUE)
 node:AddInput("underTex",under);node:AddInput("cardTex",src)
 local dst=Image({IMG_Like=under,IMG_DeferAlloc=true})
 node:AddOutput("dst",dst)
 if not node:RunSession(req) then error(tostring(node:GetErrorLog())) end
 return dst
end
local function accelerated(req,base,c,items,count,len)
 local result
 local backdrop,backgroundId
 local function soften(img,amount)
  if amount<.0001 then return img end
  local temp=pass(req,img,img,7,c,amount/12)
  return pass(req,temp,temp,8,c,amount*img.Width/img.Height/12)
 end
 for j=1,count do
  local f=c.Now-c.First+((j-.5)/count-.5)*.5
  local cards=layout(c,items,base.Width,base.Height,f,len)
  local src,id=base,0
  if c.BackdropMode==3 and #cards>0 then
   local best=cards[1]
   for _,b in ipairs(cards) do if b.dist<best.dist then best=b end end
   id=best.id;src=best.item.img
  end
  if id~=backgroundId then
   backgroundId=id
   backdrop=pass(req,base,src,c.BackdropMode,c)
   if id>0 then
    backdrop=soften(backdrop,.021)
    backdrop=soften(backdrop,.045)
   end
  end
  local dst=backdrop
  for _,b in ipairs(cards) do
   local extent=b.w+b.h
   if b.a>0 and min(b.w,b.h)>.01 and b.x+extent>0 and b.x-extent<base.Width and b.y+extent>0 and b.y-extent*2<base.Height then
    dst=pass(req,dst,soften(b.item.img,c.FocusBlur*(1-b.active)/1080),4,c,b)
    if b.item.txt then dst=pass(req,dst,b.item.txt,5,c,b) end
   end
  end
  if j==1 then result=dst else result=pass(req,result,dst,6,c,1/j) end
 end
 return result
end
function Process(req)
 local base=canvas:GetValue(req)
 if not base then out:Set(req,nil); return end
 local c=settings(req)
 if c.Mode==8 or (c.Morph>0 and c.Target==8) or (c.Morph2>0 and c.Target2==8) then
  local mask=polygon:GetValue(req)
  local pts=mask and contour(mask)
  if not pts then
   pts={}
   for i=1,c.VertexCount do
    local point=vertices[i]:GetValue(req)
    pts[i]={point.X,point.Y}
   end
  end
  c.polygonAt=perimeter(pts,base.Width,base.Height)
 end
 if req.Time then c.Now=req.Time end
 if c.Last==c.First then
  local ok,a,b=pcall(function() return self.Comp.RenderStart,self.Comp.RenderEnd end)
  if ok and type(a)=="number" and type(b)=="number" and b>a then
   c.First=a;c.Last=b
  else
   c.Last=c.First+119
  end
 end
 local items={}
 for i=1,12 do
  if c["Use"..i]==1 then
   local img=media[i]:GetValue(req)
   if img and img.Width>0 and img.Height>0 then
    local item={id=i,img=img,rank=c["Rank"..i]}
    if c.Labels>0 then item.txt=labels[i]:GetValue(req) end
    table.insert(items,item)
   end
  end
 end
 table.sort(items,function(a,b)
  if a.rank==b.rank then return a.id<b.id end
  return a.rank<b.rank
 end)
 local seed=c.Seed
 if seed>0 then
  for i=#items,2,-1 do
   seed=seed*48271%2147483647
   local j=1+seed%i; items[i],items[j]=items[j],items[i]
  end
 end
 if c.FlipOrder==1 then
  for i=1,floor(#items/2) do local j=#items+1-i; items[i],items[j]=items[j],items[i] end
 end
 local count=c.Shutter==1 and c.Samples or 1
 local len=max(1,c.Last-c.First+1)
 if DVIPComputeNode and c.CPUOnly==0 then
  local ok,gpu=pcall(accelerated,req,base,c,items,count,len)
  if ok then out:Set(req,gpu);return end
  print("polyCarousel GPU fallback: "..tostring(gpu))
 end
 local result
 for j=1,count do
  local f=c.Now-c.First+((j-.5)/count-.5)*.5
  local dst=Image({IMG_Like=base})
  local cards=layout(c,items,dst.Width,dst.Height,f,len)
  background(dst,c,cards)
  for _,b in ipairs(cards) do draw(dst,b,c) end
  if j==1 then result=dst else
   local a,b=Pixel(),Pixel()
   for y=0,dst.Height-1 do for x=0,dst.Width-1 do
    result:GetPixel(x,y,a); dst:GetPixel(x,y,b)
    a.R=mix(a.R,b.R,1/j); a.G=mix(a.G,b.G,1/j)
    a.B=mix(a.B,b.B,1/j); a.A=mix(a.A,b.A,1/j)
    result:SetPixel(x,y,a)
   end end
  end
 end
 out:Set(req,result)
end
