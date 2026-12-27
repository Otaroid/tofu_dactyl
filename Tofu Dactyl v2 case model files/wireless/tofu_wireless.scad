// Tofu Dactyl v2 - wireless remix (ZMK, nice!nano v2 or nRF52840 Pro Micro clone).
//
// The original design lives in Fusion 360 and only its exports are published, so this file
// edits the published STLs with booleans. Only three parts change; the case is reused as is:
//   holder  - TRRS cradle replaced by a cradle for an SS12D00G4 slide switch (power switch).
//             The switch knob comes out through the old TRRS hole (5.6 mm, wall 1.75 mm).
//   bottom  - low walls added on top of the bottom plate to locate a 603450 LiPo.
//   plate   - pocket cut under the display window so a nice!view (36 x 14 x 2.9 mm) fits.
//
// Every edit is drawn once, in the LEFT half's assembly frame (the frame Left_Case.stl uses).
// Right parts are the left results mirrored in X and moved to where the original right STLs sit.
//
// Export one part:  openscad -o out.stl -D 'part="holder"' -D 'side="left"' tofu_wireless.scad
// Export all:       sh export.sh
// Fit checks:       part="check_*" (see bottom); each must come out EMPTY (exit 1, "top level object is empty").

part = "holder";     // holder | bottom | plate | assembly | check_*
side = "left";       // left | right
palmrest = "6.5";    // bottom plate variant: none | 6.5 | 8.0
encoder = true;      // switch plate variant

STL = "../stl-models/";

// ---------- bought parts (measure yours; these are datasheet / listing values) ----------
// SS12D00G4 slide switch, mounted on its back: slide along X, knob pointing out the back (+Y).
sw_len   = 8.6;   // body along the slide
sw_thick = 4.0;   // body across the slide (Z here)
sw_clear = 0.2;   // per side, PETG
// 603450 LiPo pouch: 6 x 34 x 50 mm (52 from some sellers); 53 long leaves a little for the protection board
// 602040 instead: bat = [43, 20, 6]; bat_c = [265, -49.5];
bat = [53, 34, 6];
bat_clear = 0.5;  // per side
// nice!view: PCB 36 x 14, 2.9 mm thick with the display (nicekeyboards.com/docs/nice-view)
nv = [36, 14, 2.9];
nv_clear = 0.35;  // per side

// ---------- measured from the original STLs (left assembly frame) ----------
trrs_hole = [353.9, 9.6];          // x, z of the 5.6 mm hole in the back wall
wall_in_y = -33.75;                // inner face of the back wall at port height
holder_floor = 7.13;               // top of the holder base around the old TRRS cradle
// Battery spot: left of the back-centre boss (x 290-297), behind the deepest keywell.
bat_c = [252, -56];   // further right the deepest keywell comes down to 1.6 mm above the battery; here it is 2.8
bat_wall = 1.2; bat_wall_h = 3;
// Display: the cover sits in a recess on a plane tilted 7.57 deg; window below it 228.5..258.15 x 12.6 deep.
module to_oled_frame()   rotate([-7.57,0,0]) translate([0,150.04,-19.17]) children();  // model -> cover-bottom frame
module from_oled_frame() translate([0,-150.04,19.17]) rotate([7.57,0,0]) children();   // inverse
oled_win_c = [243.33, 6.1];        // window centre in the cover frame (x, y)
nv_dx = 1.0;                       // nice!view moved +X off the window centre: clears the case boss at the front-left corner
oled_ledge = 1.2;                  // plate material kept between the cover recess and the nice!view

// Where the original right-hand STLs sit: x_right = a - x_left, y_right = y_left + dy.
module to_right(a, dy=0) translate([a, dy, 0]) mirror([1,0,0]) children();

// Bottom plates are exported at different spots; shift into the assembly frame and back.
bottom_file = palmrest=="none" ? "Bottom plate, 2mm thick, with no palmrest"
            : palmrest=="8.0"  ? "Bottom plate, 2mm thick, with 8.0cm palmrest"
            :                    "Bottom plate, 2mm thick, with 6.5cm palmrest";
bottom_dx = palmrest=="none" ? 223.0 : palmrest=="8.0" ? -233.0 : 0;     // file -> assembly
bottom_a  = palmrest=="none" ? 1364.92 : palmrest=="8.0" ? 1629.42 : 1189.12;

plate_file = encoder ? "Switch plate, with encoder" : "Switch plate, no encoder";
plate_dy   = encoder ? 0 : -359.0;   // file -> assembly (the no-encoder file sits 359 mm away in Y)
plate_rdy  = encoder ? 220.5 : 0;    // left file -> right file, after mirroring

// ======================= edited left parts (assembly frame) =======================

module holder_left() {
    sw_w = sw_len + 2*sw_clear;
    difference() {
        import(str(STL, "Left_mcu and trrs holder.stl"));
        // old TRRS U-cradle: everything above the base in its footprint
        translate([349.3, -48.5, holder_floor - 0.01]) cube([9.3, 14.2, 10]);
    }
    // switch cradle: floor shim + two side walls; knob centred on the old TRRS hole.
    // Body sits against the wall's inner face, pins point into the case, glued like the jack was.
    floor_z = trrs_hole[1] - sw_thick/2 - sw_clear;
    x0 = trrs_hole[0] - sw_w/2;
    translate([x0, -38.6, holder_floor]) cube([sw_w, 38.6 - 34.42, floor_z - holder_floor]);
    for (x = [x0 - 1.0, x0 + sw_w])
        translate([x, -38.6, holder_floor]) cube([1.0, 38.6 - 34.42, trrs_hole[1] + 1.8 - holder_floor]);
}

