# Tofu Dactyl v2 split keyboard

3d model files and build guide for the “Tofu Dactyl” style split ergonomic keyboard

<img width="300" alt="0_cover_shot_w_title" src="doc%20images/0_cover_shot_w_title.jpg" />
<img width="300" alt="0_cover_shot_w_wood_palmrest" src="doc%20images/0_cover_shot_w_wood_palmrest.jpg" />

Youtube typing test with numbers and symbols, QWERTY layout:

[<img width="300" alt="Screenshot 2026-12-04 211435" src="https://github.com/user-attachments/assets/b2f50f6a-2076-4041-adfa-77fb96ba7180" />](https://www.youtube.com/shorts/okc6gdKXII8)


## Overview

A 3d-printed, 56-keys, handwired split keyboard design, inspired by: 
- mech keyboards w/ minimalist designs like the KBDfans Tofu, Qwertykeys Neo, and Qi65. 
- split keyboards w/ curved keywell shapes like the Glove80 and various dactyl variants.

Meant to be used with palm rests, but a no palm-rest version is included. Compatible with low-profile Choc v1 & Choc v2 switches, and low-profile keycaps. The switch plate is mx-spaced. Rotary knobs and oled displays optional. 

> [!Note]
> Not compatible with standard MX switches. Any tall MX keycaps will collide with each other due to the curved nature of the switch plate.

> [!Tip]
> **Wireless version:** this fork adds a Bluetooth build with ZMK, a nice!nano v2 (or a compatible nRF52840 Pro Micro clone) and a LiPo battery in each half, with no TRRS cable. Three parts are reprinted; the case is unchanged. See [Wireless build (ZMK)](#wireless-build-zmk). Open items are in [TODO.md](TODO.md).


#### Changelog: 

<details>
<summary>12/15/2026: wireless remix (fork, untested)</summary>

- New: `Tofu Dactyl v2 case model files/wireless/tofu_wireless.scad`, an OpenSCAD remix of the published STLs (the Fusion 360 source isn't public).
- MCU tray: the TRRS cradle is replaced by a cradle for an SS12D00G4 slide switch (power switch). Its knob comes out through the old TRRS hole, so the **case is reused as is**.
- Bottom plates (all three variants): low walls to locate a 603450 LiPo.
- Switch plates (both variants): pocket under the display window for a nice!view.
- New: ZMK firmware config in `config/` and `build.yaml` at the repo root (the layout ZMK's GitHub build expects) (shield `tofu_dactyl`, pinned to ZMK v0.3) and a GitHub Actions build.
- STLs in `Tofu Dactyl v2 case model files/stl-models-wireless/`. The STEP and DXF files are still the wired v2.

</details>

<details>
<summary>12/3/2026: v2 finished</summary>

- Separated switch plate from case body for easier handwiring and doing two-tone case colors
- Added separate accent strips
- Revised the overall design again in Fusion 360 for a more polished look
- Sticked with MX-spacing switch plate; no choc-spacing version for now.
- Provided full 3D model files this time (STL, STEP, DXF) + handwiring guide here.

</details>

<details>
<summary>6/14/2026: v1 finished (old)</summary>

- Made first version using Fusion 360 and Cosmos Generator Pro.
- Switch plate and case body are one singular 3D model; less easy to handwire.
- Modeled the firmware mainly after the Sofle’s similar layout.
- Incomplete 3D files provided; manually had to cut an acrylic bottom plate.
- I wouldn’t recommend v1 anymore, but you can check out the files in [Printables](https://www.printables.com/model/1752933-tofu-dactyl-v1-split-keyboard-case).

</details>

## Bill of materials:

<details>
<summary><b>Core electronics & switches 📋</b></summary>

| Component | Quantity | Notes / Specifications |
| :--- | :--- | :--- |
| **Choc v1 or Choc v2 switches** | 56 pcs | Low-profile mechanical switches |
| **Choc v1 or Choc v2 keycaps** | 56 pcs | 54x 1u size + 2x 1.25u–1.5u size for the big thumb keys |
| **Kailh 1350 hotswap sockets** | 56 pcs | Recommended, easier to solder wires onto these than soldering directly onto the switch’s pin legs. |
| **1N4148 diodes** | 56 pcs | Through-hole version |
| **RP2040 Type-C 16MB microcontroller** | 2 pcs | Or your preferred compatible Pro Micro MCU with a similar footprint so it fits in the tray. |
| **Male right angle pin headers** | 48 pcs | 2.54 standard pitch, enough pieces to fill the two microcontrollers. For standard dupont wires to plug into. |
| **PJ-320A TRRS jacks** | 2 pcs | 4-pole version |
| **TRRS cable** | 1 pc | |

</details>

<details>
<summary><b>Wireless version: what changes 📋</b></summary>

Replaces the RP2040 boards, TRRS jacks and TRRS cable above. Everything else (switches, sockets, diodes, wiring, standoffs) stays the same.

| Component | Quantity | Notes / Specifications |
| :--- | :--- | :--- |
| **nice!nano v2** or a compatible nRF52840 Pro Micro clone | 2 pcs | Pro Micro footprint with a **mid-mount** USB-C (the board is ~3.2 mm thick), so it sits in the same tray and lines up with the case's USB-C hole. Clones sold as "nice!nano 2.0 compatible" (pins labelled 006, 008, 017 … and B+/B− pads next to the USB-C) use the same firmware. |
| **603450 LiPo battery** | 2 pcs | 3.7 V, nominally 6 × 34 × 50 mm, ~1000–1200 mAh, with a protection board. The pocket takes the datasheet maximum for a protected 603450 pack: 35 × 53 mm and 7 mm thick, board included. Measure yours before printing. |
| **SS12D00G4 slide switch** (SPDT, 2.54 mm pins, 4 mm knob) | 2 pcs | Power switch, in the old TRRS hole. |
| **JST-PH 2.0 plug + socket pairs** | 2 pairs | Optional: lets you unplug the battery when the bottom plate comes off. Check the battery's polarity with a meter; cheap batteries are wired both ways round. |
| **nice!view** | 2 pcs | Optional, replaces the 0.91″ OLED (an OLED cuts ZMK battery life from weeks to days). 36 × 14 × 2.9 mm. |
| **Female pin header, 5 pins**, or short wires | 2 pcs | For the nice!view. |
| **Right-angle headers** | as before | Buy the kind with short straight pins on one side and long bent pins on the other, so the plastic strip lies on the board (photos in section e). See [fit check](#fit-check-both-halves-modelled) for the other kind. |

</details>

<details>
<summary><b>[Optional] oled displays & rotary encoders 📋</b></summary>

| Component | Quantity | Notes / Specifications |
| :--- | :--- | :--- |
| **Rotary encoders** | 2 pcs | EC11 or EC12, 15–20mm tall |
| **Rotary knobs** | 2 pcs | recommended size approx. 16x16x11mm |
| **0.91" OLED displays** | 2 pcs | Optional; I2C screens (left and right halves) |

</details>

<details>
<summary><b>3D printed parts 📋</b></summary>

| Component | Quantity | Notes / Specifications |
| :--- | :--- | :--- |
| **Case & switch plate** | 1 pair | Left + right, 3D printed |
| **Bottom plate** | 1 pair | Left + right, either 3D printed using the provided STL files or acrylic sheet cut using DXF file |
| **MCU & TRRS trays** | 1 pair | Left + right, 3D printed. Wireless version: `stl-models-wireless/…mcu and power switch holder.stl` instead. |
| **Split palm rests** | 1 pair | Left + right, 3D printed or can use 3rd party like wood rests, faux leather etc., as long as similar dimensions with case. |

</details>

<details>
<summary><b>Handwiring & mounting hardware 📋</b></summary>

| Component | Quantity | Notes / Specifications |
| :--- | :--- | :--- |
| **22–24 AWG solid core copper wire** | 1–2 meters | For wiring the switch columns. Could also be stranded wire but columns won't move around so solid is fine |
| **standard Dupont wires** | ~50pcs of 15-20cm long dupont wires, pretty cheap and usually comes pre-made with various M-F, M-M, F-F options. Get in female+male pairs | For the wires that connect between the switch plate matrix and MCUs. They're usually stranded copper wire, which is easier to work with than solid core wire since these will bend around a lot inside the case. |
| **DuPont 12p housing shells**  double-row (2×6) version | 4 pcs | easier to plug/unplug the connection between switch plate and MCU |
| **Heat shrinks** | As needed | Optional, to help color code your wires. In my case it was yellow heat shrinks for column wires and blue heat shrinks for row wires. |
| **M2 hex brass standoffs** | 24 pcs | 4–6mm tall |
| **M2 screws** | 24 pcs | 6–8mm tall |
| **Rubber bumper feet** | 8–10 pcs | |
| **Tenting feet** | 1-2 pairs | Optional, generic adhesive laptop feet work fine. |

</details>

## Assembly guide (handwired)

Here’ a short TLDR clip **(1min 28sec)** of how the overall build process would look like and some test fitting:

  [<img width="300" alt="Screenshot 2026-12-04 211120" src="https://github.com/user-attachments/assets/e4fcc5a2-7ce1-4643-84d6-c6f66e1820bb" />
](https://www.youtube.com/shorts/ww9QH3xZyIE)

I went with a QMK VIAL-based wired rp2040 build. If you have your own preferred microcontroller and handwiring process, you can go straight to 3dprinting the needed parts and likely can skip a lot of the steps below. 

Prior experience with handwired keyboards is recommended. If it’s your first time, these are helpful sources I always come back to:

- [How to Build a Handwired Keyboard](https://www.youtube.com/watch?v=hjml-K-pV4E) by @joe_scotto 
- [Program & Wire: QMK on RP2040](https://ryanis.cool/cosmos/docs/qmk-rp2040/) by Cosmos Keyboards Docs
- Subreddit community [r/handwiredkeyboards](https://www.reddit.com/r/HandwiredKeyboards/) 

| 💡 **"Can I CNC machine the case?"** |
| :--- |
| I’ve only 3D-printed my keyboard builds, so this is uncharted territory for me. Seems technically possible, but you'll likely need to adjust the case model’s clearances and make sure the metal won’t short any of your wiring. I’d suggest doing CNC for the simpler parts first, like the accent strips or just the bottom plate + add insulation. |

#### 	Table of Contents:

	a. Parts selection and 3d-printing
	b. Sanding and painting (optional)
	c. Inserting the M2 standoff mounts
	d. Gluing the switches and how to replace them
	e. Soldering MCU and TRRS jack
	f. Wiring the columns and rows with a detachable matrix
	g. Mounting the OLEDs and encoders
	h. Mounting the palm rests
	i. Tenting (optional)

### a. Parts selection and 3d-printing

The 3D models are provided in STEP, STL, and some in DXF format. Note the STEP file shows only the left-side parts. You’ll just need to mirror all of them in your CAD software to generate the right-side parts.

#### Some part options:
- **Bottom Plate options:** 3D printed using the provided STL files, or have it laser-cut using the DXF files. Bottom plate has 3 variants:
	- bottom plate (left and right) w/ no palm rest
	- bottom plate (left and right) w/ 6.5cm depth palm rest
	- bottom plate (left and right) w/ 8.0cm depth palm rest 

	<img width="200" alt="a_parts_options_bottom_plate" src="doc%20images/a_parts_options_bottom_plate.jpg" />

	- My build used the bottom plate w/ the 6.5cm deep palm rest since i got small hands, but if you have longer hands go with the 8.0cm deep version, which seems to be the standard depth most pre-made keyboard palmrests use. I also went with a laser cut clear acrylic bottom plate that's 2mm thick. You could do 3mm thick if you want a heavier-feeling build. 

	<img width="200" alt="a_parts_options_rest_vs_norest" src="doc%20images/a_parts_options_rest_vs_norest.jpg"/>

> [!Note]
> If you choose the no-palmrest version, note the case's front lip might rub against your hand, especially when you reach for the toprow and you don't hover-type as much, or got small hands like me (see comparison pic above). 

- **Palm rest options**: 3D printed STL file included. Variants are:
	- Palm rest (left and right) at 6.5cm depth
	- Palm rest (left and right) at 8.0cm depth
	
	Alternatively you can use any 3rd-party split palmrests you prefer as long as it has similar dimensions as the stl file. I went with a standard 65% keyboard wood palm rest that I cut in half with a cheap mini handsaw. Takes about 3 minutes + some sanding to smooth out the cut sides. 

	<img width="200" alt="a_parts_options_woodsaw_sample" src="doc%20images/a_parts_options_woodsaw_sample.jpg" />

- **OLED cover:** DXF file provided to get this cut in clear acrylic at 1.5mm thickness. if you won’t be adding oled displays, you can cover up the switch plate using the OLED cover STL file.

	<img width="200" alt="a_parts_options_oledimage" src="doc%20images/a_parts_options_oledimage.jpg" />

- **Accent strips (optional):** These are purely cosmetic with no functionality, but they add some nice contrast to the case's look. These can either be:
	- 3D printed using the STL files (its at 1.5mm thickness).
	- Or use the DXF files to have this laser-cut at an even thinner material like brass/aluminum/styrene sheet.
	- even some colored sticker paper could work.

	<img width="200" alt="a_parts_options_strips" src="doc%20images/a_parts_options_strips.jpg" />

	My build used a 0.5mm thick styrene sheet i cut to shape.
The thinner the material, the more recessed the strips will look on
the case. Used thin double sided tape to slap them on the case. 

- **Switch plate Options:**
	- Switch plate (left and right) without encoder
	- Switch plate (left and right) with encoder

	<img width="200" alt="a_parts_options_switch_plate" src="doc%20images/a_parts_options_switch_plate.jpg" />

### b. Sanding and painting (optional)

The case and switch plate (left and right halves) were all printed on budget PLA filament, so layer lines are very visible. Here’s how i reduced the lines:

<img width="200" alt="b_sanding_a" src="doc%20images/b_sanding_a.jpg" />
<img width="200" alt="b_sanding_b" src="doc%20images/b_sanding_b.jpg" />

1. Sanded the case surfaces gradually with:
    - 200 → 600 → 1500 → 8000 grit.
3. Spraypainted the case with primer (matte black). 
4. Looked for surface imperfections. If so,
    - add epoxy/wood type filler as needed.
    - and repeat sanding until satisfied. 
6. Painted case body again with primer (gloss black). 
7. Painted over the primer with these chosen colors, applied with an airbrush:
    - matte dark green for switch plate.
    - satin chrome silver for case body.


### c. Inserting the m2 standoff mounts

Insert the M2 hex standoffs into all designated mounting points in the case body. On each case half, there are:
- **Top**: 4 mounting points for the switch plate.
- **Bottom**: 6 mounting points for bottom plate.
- **Inside**: 2 mounting points for the MCU tray.  

<img width="200" alt="c_standoffs" src="doc%20images/c_standoffs.jpg" />

If the m2 standoff doesn’t fit into the mounting holes easily, press it down very gently with a hot solder iron tip. It’ll heat up in a few seconds and will gradually slide in, melting the plastic around it, which conveniently acts as the "glue" too.


### d. Gluing the switches and how to replace them

Mounting your choice of choc v1 or choc v2 switches onto the switch plate without any glue is pretty snug, but if you have really tight-fit keycaps, the switches will come off easily along with the keycaps whenever you remove them. 
		
I suggest gluing all switches to the switch plate. For each switch I applied:
- a very small dab of superglue on just the **2** of the 4 sides of each switch.
- glue the two sides of the switch that are bare, not the sides with the top-housing's clips. 

<img width="200" alt="d_gluing_switches_superglue" src="doc%20images/d_gluing_switches_superglue.jpg" />

💡 **“How to replace a superglued switch?”**

If you need to replace an old superglued switch with a new switch, you can surprisingly pop it out from the switch plate with some ease using the tip of a screwdriver and a hammer.

1. Set the switch plate upside down.
2. Put the tip of the screwdriver on the butt of the switch.
3. Place one hand on screwdriver’s handle, and other hand on hammer.
4. Give the back handle of the screwdriver a quick thump with the hammer. 
	
The downward force should immediately pop the old switch's glued sides right off. It's a very janky way to "hotswap" just a single switch, but it works. So its also best to use a spare amount of superglue on the switches so its easier to pop it off in the future. See sample photo below from an old build of mine:  

<img width="200" alt="d_gluing_switches_screwdriver" src="doc%20images/d_gluing_switches_screwdriver.jpg" />

### e. Soldering MCU and TRRS jack

**For the MCU:**
1. Solder right angle male pin headers to each of the mcu's pads.
2. Hotglue onto the 3d-printed tray.
  
**For the Trrs jack:** 
1. Hotglue onto the 3d-printed tray.
3. Solder 3 short dupont wires (~2cm length) to connect the trrs jack to their corresponding mcu pads.
	- **one end of the wire:** female dupont connector (plugs into the power/data/grd pin of mcu)
	- **the other end of the wire:** bare stripped wire (solder this onto the trrs jack's legs)

*The right angle pin headers isn’t a required step since you can just directly solder your wires onto the mcu, but highly recommended as a nice QOL. Plug/unplug any of your wires from the mcu without needing to resolder again.

<img width="200" alt="e_mcu_tray_prep_1" src="doc%20images/e_mcu_tray_prep_1.jpg" />
<img width="200" alt="e_mcu_tray_prep_2" src="doc%20images/e_mcu_tray_prep_2.jpg" />
<img width="200" alt="e_mcu_tray_prep_3" src="doc%20images/e_mcu_tray_prep_3.jpg" />

| 💡 **Tip: Test fit the mcu tray in the case** |
| :--- |
| Mount the tray on the case with two M2 screws, and test plug some female dupont wires on the male headers. If the area especially near the case walls feels a little tight for your fingers to plug/unplug the wires, you can use a tweezer instead to gently insert the dupont wires. Or you can bend the headers from 90° to ~45° angle with a plier to get more headroom. Just make sure you don’t bend the right-angle headers aggressively as it might peel off the soldered mcu pads. | 

### f. Wiring the columns and rows with a detachable matrix

Usually handwired builds solder the copper wire & diodes directly to the switch's pin legs. For this build I mounted some regular Kailh choc hotswap sockets to all switches, and soldered the copper wire from there. 

It doesn’t make the switches traditionally "hotswappable" (since we glued them to the plate in the earlier step), but soldering onto the sockets will:
- make handwiring the matrix way easier since we have a larger surface area to solder onto.
- create a “detachable switch matrix” that will allow us to:
	- reuse the wiring in other builds with a similar layout. ✅
	- replace the switches and/or switch plate easily without having to resolder the wiring matrix again. ✅ 

<img width="200" alt="f_wiring1_detachedmatrixgif" src="doc%20images/f_wiring1_detachedmatrixgif.gif" />

#### 1. Kailh choc hotswap socket prepping:

- Mount the hotswap sockets onto the switches.
- Bend the socket's silver pads upward with a tweezer. 

<img width="200" alt="f_wiring2_socketprep" src="doc%20images/f_wiring2_socketprep.jpg" />

#### 2. Wiring the columns and rows:

- Insert the solid copper wire (for columns) and diode legs (for rows) into the open gap.
	- ℹ️ you could technically use stranded copper wire for the columns, but the wire matrix will feel more limpy/won't hold its shape as much compared to what you see in my sample gif image above.   
- Bend the silver pad back down to "clamp" the wires in place, then solder.
- The resulted wiring would look like this:

<img width="200" alt="f_wiring3_colrow" src="doc%20images/f_wiring3_colrow.jpg" />

> [!Note]
> When soldering onto the hotswap socket silver pads, just make sure not to add too much solder that it seeps into the hole where the switch legs lie in. There's enough space to not get close to the switch legs. 

#### 3. Wiring the connection between switch matrix and MCU:

- Prep multiple ~15-20cm length dupont stranded wires to connect to our columns and rows in the switch plate.
  - **one end of the wire** = female dupont connector.
  - **other end of the wire** = bare stripped wire.
- Solder the bare strip-end of the wires to all columns and rows in the switch plate.
	- In my case its total 11 wires = 6 columns (the yellow-colored wires) and 5 rows (the blue-colored wires):

<img width="200" alt="f_wiring4_colrowcont" src="doc%20images/f_wiring4_colrowcont.jpg" />

- Then on the other end of these wires are the female dupont connectors:
	- Remove them from their 1p dupont shell by gently bending the plastic clamp upward w/ a tweezer or x-acto knife.
	- This will let you pull out the bare silver connector easily.
- Then re-house all of these silver connectors to a 12p dupont housing shell.
	- I used the double-row shell version (2×6 shell). 
	- they plug in pretty easily, and if you make a mistake you can take the connector out again anytime by bending the plastic clamp.  
	- **Note**: 1 of the 12 holes in the shell will be empty since we have only 11 wires.

<img width="200" alt="f_wiring5_12pshell" src="doc%20images/f_wiring5_12pshell.jpg" />

> 💡Tip: i labeled the housing with a permanent marker to remind me which wire hole is column 0, row 0 and so on.  


As for the OLED / Encoders, I used smaller 4p dupont housing shells.

The endresult would look something like this, where we have just **three main "plugs"** between the switch plate and case body: 
- the switch plate's big 12p plug
- the OLED screen's plugs
- the encoder's plugs

<img width="200" alt="f_wiring6_3mainplugs" src="doc%20images/f_wiring6_3mainplugs.jpg" />

You can definitely experiment with the connectors and not follow what I did. Like say, combine everything instead into a single big 24p housing shell, or use alternative connectors like **JST PH/ZH** etc. I just had tons of spare dupont wires and heatshrinks lying around so i went with that.   

Finally, repeat the same 12p housing process but on the MCU-side this time:

<img width="200" alt="f_wiring7_mcuside" src="doc%20images/f_wiring7_mcuside.jpg" />
<img width="200" alt="f_wiring8_mcuside" src="doc%20images/f_wiring8_mcuside.jpg" />

I used ~15-20cm length dupont wires again, where:
- **one end** = male dupont connectors this time
	- this plugs into the switch plate's female dupont plug. Re-house all into a 12p housing shell.
- **other end** = female dupont connectors
	- plugs into the right-angle pin headers we soldered onto the mcu in the previous step.
	- No need to re-house into a 12p shell; keep it as individual connectors.  

> 💡Tip: use colored heatshrinks to color-code your wires.


#### 4. Test fit the wired-up switch plate on the case body. 

At this point its best to do a quick test if the switch plate fits into the case with a screwed-on bottom plate.

<img width="200" alt="f_wiring9_testfit" src="doc%20images/f_wiring9_testfit.jpg" />

Check that there's no out of place wires that could bulge out the bottom plate. You may need to experiment with some cable management and rearrange the wires around. These stranded wires are sturdier than they look; you can really bend them around until it holds the angle you need.   

> 💡Tip: use cable ties to cable manage all the combined wires.

### g. Mounting the OLEDs and encoders

**Encoder:**
EC11 or EC12 encoders work just fine, recommended 15-20mm in height so its not too short. 
1. Bend the encoder's leg pins into a hook shape. 
2. Solder the ends of your copper wire into said hooks.
3. Hotglue/superglue the encoder into the designated mounting area.   

<img width="200" alt="g_encoder_wip" src="doc%20images/g_encoder_wip.jpg" />
<img width="200" alt="g_encoder_gifsample" src="doc%20images/g_encoder_gifsample.gif" />

> ⚠️ if you won't use encoders, use the non-encoder version of the switchplate STL. 

**OLED display:**
1. Solder the same right-angle male pin headers used for the mcu for the displays (optional but again highly recommended).
2. Hotglue the oled displays into the designated mounting area.
3. Snap the acrylic clear cover onto the switch plate. No glue needed, its pretty snug. 

<img width="200" alt="g_oled_wip" src="doc%20images/g_oled_wip.jpg" />

The oled display doesn’t exactly sit flush against the surface of the switch plate, and looks more recessed. A dxf file for the clear acrylic oled cover is provided, use 1.5mm thick clear black acrylic. Alternatively you could just buy any generic 1.5mm thick clear acrylic sheet from your local hobby store and cut it to size since its a straightforward rectangle shape.

> ⚠️ If you won't use oleds, you can 3d print the "Oled cover" STL file so it acts as the cover; use the same color filament as the switch plate's color. 


### h. Mounting the palm rests

1. Use the provided STL file palm rests
	- (or your own 3rd party palm rests with equivalent dimensions)
2. Mount the palmrests onto the bottom plate with either:
	- regular ol' double sided or vhb tape
	- industrial wood glue or equivalent
	- screw mounts 

<img width="200" alt="h_palmrest" src="doc%20images/h_palmrest.jpg" />

I went with just drilling three holes under the wood palmrests and bottom plate to screw in some m2 screws. 

### i. Tenting (optional) 

I reckon most 3rd party tenting feet could work, as long as there's enough support to handle the full weight of **both** the keyboard and your hand resting against the palmrests.

<img width="200" alt="i_tenting_sample" src="doc%20images/i_tenting_sample.jpg" />
 
I went with 4 total pcs of generic laptop stand feet you can find in amazon/aliex. 2 on each side.

## Wireless build (ZMK)

> [!Warning]
> Nothing in this section has been printed or built yet. The parts were checked in OpenSCAD against the original STLs, with every bought part and wire modelled as a block at typical sizes ([fit check](#fit-check-both-halves-modelled)). The firmware builds in GitHub Actions but has not been flashed. Measure your parts first. [TODO.md](TODO.md) lists what is unverified.

Each half gets its own nRF52840 controller and battery. The **left half is the central**: it pairs with the computer, and the right half talks to it over Bluetooth. With the left half plugged in by USB, ZMK also types over USB.

### What to print

The **case, palm rests, accent strips and OLED cover are unchanged**: use the original files. Reprint these from `Tofu Dactyl v2 case model files/stl-models-wireless/`:

| Part | File (left and right) | What changed |
| :--- | :--- | :--- |
| MCU tray | `…_mcu and power switch holder.stl` | The TRRS cradle is replaced by a cradle for the slide switch. The controller pocket is unchanged (18.0 × 33.1 mm, open at the USB end). |
| Bottom plate | `…_Bottom plate, 2mm thick, with {no / 6.5cm / 8.0cm} palmrest, battery.stl` | 3 mm walls locate the battery behind the keywell, left of the back-centre standoff (right of it on the right half). There's a gap at one corner for the lead. |
| Switch plate | `…_Switch plate, {with / no} encoder, nice!view.stl` | Pocket under the display window for the 36 × 14 mm nice!view. A 1.2 mm ledge is kept under the cover, and the window itself is unchanged. Only needed with a nice!view. |

To change a size (battery, switch, clearances), edit the numbers at the top of `wireless/tofu_wireless.scad` and run `sh export.sh` in that folder. The `check_*` parts in the same file are the fit checks: each must render empty.

### Where things go

<img width="400" alt="wireless layout, left half" src="doc%20images/w_wireless_layout_left.png" />

Left half from above, switch plate removed: battery (blue) in its pocket, controller (purple) and switch (red) on the reprinted tray (orange). The USB-C and the switch knob face the back wall.

- **Controller:** goes in the same place as before. Glue it to the tray components up, with the USB-C at the back wall. The radio antenna is at the end away from the USB-C.
- **Power switch:** sits in the new cradle, body against the back wall, knob through the old TRRS hole. The wall is 1.75 mm thick there and the hole is 5.6 mm, so the 4 mm knob sticks out about 2 mm and slides inside the round hole. Hot-glue it like the TRRS jack.
- **nice!view:** power it up and hold it in the window before you glue it. The firmware draws a landscape screen, and only one way round is upright.
- **Battery:** goes in the pocket on the bottom plate, held with double-sided foam tape. It sits under the back rows. The nearest switch parts and wiring are only about 2.5 mm above a 6 mm thick battery (1.5 mm above a 7 mm one), so trim solder joints and diode leads there and cover the top of the battery with Kapton tape or thin plastic. Don't squeeze it: if the bottom plate doesn't close easily, move the wires.
  - To use the smaller 602040 (about 400 mAh) instead, set `bat` and `bat_c` in `wireless/tofu_wireless.scad` to the values in the comment there and run `sh export.sh`.
  - The key wires that leave the plate above the battery run over it and down in front of the pocket, not between the battery and its walls.
- **Antenna clearance:** keep metal away from the controller's far end.
  - Don't use brass or aluminium accent strips on the back edge of that half. Styrene or printed strips are fine.
  - Metallic paint (like the satin chrome on the original build) can shorten Bluetooth range. Test the range before painting, or leave the corner over the controller unpainted.
  - If range is poor, swap the brass M2 standoff at the tray's front screw for a nylon one.

### Wiring

The matrix wiring from [section f](#f-wiring-the-columns-and-rows-with-a-detachable-matrix) stays the same: 6 columns and 5 rows per half, diodes with the black band towards the row wire. Only the controller-side pins change. **Both halves use the same pins.**

| Signal | Pin (Pro Micro name) | nRF52840 / clone label |
| :--- | :--- | :--- |
| Row 0 (number row) … row 4 (thumb row) | D4, D5, D6, D7, D8 | 022, 024, 100, 011, 104 |
| Column 0 (outer, encoder side) … column 5 (inner) | D21, D20, D19, D18, D15, D14 | 031, 029, 002, 115, 113, 111 |
| Encoder A / B (C to GND) | D0 / D9 | 008 / 106 |
| nice!view CS / MOSI(DAT) / SCK(CLK) | D1 / D2 / D3 | 006 / 017 / 020 |
| nice!view VCC / GND | VCC / GND | VCC / GND |

D1 gets no header and no plug, on either half: see [fit check](#fit-check-both-halves-modelled).

Counting from the USB-C end, the **first** hole on each side is a battery pad (B− above D1, B+ above RAW). D1 and RAW are the second holes.

**Matrix positions.**
- Rows 0–3 take columns 0–5. Row 0 / column 0 is empty, because the encoder sits there.
- Row 4 is wired as in the photo in section f: each column wire runs on to the row 4 key **two places further in**.

  | Column wire | Row 4 key |
  | :--- | :--- |
  | 0 (outer) | the extra key under column 2 |
  | 1 | the extra key under column 3 |
  | 2 | thumb key T1 |
  | 3 | thumb key T2 |
  | 4 | the big innermost thumb key T3 |
  | 5 (inner) | none |
- The right half is wired the same way: its column 0 is its outer column.

> [!Caution]
> **Keep the insulation on the column wires between the keys** (the yellow sleeves in the photo). The row wires are the diodes' bare legs and cross every column. If the two touch, a whole row and column short together. Strip a column wire only at the solder pads.

**Power:** battery + → switch middle pin → one outer switch pin → **B+**. Battery − → **B−**. The nice!nano charges from USB-C (about 100 mA, so 12 hours or more for an empty 1200 mAh battery) only while the switch is ON.

> [!Caution]
> Never short the battery leads. Solder one wire at a time with the battery unplugged.
>
> Check the JST plug's polarity before connecting. B+ / B− are not reverse-protected.

### Fit check: both halves modelled

<img width="600" alt="left half, internals without the case" src="doc%20images/w_inside_iso.png" />

Left half, what sits on the floor:

<img width="600" alt="left half, what sits on the floor" src="doc%20images/w_floor_iso.png" />

Right half, what sits on the floor:

<img width="600" alt="right half, what sits on the floor" src="doc%20images/w_floor_right.png" />

<img width="600" alt="section through the third column" src="doc%20images/w_inside_section.png" />

`wireless/tofu_internals.scad` models what goes inside each half: 28 Choc switches with sockets, diodes and keycaps, the matrix wires, the EC11 encoder and knob, the nice!nano with its headers and Dupont housings, the 2 × 6 connector, battery, JST plug, slide switch, nice!view, and one route for every lead. Switch and encoder positions are read off the switch-plate STL by `wireless/tools/key_poses.py`.

The printed parts of the right half are mirror images, but **the bought parts are not**: on the left half the switch is next to B+, on the right half next to B−, so the right half's lead from the switch to B+ crosses over the board. Put the switch in the **+** lead on both. The model checks each half on its own (`half="left"` or `"right"`).

- `sh check_internals.sh` runs 60 intersection checks. Each comes out empty, or as faces touching (under 1 mm³ in all).
- `sh render_internals.sh` redraws the pictures.

What to know when building:
- **Pin headers:** solder them with the plastic strip lying **on top of the board** and the pins bent over it, as in the photos in section e. Leave D1 out: its plug would hit the back wall by 0.8 mm. Solder that wire straight into the board. Every other pin the wiring uses takes a plug, on both halves.
  - On the left half the D9 plug just touches the wiring of the key above it. Press it down a little.
  - With the other kind of header (strip **beside** the board, `headers="side"` in the model) the plugs sit about 2 mm lower and hit more: on the right half solder D0 straight in too, and bend the pins next to the two tray screws up by about 10°.
- **Tray screws:** use M2×6. An M2×8 goes through the 4 mm standoff and pushes on the bottom plate.
- **Standoffs and screws, both halves:** the pockets are hexagons 3.25 mm across flats.

  | Where | Pocket depth = standoff | Screw |
  | :--- | :--- | :--- |
  | Bottom plate | 12 × 6 mm | M2×6 |
  | Tray | 4 × 4 mm | M2×6 |
  | Switch plate | 8 × 4 mm | M2×8 (M2×6 gets only about 1.3 mm of thread at the back inner corner) |
- **Switches:** mount them with the pins and sockets towards the **front** (the user), as in the photo in section f. The other way round, the back row's sockets hit the plate's rim.
- **Choc v1 or v2:** both fit and use the same PG1350 sockets, wiring and firmware. Buy keycaps that match: v1 caps have two prongs, v2 caps have an MX-style cross and must be low-profile. The holes are about 13.85 mm, a little tighter than the 13.95 mm recommended for v2, so v2 switches go in snugly.
- **Big thumb key T3:** turn its switch a quarter turn, and test-fit it with its socket before gluing.
  - In the model, only the socket pointing at the **inner side wall** clears the sloping plate.
  - The author's photo has it pointing the other way, at T2. In the model that puts it into the plate, but the pose of this hole is the least certain one. Use whichever way sits flat.
- **Row wires:** run them behind the switches, as in the photo in section f. Closer than about 3.4 mm behind a switch's centre they hit its pegs. The row 4 diodes point to the front, so that wire runs along the front edge.
- **Right half, extra key under column 2:** lean its diode towards the middle of the key, away from the nice!view board.
- **Outer column:** a block on the side wall sits next to rows 1 and 2.
  - Left half: bend the column wire inwards there.
  - Right half: point row 2's diode to the front.
- **Keycaps:** Choc-size caps (about 17.5 × 16.5 mm) clear each other and the case, released and pressed. T3 is **1.25u**. MX-spaced 18 × 18 mm caps, drawn as plain boxes, hit each other at the top edges where the columns curve.
- **Room for wires:** under the deepest key there are only about 3.5 mm between the wiring and the bottom plate.
  - Lay the leads flat there, and don't stack the matrix connector or JST plug under it.
  - Cut the leads to about 10 cm. The 15–20 cm ones from the wired build leave loops that now have to share the space with the battery.
- **Putting the tray in:** from above, **before the switch plate goes in**. The case's screw bosses block it from below. Lower it about 20 mm in front of its spot, stop about 1.5 mm above its seat, slide it back so the switch knob goes into the round hole, then let it down.
- **Encoder:** the body sits about 0.2 mm below the plate, whose underside dips at the front of the hole. The nut takes this up.

**Limits:** bought parts are simple shapes at typical sizes, and wires have one route each. The matrix wires are checked against each other, the switch pegs and the plate; the leads to the controller aren't checked against each other.

### Firmware

The ZMK config is in `config/` (with `build.yaml` at the repo root). It holds the shield `tofu_dactyl_left` / `tofu_dactyl_right`, a QWERTY keymap like the Sofle's with LOWER / RAISE / ADJUST layers, and the encoders: volume on the left, page up/down on the right. It's pinned to ZMK v0.3, the last release that uses the `nice_nano_v2` board name.

**Build in GitHub Actions (no local toolchain):**
1. Push your fork. `.github/workflows/build.yml` builds on every push.
2. Download the `firmware` artifact from the run. It holds `tofu_dactyl_left nice_view_adapter nice_view-nice_nano_v2-zmk.uf2`, the right-half file and `settings_reset-nice_nano_v2-zmk.uf2`.

**Without a nice!view:** remove `nice_view_adapter nice_view` from the two shield lines in `build.yaml`. Also remove the four nice!view lines (`CONFIG_ZMK_DISPLAY…` and the two `…MONTSERRAT_26` ones) from `config/tofu_dactyl.conf`.

**Flash each half:**
1. Plug the half in by USB-C.
2. Double-tap RST to GND (tweezers on the RST and GND pins). A USB drive appears (`NICENANO` on a genuine board).
3. Copy that half's `.uf2` onto it.
4. Flash the left half first, then the right.
5. If the halves don't find each other, flash `settings_reset` to both, then the firmware again.

Once flashed, **ADJUST** (hold LOWER + RAISE) has:
- Bluetooth profiles 0–4 on the number row
- `BT_CLR`
- USB/BLE output toggle
- `&bootloader`
- `&sys_reset`

`&bootloader` and `&sys_reset` only act on the half whose key you press, so they are on both halves:

| | Left half | Right half |
| :--- | :--- | :--- |
| `&bootloader` | Q | Backspace |
| `&sys_reset` | A | ' |

With those on the keymap, the board needs no reset hole. The keys only work once that half has been flashed, so do the first flash of each half **before closing the case**.

## VIAL firmware (WIP)
I *might share my uf2 files and source code if i get the time to clean it up. But for context I pretty much based my handwiring matrix and rp2040 vial firmware on the [Sofle](https://github.com/josefadamcik/SofleKeyboard) keyboard’s firmware. 

The Sofle has a very similar 4x6 layout and thumb cluster + encoders and oleds, so I didn’t have to create firmware code from scratch. I think i mainly followed my wiring logic and pinout after Splitkb's version of the Sofle. They have great documentation of this here: https://docs.splitkb.com/doc/aurora_sofle_rev1.pdf 

## Future
12/2026: This is more of a personal project, so I have no plans to make other variants for now (like a switch plate with a trackball/pad, use of flexi-pcbs, a wireless version with battery, or other layouts besides 4x6 etc). 

But feel free to edit the models to your use case in the meantime. There’s some extra space inside the case even after completing the build. 

(Fork note: the wireless version with battery now exists as a remix, see [Wireless build (ZMK)](#wireless-build-zmk).)


## License
This open-source 3D model split keyboard case design is licensed under the **Creative Commons Attribution 4.0 International (CC BY 4.0)** license. 

You are free to share, print, and remix these files for any purpose (even commercially), as long as you give appropriate credit and link back to this repository. See the [LICENSE](./LICENSE) file for full details.

