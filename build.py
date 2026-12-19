from pathlib import Path
import json,zipfile,base64
logo="<center><img width='288' height='105' src='data:image/png;base64,"+base64.b64encode(Path("polyCarousel-logo.png").read_bytes()).decode()+"'/></center>"
layouts="Linear horizontal,Linear vertical,Cover Flow,Circular 3D,Stack,Circular 2D,3D Sphere,Helix 3D,Polygon Path,Fan,Figure Eight,Spiral,Sine Ribbon,Racetrack"
spec=f"""Layout
Look|Preset|0|Manual,Clean Cover Flow,Social Reel Vertical,Product Showcase Ring,Photo Stack,Logo Wall Scroll,Testimonials|Choose Manual to use the layout selector. Looks apply offsets to styling.
Mode|Layout|2|{layouts}|Select a path in Manual mode
CX|Center X|0.5|0,1|Horizontal origin
CY|Center Y|0.5|0,1|Vertical origin
ImageScale|Image Size|1|0.05,2|Scale without changing spacing
Radius|Radius Scale|1|0,2|Scale circular paths
Angle|Start Angle / Line Angle|0|-180,180|Degrees
Orient|Orient To Shape|0|check|Rotate along the wheel
Tilt|3D tilt|18|-90,90|Degrees from horizontal
Face|Face Camera|0|check|Keep projected ring cards flat
Roll|Card Rotation Z|0|-180,180|Rotate all cards
PerCard|Rotation Per Card|0|-90,90|Additional degrees per index
NoiseSeed|Jitter Seed|1|1,100|Stable variation by slot
JPos|Jitter Position|0|0,1|In card widths
JRot|Jitter Rotation|0|0,90|In degrees
JScale|Jitter Scale|0|0,0.8|Fraction of size
Layer|Reverse Stacking|0|check|Draw distant cards last
Morph|Morph Amount|0|0,1|Blend toward target layout
Target|Morph To Mode|7|{layouts}|Destination geometry
Pitch|Helix Pitch|1|-2,2|Vertical spread
SizeCard|Card size|0.52|0.1,1.5|Longest edge in fractions of the shorter frame dimension
Ratio|Card aspect|1.33|0.3,3|Width divided by height
Gap|Spacing|1.09|0.3,2|Center pitch in card units
CropMode|Framing|0|Fit,Fill|Fit keeps the complete image inside the border. Fill intentionally crops
Motion
Travel|Direction|0|Left / Down / CW,Right / Up / CCW|Reverse travel along the selected path
Steps|Motion|1|Continuous,Step and hold,Manual beats|Manual uses only Scroll position
ManualOffset|Animate Offset|0|check|Use only Offset (Cards) for carousel position. Turn off to resume automatic travel
Scroll|Offset (Cards)|0|-6,6|Drag or keyframe in card units. Fractional values move between cards
Loop|Loop|1|check|Turn off to travel to the last item once
Stagger|Stagger (Frames/Image)|0|0,15|Delay each entrance and exit
EnterScale|Start Size|0.8|0,1|Size during intro and outro
EnterY|Start Offset Y|0|-1,1|Vertical entrance displacement
Cycles|Speed (laps per clip)|1|0,8|Whole laps loop cleanly
Hold|Hold weight|15|0,120|Relative stationary time per step
Move|Transition weight|9|0.1,120|Relative movement time per step
Curve|Easing|1|Linear,Ease in out,Back,Elastic,Bezier|Applied during each step transition
X1|Bezier X1|0.3|0,1|First time handle
Y1|Bezier Y1|0|-2,2|First value handle
X2|Bezier X2|0.7|0,1|Second time handle
Y2|Bezier Y2|1|-1,3|Second value handle
Intro|Intro frames|0|0,120|Fade in from transparent
Outro|Outro frames|0|0,120|Fade out to transparent
Style
Corners|Corner radius|0|0,0.5|Fraction of the smaller edge
Line|Border width|0|0,0.1|Fraction of the smaller edge
Edge|Border|1,1,1|rgb|Border color
Shade|Drop shadow|0|0,1|Shadow strength
FadeAway|Opacity falloff|0|0,1|Reduce opacity per slot
Shrink|Scale falloff|0|0,0.8|Reduce size per slot
Mirror|Reflection|0|0,1|Faded reflection beneath the card
ZoomActive|Active enlargement|0|0,1|Extra size at center
LightActive|Active brightness|0|0,1|Extra gain at center
DimAway|Inactive dim|0|0,1|Darken neighbors
MonoAway|Inactive desaturation|0|0,1|Remove color from neighbors
Items
FlipOrder|Reverse order|0|check|Reverse the compacted item list
Seed|Shuffle seed|0|0,9999|Change integer to reshuffle. Zero restores slot order
Labels|Caption location|0|Off,Below,Over lower edge|Enable Text+ labels
Backdrop
BackdropMode|Background|0|Transparent,Solid,Gradient,Blurred active|Set the background source
Base|Bottom|0.025,0.035,0.065|rgb|Solid or gradient bottom
TopTint|Top|0.16,0.2,0.32|rgb|Gradient top
Advanced
CPUOnly|Force CPU rendering|0|check|Disable GPU acceleration for troubleshooting
NearBoost|Proximity scale boost|0|0,2|Enlarge cards near the proximity point
PX|Proximity X|0.5|0,1|Horizontal point
PY|Proximity Y|0.5|0,1|Vertical point
Reach|Proximity radius|0.35|0.01,1|Distance in short frame edges
Pull|Attract / spread|0|-1,1|Positive attracts cards toward point
Drift|Camera drift|0|0,0.2|Orbit amplitude relative to frame
FocusBlur|Depth blur|0|0,12|Off-axis sampling radius in 1080 units
Shutter|Motion blur|0|check|Average multiple carousel positions
Samples|Blur quality|3|2,8|Temporal samples per frame
ResetLook|Reset preview|0|check|Render default numeric settings without losing edits"""
q=json.dumps
defs=[]
inputs=[]
tips=[]
# New ports use named IDs so saved numeric ports retain their original bindings.
extras={
 'ZoomActive': "ScaleEase|Scale easing|1|0,1|Soften active enlargement and scale falloff. Zero restores the original response",
 'Target': """Morph2|Morph Amount 2|0|0,1|Blend the current result toward a third layout
Target2|Morph To Mode 2|0|{layouts}|Second destination""".format(layouts=layouts),
 'Pitch': """Turns|Helix turns|1.5|0.25,5|Revolutions along the helix
CoverYaw|Side angle|56.7228217|0,85|Cover Flow side rotation in degrees
CoverSpread|Side spread|0.49|0.05,1.5|Pitch between neighboring side cards
StackX|Stack X offset|0.14|-1,1|Horizontal step in card widths
StackY|Stack Y offset|-0.09|-1,1|Vertical step in card heights
StackRot|Stack rotation|-4.29718346|-45,45|Rotation per step in degrees
StackSlide|Stack slide|0.42|0,1.5|Side excursion during a transition
Oval|Vertical stretch|1|0.05,3|Vertical radius multiplier
FanArc|Fan arc|100|5,330|Total spread in degrees
FanTurn|Fan rotation|1|0,1|How closely cards follow the fan
EightHeight|Crossing height|0.5|0,1.5|Figure eight lobe height
SpiralTurns|Spiral turns|1.5|0.25,5|Turns between inner and outer radius
SpiralInner|Inner radius|0.2|0,1|Inner radius relative to outer
RibbonHeight|Ribbon height|0.55|0,2|Amplitude in card heights
RibbonCycles|Ribbon cycles|1|0,5|Waves across the strip
Straight|Straight length|1|0,4|Length of each straight relative to radius""",
 'Loop': """WrapFade|Fade at wrap|0|check|Fade at the ends of open layouts before cards wrap
Hover|Wave Hover|0|check|Add a vertical wave to every layout
ContinuousWave|Continuous wave|0|check|Off follows carousel position and pauses during holds. On keeps hovering independently
WaveAmp|Wave amplitude|0.05|0,0.5|Peak displacement as a fraction of frame height
WaveSpeed|Wave cycles per clip|2|-12,12|Use whole cycles for seamless loops. Negative reverses travel
WaveCount|Waves across items|1|0,8|Phase spread across the entire set
WavePhase|Wave phase|0|-360,360|Starting phase in degrees
Damping|Wave damping|0|0,5|Attenuate the wave with distance from the active position"""
}
new_ids={line.split('|')[0] for block in extras.values() for line in block.splitlines()}
spec='\n'.join(row+('\n'+extras[row.split('|')[0]] if row.split('|')[0] in extras else '') for row in spec.splitlines())
def publish(id,label,src='CarouselEngine',port=None):
    # Keep existing published IDs stable when inserting the new motion switch.
    key=id if id in new_ids or id in ('ManualOffset','VertexCount') else 'Input'+str(1+sum(x.startswith('Input') for x in inputs))
    inputs.append(f'{key} = InstanceInput {{ SourceOp = "{src}", Source = "{port or id}", Name = "{label}", Page = "{page}", }},')