module battery_walls() {   // ring on top of the bottom plate (z 2..), assembly frame
    in = [bat[0] + 2*bat_clear, bat[1] + 2*bat_clear];
    translate([bat_c[0], bat_c[1], 2]) difference() {
        translate([-in[0]/2 - bat_wall, -in[1]/2 - bat_wall, 0]) cube([in[0] + 2*bat_wall, in[1] + 2*bat_wall, bat_wall_h]);
        translate([-in[0]/2, -in[1]/2, -1]) cube([in[0], in[1], bat_wall_h + 2]);
        // gap at the back-right corner for the lead to the switch / controller
        translate([in[0]/2 - 8, in[1]/2 - 1, -1]) cube([8 + bat_wall + 1, bat_wall + 2, bat_wall_h + 2]);
    }
}

module bottom_left() {   // in the bottom-plate file's own frame
    import(str(STL, "Left_", bottom_file, ".stl"));
    translate([-bottom_dx, 0, 0]) battery_walls();
}

module nice_view_pocket() {   // assembly frame
    p = [nv[0] + 2*nv_clear, nv[1] + 2*nv_clear];
    from_oled_frame()
        translate([oled_win_c[0] + nv_dx - p[0]/2, oled_win_c[1] - p[1]/2, -oled_ledge - 8]) cube([p[0], p[1], 8]);
}

module plate_left() {   // in the plate file's own frame
    difference() {
        import(str(STL, "Left_", plate_file, ".stl"));
        translate([0, -plate_dy, 0]) nice_view_pocket();
    }
}

// ======================= output =======================

if (part == "holder")
    if (side == "left") holder_left(); else to_right(1189.12) holder_left();
if (part == "bottom")
    if (side == "left") bottom_left(); else to_right(bottom_a) bottom_left();
if (part == "plate")
    if (side == "left") plate_left(); else to_right(1205.12, plate_rdy) plate_left();

// Left half put together (bottom plate 6.5, plate with encoder) plus dummy bought parts.
if (part == "assembly") {
    color("silver", 0.35) import(str(STL, "Left_Case.stl"));
    color("orange") holder_left();
    color("darkgreen", 0.5) translate([0, 0, 0]) plate_left();
    color("gray") import(str(STL, "Left_Bottom plate, 2mm thick, with 6.5cm palmrest.stl"));
    color("orange") battery_walls();
    color("blue") battery();
    color("purple") controller();
    color("red") switch_body();
    color("cyan") nice_view();
}

// ---------- dummies for the fit checks (assembly frame) ----------
module battery() translate([bat_c[0] - bat[0]/2, bat_c[1] - bat[1]/2, 2]) cube(bat);
// nice!nano v2 / clone: 33.3 x 18 PCB on the holder floor, USB end at the back; mid-mount USB-C 3.2 tall.
module controller() {
    translate([339.45 - 8.9, -34.42 - 33.3 + 0.25, holder_floor]) cube([17.8, 33.3, 1.2]);   // 0.7 in wide
    translate([339.45 - 4.5, -34.42 + 0.25 - 7.5, holder_floor]) cube([9, 7.5, 3.2]);
}
module switch_body() translate([trrs_hole[0] - sw_len/2, wall_in_y - 3.6, trrs_hole[1] - sw_thick/2]) cube([sw_len, 3.6, sw_thick]);
module switch_knob() translate([trrs_hole[0] - 1, wall_in_y, trrs_hole[1] - 0.75]) cube([2, 4, 1.5]);
module nice_view() {
    from_oled_frame() translate([oled_win_c[0] + nv_dx - nv[0]/2, oled_win_c[1] - nv[1]/2, -oled_ledge - nv[2]]) cube(nv);
}
// Room the switches, hot-swap sockets and wiring need under the plate: plate shifted down 5 mm.
module plate_keepout() translate([0, 0, -5]) import(str(STL, "Left_Switch plate, with encoder.stl"));

// Each check is an intersection that must be empty.
if (part == "check_switch_case")   intersection() { import(str(STL, "Left_Case.stl")); switch_body(); }
if (part == "check_switch_holder") intersection() { holder_left(); switch_body(); }
if (part == "check_holder_case")   intersection() { import(str(STL, "Left_Case.stl")); holder_left(); }
if (part == "check_knob_through")  intersection() { import(str(STL, "Left_Case.stl")); switch_knob(); }  // knob slides in the old hole
if (part == "check_ctrl_holder")   intersection() { holder_left(); controller(); }
if (part == "check_ctrl_case")     intersection() { import(str(STL, "Left_Case.stl")); controller(); }
if (part == "check_bat_case")      intersection() { import(str(STL, "Left_Case.stl")); union() { battery(); battery_walls(); } }
if (part == "check_bat_plate")     intersection() { plate_keepout(); union() { battery(); battery_walls(); } }
if (part == "check_bat_holder")    intersection() { holder_left(); union() { battery(); battery_walls(); } }
if (part == "check_nv_plate")      intersection() { plate_left(); nice_view(); }
if (part == "check_nv_case")       intersection() { import(str(STL, "Left_Case.stl")); nice_view(); }
