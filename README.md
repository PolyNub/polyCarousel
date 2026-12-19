# polyCarousel

![polyCarousel](polyCarousel-logo.png)

Animate up to 12 images or clips in DaVinci Resolve. Draw a polygon in Fusion and let your cards follow its perimeter, or use one of thirteen other layouts. Run a full loop automatically or keyframe the position in card units.

**[Download polyCarousel.zip](https://github.com/PolyNub/polyCarousel/releases/latest/download/polyCarousel.zip)** · [Inspector reference](Source.md#inspector-reference) · [Polygon Path](#polygon-path)

Designed for Resolve 19+. Version 1.1.1 was tested on Windows with Resolve Studio 21.1.1 using both the standalone Fuse and the Edit title. The package includes a standalone Fusion Fuse and an Edit page Title. No Python installation is needed to use either one.

## AI Usage Disclaimer
This project is 100% made with AI. Specifically, GPT-6.3 Astra was used heavily throughout the development of this project. Sorry.
This was a personal project and only intended for me to use. I'm putting this out there since it's a little mean not having this for everyone.

## Installation

1. Quit Resolve. Extract the ZIP. Use the row for your OS. Create missing folders.

|OS|Copy polyCarousel.setting into|Copy polyCarousel.fuse into|
|---|---|---|
|Windows|%APPDATA%\Blackmagic Design\DaVinci Resolve\Support\Fusion\Templates\Edit\Titles&#92;|%APPDATA%\Blackmagic Design\DaVinci Resolve\Support\Fusion\Fuses&#92;|
|macOS|~/Library/Application Support/Blackmagic Design/DaVinci Resolve/Fusion/Templates/Edit/Titles/|~/Library/Application Support/Blackmagic Design/DaVinci Resolve/Fusion/Fuses/|
|Linux|~/.local/share/DaVinciResolve/Fusion/Templates/Edit/Titles/|~/.local/share/DaVinciResolve/Fusion/Fuses/|

2. Restart Resolve. Open Edit → Effects Library → Titles and search for polyCarousel. Drag it to a video track. A blank title is expected until media is connected.
3. Select the title and open Fusion. Drag stills or clips from the Media Pool to the node area. Connect each MediaIn output to an Item input on the title. Use the input labels or the right-drag connection menu. Leave MediaOut attached. If the ports are hidden, expand the group and connect directly to CarouselEngine's Item inputs. Leave Canvas and Title inputs connected. Check the source frame range for short clips.
4. Return to Edit and select the title. In the Inspector start with Manual and Cover Flow. Set the duration, then choose a preset. If the Edit Inspector hides custom pages, select CarouselEngine in Fusion. If the title is missing, check Shift+Space in Fusion for polyCarousel, then paste the complete setting from Source.md into the node graph of a Fusion Composition and connect its output to MediaOut. If the core is missing, verify the Fuses folder and restart before using the setting.
5. Choose Clean Cover Flow, Social Reel Vertical, Product Showcase Ring, Photo Stack, Logo Wall Scroll or Testimonials. Looks apply offsets at render time. Choose Manual to remove overrides. To save a variation, right-click the group in Fusion → Settings → Save As, use a new .setting filename under Titles and restart. Reconnect media for new instances.

### Editing tips

- For a 120-frame title with five items and one lap, Hold 15 and Transition 9 give 15 stationary frames and 9 moving frames per item. Double the duration and both times double. Whole laps, Loop on and zero Intro/Outro give a repeating carousel. Use continuous motion to avoid pauses.
- For markers choose Manual beats, then keyframe Offset (Cards) to 0, 1, 2 and so on at each beat. Use stepped interpolation for cuts or ease into the keys in Fusion's Spline editor. The Fuse cannot automatically read Edit timeline markers. Manual position blur is not sampled across keys.
- Match Position numbers to the desired sequence. Fractional values insert an item between neighbors. Set Shuffle seed to zero for sorted order. Reverse order runs after shuffle. The size overrides, captions and media stay together.
- Enable Caption location and enter short labels. Choose an installed font and matching style. RGB channels are separate sliders. For long labels reduce Caption Size. Reset preview temporarily ignores numeric edits including slot disables. Turn it off to restore edits. Use Inspector reset arrows or a new title for permanent defaults.

## Layout and motion controls

Choose **Manual** in the Preset menu to select a layout. The standalone Fuse shows options for the main layout. For example, select Helix 3D to set its pitch and turns. To customize a morph destination, temporarily select it as the main layout, set its controls, then switch back. The Edit title may display additional published controls.

| Layout | Controls to try |
|---|---|
| Fan | Set the arc and rotate the cards along it. |
| Figure Eight | Adjust crossing height and radius. |
| Spiral | Set the inner radius and number of turns. |
| Sine Ribbon | Adjust wave height and cycles along the strip. |
| Racetrack | Set the straight length between the semicircles. |
| Stack | Change X and Y offsets, rotation and slide. |
| Cover Flow | Set side angle and spread. |
| Circular 2D, Circular 3D and 3D Sphere | Adjust vertical stretch. |

**Three layouts in one clip.** Set Layout to Circular 3D, Morph To Mode to Stack and Morph To Mode 2 to Fan. Begin with both amounts at 0. Animate Morph Amount to 1 while keeping Morph Amount 2 at 0. Then hold the first at 1 and animate Morph Amount 2 to 1. The second slider blends the current result toward the final destination.

**Style → Scale easing.** Set Active enlargement or Scale falloff above zero to see the effect. At 1 the size change eases into and out of the center. At 0 it follows the original response. This changes neither travel speed nor opacity.

**Wave Hover.** In Motion, enable Wave Hover. Leave **Continuous wave** off to make each card follow a fixed wave along the path. Stopping or reversing the carousel also stops or reverses the vertical movement. Use Waves across items to set the number of waves and Wave phase to shift the peaks. Whole wave counts meet smoothly on closed paths. Amplitude is a fraction of frame height. Damping reduces the displacement away from the active position.

Turn **Continuous wave** on for the original independent hover, including during holds. Wave cycles per clip appears only in this mode. Negative values reverse the wave and whole cycles loop seamlessly.

**Fade at wrap.** Disabled by default. On open paths a card can jump from one end to the other while visible. Turn this on to soften that switch. Intro, Outro and Opacity falloff remain independent. New instances start with zero scale falloff, active enlargement and other style effects.

## Polygon Path

Choose **Layout → Preset → Manual** and **Layout → Polygon Path**. For five images try Card size 0.32. The V2 banner is embedded in both files.

**Draw in Fusion.** Deselect the carousel before adding a Polygon mask. Draw one solid, closed shape and connect its output to **Polygon Path** on polyCarousel. Use the named input menu to distinguish this socket from Effect Mask. If the cards appear clipped, disconnect Effect Mask. Select the Polygon node to edit its points while viewing the carousel output. The carousel samples the filled contour clockwise from its highest point. The mask takes priority over built-in vertices. Avoid open strokes, holes, multiple islands and very thin shapes. These can give an incomplete contour or fall back to the vertices.

**Use viewer handles.** Leave Polygon Path disconnected. Set Polygon vertices to 3–12 and drag the numbered points with viewer controls enabled. Adjust the X/Y fields for precise placement. If the Title hides the handles, open the group and select CarouselEngine in Fusion. The final edge closes automatically. The start is Vertex 1.

Cards are spaced by distance around the perimeter in frame pixels. Motion → Animate Offset lets you scrub or keyframe the path. Start Angle shifts the start along the perimeter. Radius Scale resizes it around Center. To follow the mask exactly keep Center at 0.5, 0.5, Radius Scale at 1, Start Angle at 0 and jitter, attraction and drift off.

**Upgrading.** Close Resolve before replacing installed files. Keep only one copy of the Fuse. The internal ID Fuse.OrbitCarousel remains unchanged so existing nodes can resolve. Existing saved titles may retain previous labels and style values. Add a fresh polyCarousel title for the new controls and banner.

## Manual positioning and full-image framing

In Fusion, add polyCarousel with Shift+Space. Connect a Background at your timeline resolution to Canvas, media to Item 1 onward and Output to MediaOut. Canvas supplies dimensions. It does not count as an item. The Edit title supplies its own Canvas.

On Motion, enable **Animate Offset** and drag **Offset (Cards)**. Zero centers the first item, 0.5 moves halfway and 1 centers the second. Negative values move the other way. Keyframe this slider to set your own timing, or leave it unkeyframed to hold. Disable Animate Offset and choose Continuous or Step and hold for automatic travel. For a stationary camera also set Drift to zero.

New instances default to Layout → Framing → Fit. Fit preserves the entire source including transparent padding. Fill deliberately crops. Old instances may retain Fill. Titles saved before this update can use Motion → Manual beats or be replaced with a fresh title to expose the switch.

The standalone Fuse uses the composition range where available and falls back to 120 frames if no usable range is supplied. For other lengths set Advanced → First and Last to the inclusive frame range. The Edit title supplies these values via expressions.

## Five-minute check

1. **0:00–1:30** Connect five distinct stills, set 120 frames, one lap and step mode. Expect Item 1 at center, then a new centered image every 24 frames. Check a caption and switch to Circular 2D.
2. **1:30–2:15** Try 1080 × 1920 and Social Reel Vertical. Expect vertical movement, no source stretching and intentional cropping in Fill. Fit should reveal all of each source.
3. **2:15–3:00** Disconnect Item 3. Expect four stops 30 frames apart, with no empty stop. Reconnect it.
4. **3:00–4:00** Extend to 240 frames. Expect five 48-frame intervals. If unchanged, check First and Last on CarouselEngine against the Fusion render range.
5. **4:00–5:00** Set Continuous, horizontal, one lap, Loop on, shutter off, no intro or outro. Duplicate end to end. Step across the join. Expect one normal increment, with no repeated end frame or position jump. Repeat in reverse.

## Development

polyCarousel is an expandable GroupOperator. FrameCanvas (Background) supplies frame dimensions to CarouselEngine (polyCarousel Fuse). Item 1 through Item 12 take image connections. Label1 through Label12 (TextPlus) feed Title1 through Title12. Label1 shares Font, Style, Size and Red1/Green1/Blue1 via expressions. CarouselEngine.Output feeds the group output and MediaOut.

Now = time, First = comp.RenderStart and Last = comp.RenderEnd. The Fuse compacts connected enabled slots, sorts them, then applies shuffle and reversal. It computes phase from elapsed frames divided by Last − First + 1. Step motion remaps each fractional step after the hold. The renderer projects, sorts and composites cards back to front. Open paths optionally fade near the wrap boundary. This grouping avoids 12 independent copies of the animation expressions. Optional-input handling, dynamic draw order and per-frame projection are why the Fuse is required. No external scripting, Studio effects or Python are needed to use it.

Edit engine.lua for rendering changes and build.py for the Inspector and title definition. Run python build.py to regenerate the Fuse, Title, reference and release ZIP. Run python verify.py with the path to a Lua 5.1 shared library to run the offline tests. The default path uses Resolve's Windows library.

## Limitations and extension ideas

- Version 1.0 verified title insertion, Fuse registration, published control changes, image routing and rendered output in Resolve Studio on Windows. Inspector grouping, tooltip display, font inheritance and trim behavior still need manual verification. If help text is hidden use Source.md. If font inheritance fails, set the same font directly on the Label nodes. If trim values stay fixed, replace the First and Last expressions with the local start and inclusive end in Fusion.
- Designed for Resolve Free 19+ with square pixels. No live cross-platform certification. Geometry is projected in 2D with approximate perspective, painter's ordering and no physical occlusion. Depth crossings can swap overlapping cards. Wheel and sphere focus follows slot order. Morphing across open and closed paths may reveal a wrap. The blurred background switches at the nearest item. Video frames themselves must loop separately.
- A disconnected input is empty. Transparent connected images count as items. Off-range clips may disappear. Use stills for the seam test. Fit exposes transparent margins. Card styling is shared except for individual size, order, use and caption. Some reference controls such as From 1st Image, independent X/Y rotation and full Ultra animation and morph options are absent.
- The CPU fallback uses nearest sampling. Expect aliasing and slow 4K playback. Start at proxy resolution with captions, reflection, depth blur, motion blur and blurred background disabled. Cache the finished Fusion output or render in place. Motion blur averages 2–8 geometry samples with a half-frame shutter and does not interpolate source footage. Each sample costs another render. Twelve Text+ nodes may cost memory even when unused.
- To extend, edit path() in engine.lua and both layout lists in build.py. Rebuild with Python 3 using python build.py, then run python verify.py with a path to a Lua 5.1 shared library. Future improvements include easing graphs and native Inspector buttons.

Technical references include the [Blackmagic Fusion Fuse SDK](https://documents.blackmagicdesign.com/UserManuals/Fusion_Fuse_SDK.pdf) and [Fusion manual](https://documents.blackmagicdesign.com/UserManuals/FusionManual.pdf).

## License

[MIT](LICENSE) © 2026 PolyNub.

## Acknowledgments

The [Carousel tutorial by Sedako](https://www.youtube.com/watch?v=D0NYmZPXUHk) inspired this independent implementation.
- I did not copy the code from his implementation of the Carousel effect; I just had the AI make something adjacent (or one to one) with the effect.
