# TODO: wireless version

Status (2026-12-28): designed and checked in OpenSCAD only, with every bought part and wire modelled in both halves (`wireless/tofu_internals.scad`, `sh check_internals.sh`: 58 checks clear). The firmware builds in GitHub Actions. Nothing has been printed, wired or flashed.

## Decisions

| Topic | Choice |
| :--- | :--- |
| Controller | nice!nano v2, or a compatible nRF52840 Pro Micro clone with a mid-mount USB-C (pins labelled 006, 008, 017 …). Both use the ZMK `nice_nano_v2` board. |
| Topology | Split, left half central, no dongle. A dongle can be added later in firmware only. |
| Battery | 603450 LiPo (about 1200 mAh) per half, in a pocket on the bottom plate, joined by a JST-PH 2.0 plug. |
| Display | nice!view instead of the 0.91″ OLED. |
| Encoders | Kept (EC11). |
| Power switch | SS12D00G4 slide switch in the old TRRS hole. The case is unchanged. |
| Wired option | None: no TRRS. USB-C is kept for charging, flashing and typing over USB. |
| Reset | No hole. `&bootloader` and `&sys_reset` are on the ADJUST layer of both halves (each only acts on its own half). |
| Firmware | ZMK v0.3, built by GitHub Actions. |
| Design files | OpenSCAD remix of the published STLs. The STEP and DXF files stay wired v2. |

## Unverified: check before or while building

- [ ] **Controller fit:** the tray pocket is 18.03 × 33.07 mm, open at the USB end, and was made for the RP2040 board. A 33.3 mm nice!nano overhangs the open end by about 0.2 mm, and the wall is 0.67 mm further back, so it should fit. Check that the USB-C plug seats fully in the case hole. The clone's outline is from the listing photo only.
- [ ] **Switch:** the dimensions are typical for SS12D00G4: body 8.6 × 4 mm, knob 4 mm. Measure yours. If the knob doesn't stick out, or the body doesn't fit the cradle, change `sw_len`, `sw_thick` and `sw_clear` in `wireless/tofu_wireless.scad`. A switch with a longer knob (6 mm) also works.
- [ ] **nice!view:** the glass outline is about 31.8 × 13.4 mm and the active area about 25.3 × 10.7 mm, which fits in the unchanged 29.6 × 12.6 mm window. One published footprint puts the active area 0.75 mm off the PCB's centre, towards the pins; with that it shows fully in the window either way round, by 0.4 mm at the tightest. The pocket is shifted 1 mm toward the inner side to clear a case boss. Check that the whole active area shows through the window; if not, change `nv_dx`.
- [ ] **Battery size:** the pocket takes 35 × 53 mm, 7 mm thick (the datasheet maximum of a protected 603450). Measure the battery with its protection board before printing the bottom plates.
- [ ] **Battery and wiring room:** a 6 mm thick battery has about 2.5 mm to the nearest switch parts above it, a 7 mm one 1.5 mm; insulate its top. Everything fits in the model on one route per wire, but under the deepest key only about 3.5 mm are left between the wiring and the bottom plate. Check with your real connector and wires before screwing the bottom plate on.
- [ ] **Header pins:** D1 takes no plug on either half; solder that wire straight in. This assumes headers with the plastic strip on top of the board, as in the author's photos. Check which kind you received.
- [ ] **T3 socket:** test-fit it before gluing the switch. The model clears only with the switch a quarter turn round and the socket towards the inner side wall; the author's photo has the socket towards T2.
- [ ] **Row 4 columns:** the firmware follows the author's photo (column 0 goes to the extra key under column 2, and so on; table in the README). Test the five row 4 keys of each half with a key tester before closing the case.
- [ ] **Shorts:** before plugging in the controller, check with a meter that no row wire is connected to a column wire.
- [ ] **nice!view orientation:** the firmware now uses ZMK's built-in landscape screen, because the nice!view shield's own screen is vertical. Check which way round is upright before gluing.
- [ ] **Keycaps:** Choc-size caps (17.5 × 16.5 mm) clear in the model. MX-spaced 18 × 18 mm caps touch at their top edges where the columns curve. T3 takes a 1.25u cap.
- [x] **Firmware build:** green in GitHub Actions on the fork (ZMK v0.3; the warnings left are harmless).
- [ ] **Firmware on the board:** never flashed. Check that every key reports the right code, using a key tester.
- [ ] **Matrix and diode direction:** the firmware assumes col2row (diode band towards the row). If you wire it the other way, change `diode-direction`.
- [ ] **Encoder steps:** the firmware assumes 20 clicks and 80 steps a turn. If one click gives half or two steps, change `steps` in `tofu_dactyl.dtsi`.
- [ ] **Encoder direction:** if a knob turns the wrong way, swap the A and B pins in `tofu_dactyl.dtsi`, or swap the keys in `sensor-bindings`.
- [ ] **Bluetooth range and battery life:** test before painting the case, because metallic paint can shorten range. If range is poor, swap the brass standoff near the antenna end for a nylon one.
- [ ] **Clone boards:** confirm the board shows a UF2 drive after a double-tap on RST. A board without a bootloader needs an SWD flash first.

## Open

- [ ] Print the reprinted parts in PETG and test the fit. Print the tray first, since it's the smallest.
- [ ] Optional: a rectangular slot in the case for the switch knob instead of the round hole (needs a case reprint).
- [ ] Optional: a dongle build (a third nRF52840) for longer battery life on both halves.
- [ ] Optional: update the STEP file. This needs the Fusion 360 source or a mesh-to-STEP conversion.