spec+='\nLayout\nVertexCount|Polygon vertices|5|3,12|Drag points in Fusion or connect a solid Polygon to Polygon Path'
spec+='\nItems'
for i in range(1,13):
    spec+=f'\nUse{i}|Use {i}|1|check|Include slot {i}\nRank{i}|Position {i}|{i}|0,13|Sort key before shuffle\nScale{i}|Size {i}|1|0.05,2|Individual card scale'
for row in spec.splitlines():
    if '|' not in row:
        page='Background' if row=='Backdrop' else row
        continue
    id,label,d,k,tip=row.split('|')
    for ch,val in zip('RGB' if k=='rgb' else [''],d.split(',')):
        name=label+(' '+ch if ch else '')
        defs.append('  {'+','.join([q(page),q(id+ch),q(name),val,q('0,1' if ch else k),q(tip)])+'},')
        publish(id+ch,name)
        tips.append(f'|{page}|{name}|{tip}|')
for id,exp in [('Now','time'),('First','comp.RenderStart'),('Last','comp.RenderEnd')]:
    defs.append('  {"Advanced","'+id+'","'+id+'",0,"-1000000,1000000","Driven by title range"},')
core=[f'{id} = Input {{ Expression = "{exp}", }},' for id,exp in [('Now','time'),('First','comp.RenderStart'),('Last','comp.RenderEnd')]]
core.append('Canvas = Input { SourceOp = "FrameCanvas", Source = "Output", },')
nodes=['FrameCanvas = Background { Inputs = { UseFrameFormatSettings = Input { Value = 1, }, TopLeftAlpha = Input { Value = 0, }, }, ViewInfo = OperatorInfo { Pos = { -220, 0 }, }, },']
page='Items'
for i in range(1,13):
    publish(f'Item{i}',f'Item {i}')
    publish('StyledText',f'Caption {i}',f'Label{i}')
    core.append(f'Title{i} = Input {{ SourceOp = "Label{i}", Source = "Output", }},')
    fields=['UseFrameFormatSettings = Input { Value = 1, },','StyledText = Input { Value = "", },']
    for key,v in [('Font','"Open Sans"'),('Style','"Regular"'),('Size','0.035'),('Red1','1'),('Green1','1'),('Blue1','1')]:
        if i==1: publish(key,'Caption '+key,'Label1')
        x='Value = '+v if i==1 else f'Expression = "Label1.{key}"'
        fields.append(f'{key} = Input {{ {x}, }},')
    nodes.append('Label%d = TextPlus { Inputs = { %s }, ViewInfo = OperatorInfo { Pos = { %d, %d }, }, },'%(i,' '.join(fields),-550+110*((i-1)%6),100+60*((i-1)//6)))
page='Layout'
for i in range(1,13): publish(f'Vertex{i}',f'Vertex {i}')
publish('PolygonPath','Polygon Path')
nodes.append('CarouselEngine = Fuse.OrbitCarousel { Inputs = {\n      '+'\n      '.join(core)+'\n    }, ViewInfo = OperatorInfo { Pos = { 110, 0 }, }, },')
setting='''{
 Tools = ordered() {
  polyCarousel = GroupOperator {
   UserControls = ordered() {
    Brand = { INPID_InputControl = "LabelControl", LINKID_DataType = "Number", LBLC_MultiLine = true, IC_NoLabel = true, INP_Passive = true, IC_NoReset = true, INP_External = false, LINKS_Name = [[%s]], IC_ControlPage = -1, },
   },
   Inputs = ordered() {
    %s
   },
   Outputs = { MainOutput1 = InstanceOutput { SourceOp = "CarouselEngine", Source = "Output", }, },
   ViewInfo = GroupInfo { Pos = { 0, 0 }, },
   Tools = ordered() {
    %s
   },
  },
 },
 ActiveTool = "polyCarousel",
}
'''%(logo,'\n    '.join(inputs),'\n    '.join(nodes))
Path('polyCarousel.setting').write_text(setting)
Path('polyCarousel.fuse').write_text('local banner = [['+logo+']]\nlocal specs = {\n'+'\n'.join(defs)+'\n}\n'+Path('engine.lua').read_text())
Path('Source.md').write_text('# polyCarousel.setting\n\n```lua\n'+setting+'```\n\n## Inspector reference\n\n|Page|Control|Help|\n|---|---|---|\n'+'\n'.join(tips))
with zipfile.ZipFile('polyCarousel.zip','w',zipfile.ZIP_DEFLATED) as z:
    for f in ['polyCarousel.setting','polyCarousel.fuse','Source.md','README.md','LICENSE','engine.lua','build.py','verify.py','polyCarousel-logo.png']:
        z.write(f)

