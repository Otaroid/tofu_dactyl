// Tofu Dactyl wireless - one half with every bought part and wire modelled, for fit checks.
//
// half="left" | "right". Everything is drawn in the LEFT half's frame. The right half's printed parts
// are mirror images, but the bought parts are not: seen in this frame, the right half's switches,
// sockets and nice!nano come out mirrored, so its D1/D0 header row lands on the power-switch side.
//
// Bought parts are simple blocks at datasheet / typical sizes (numbers below). Wires follow one
// sensible route each; your own routing will differ, so wire checks say "this route works", not
// "every route works".
//
// Render:  openscad -o half.png -D 'part="all"' tofu_internals.scad          (see render.sh)
// Checks:  sh check_internals.sh   - every check_* part must come out EMPTY.
//
// Key poses come from key_poses.scad (tools/key_poses.py reads them off the switch-plate STL).

include <tofu_wireless.scad>   // printed parts, dummies, dimensions
include <key_poses.scad>

part = "all";
half = "left";                 // left | right (see above)
mx = half == "right" ? -1 : 1;
module chir() scale([mx, 1, 1]) children();   // chirality of the bought parts in this frame
caps = "released";             // released | pressed  (all caps at bottom-out)
headers = "top";               // right-angle headers + 1-pin Dupont housings, or none:
                               //   top:   plastic strip lying on the board, pins bent over it (the author's photos e_mcu_tray_prep_*)
                               //   side:  bent tail in the board, plastic strip beside it (KiCad PinHeader_1xNN_P2.54mm_Horizontal)
                               //   wires: soldered direct

// ---------------- Kailh Choc v1 (PG1350; pegs() adds v2's) + hot-swap socket + 1N4148 ----------------
// Local frame: origin = hole centre on the plate's top face, Z = plate normal, Y = towards the back row.
choc_below = 2.2;      // bottom housing below the plate top face
choc_post = [3.4, 2.65];          // centre post d, length below the housing
// Hot-swap socket outline (KiCad kiswitch footprint for the Kailh Choc V1 socket), under the housing.
// The switches sit with their pins and sockets towards the FRONT (the user), as in the author's photo
// doc images/f_wiring4_colrowcont.jpg. The other way round, the back row's sockets hit the plate's rim.
sock_t = 1.8;
sock = [[-2.275, 4.45], [-1.45, 3.625], [1.175, 3.625], [2.26, 3.2], [2.77, 2.16], [3.57, 1.425], [7.575, 1.425], [7.575, 2.225],
        [7.275, 2.225], [7.275, 5.275], [6.475, 6.075], [3.675, 6.075], [2.475, 7.275], [1.45, 8.275], [-1.45, 8.275], [-2.275, 7.45]];
sock_pads = [[-4.4, 4.9], [7.3, 2.7]];    // 2.2 x 2 solder pads, one each side
cap = [17.5, 16.5, 2.4];               // choc low-profile cap (MBK / CFX size); MX-spaced 18 x 18 caps: see README
cap_u = 1.25;                          // big thumb key T3: its hole is 21.7 from T2 = 1.25u spacing
cap_up = 5.8;                          // cap underside = choc stem top: 5.8 above the plate top released, 2.8 bottomed out
travel = 3.0;

// key order in key_poses: [row, column] as wired (firmware: tofu_dactyl.dtsi)
// row 4 as in the author's photos: each column runs on to the row-4 key two places further in
rc = [[1,0],[2,0],[3,0], [0,1],[1,1],[2,1],[3,1], [0,2],[1,2],[2,2],[3,2],[4,0],
      [0,3],[1,3],[2,3],[3,3],[4,1], [0,4],[1,4],[2,4],[3,4],[4,2], [0,5],[1,5],[2,5],[3,5],[4,3], [4,4]];
NK = len(key_poses);
// T3 (last pose) sits a quarter turn round, socket towards the inner side wall; any other way its socket hits the plate
turn = [for (i = [0 : NK - 1]) i == NK - 1 ? 90 : 0];

function unit(v) = v / norm(v);
function kframe(p) = let(n = unit(p[1]), x = unit(p[2] - (p[2] * n) * n), y = cross(n, x))
    [[x[0], y[0], n[0], p[0][0]], [x[1], y[1], n[1], p[0][1]], [x[2], y[2], n[2], p[0][2]], [0, 0, 0, 1]];
function at(i, v) = let(c = cos(turn[i]), s = sin(turn[i]), m = kframe(key_poses[i]), r = m * [c * v[0] - s * v[1], s * v[0] + c * v[1], v[2], 1]) [r[0], r[1], r[2]];
module at_key(i) multmatrix(kframe(key_poses[i])) rotate([0, 0, turn[i]]) children();

module choc() {
    translate([-7.5, -7.5, 0]) cube([15, 15, 0.8]);
    translate([-6.9, -6.9, 0.8]) cube([13.8, 13.8, 2.0]);
    translate([-2.5, -1.5, 2.8]) cube([5, 3, 3.0]);                         // stem
    translate([-6.9, -6.9, -choc_below]) cube([13.8, 13.8, choc_below]);
    translate([0, 0, -choc_below - choc_post[1]]) cylinder(d = choc_post[0], h = choc_post[1], $fn = 16);
    for (x = [-5.5, 5.5]) translate([x, 0, -choc_below - choc_post[1]]) cylinder(d = 1.9, h = choc_post[1], $fn = 12);   // side pegs
}
module socket() {
    rotate([0, 0, 180]) {
        translate([0, 0, -choc_below - sock_t]) linear_extrude(sock_t) polygon(sock);
        for (p = sock_pads) translate([p[0], p[1], -choc_below - sock_t]) cube([2.2, 2, 0.4]);
    }
}
pad_c = [-8.6 * mx, -3.7, -choc_below - sock_t - 0.55];   // column wire, on the outer pad
pad_d = [3.6 * mx, -5.9, -choc_below - sock_t - 0.3];     // diode anode, on the inner pad
// Diode: beside the switch's side peg, cathode towards the back, as in the photos; row 4's point to the front. On the
// right half column 0 / row 2's would hit a block on the side wall there, so that one points to the front too.
// T3, turned, keeps its diode beside the switch.
function dio_front(i) = i != NK - 1 && (rc[i][0] == 4 || half == "right" && i == 1);
function dio_y(i) = dio_front(i) ? [-6.5, -10.4] : [-3.4, 0.5];
// (right half: the diode of the extra key under column 2 leans in, away from the display board)
function dio_x(i) = half == "right" && i == 11 ? -5.8 : 7.5 * mx;
function dio_z(i) = -choc_below - sock_t - (rc[i][0] == 4 && dio_front(i) ? 2 : 0.6);     // under the plate's front edge, which is up to 5 deep there
// Row wires run behind the switches, as in the photos; the number row's stays close to the pegs, off the case's back lip.
function row_y(i) = rc[i][0] == 0 ? 3.4 : 8.5;
function dio_k(i) = dio_front(i) ? [dio_x(i), -11.9, dio_z(i) - (rc[i][0] == 4 ? 0.8 : 0)] : i == NK - 1 ? [dio_x(i), 3.4, row_over] : [dio_x(i), row_y(i), row_over];    // where the cathode's leg joins the row
module diode(i) {
    hull() { translate(pad_d) sphere(d = 0.5, $fn = 6); translate([dio_x(i), dio_y(i)[0], dio_z(i)]) sphere(d = 0.5, $fn = 6); }
    translate([dio_x(i), max(dio_y(i)), dio_z(i)]) rotate([90, 0, 0]) cylinder(d = 1.9, h = 3.9, $fn = 12);           // glass body
}
module keycap(pressed = false, i = 0) {
    w = i == NK - 1 ? cap[0] + (cap_u - 1) * 19.05 : cap[0];   // T3 is the last pose
    translate([-w / 2, -cap[1] / 2, cap_up - (pressed ? travel : 0)]) cube([w, cap[1], cap[2]]);
}

// ---------------- matrix wiring ----------------
wire_d = 1.0;          // 22-24 AWG solid, bare + some solder
lead_d = 1.6;          // Dupont lead (stranded, insulated)
module wire(pts, d = wire_d) for (k = [0 : len(pts) - 2]) hull() { translate(pts[k]) sphere(d = d, $fn = 8); translate(pts[k + 1]) sphere(d = d, $fn = 8); }
function keys_in_col(c) = [for (i = [0 : NK - 1]) if (rc[i][1] == c) i];
function keys_in_row(r) = [for (i = [0 : NK - 1]) if (rc[i][0] == r) i];
function nearest(l, axis, v) = [for (i = l) if (abs(key_poses[i][0][axis] - v) == min([for (j = l) abs(key_poses[j][0][axis] - v)])) i][0];
function by_y(l) = len(l) <= 1 ? l : let(p = l[0], rest = [for (k = [1 : len(l) - 1]) l[k]])
    concat(by_y([for (k = rest) if (key_poses[k][0][1] > key_poses[p][0][1]) k]), [p], by_y([for (k = rest) if (key_poses[k][0][1] <= key_poses[p][0][1]) k]));
function by_x(l) = len(l) <= 1 ? l : let(p = l[0], rest = [for (k = [1 : len(l) - 1]) l[k]])
    concat(by_x([for (k = rest) if (key_poses[k][0][0] < key_poses[p][0][0]) k]), [p], by_x([for (k = rest) if (key_poses[k][0][0] >= key_poses[p][0][0]) k]));
// Column wires are sleeved between the keys (sleeve_d), because the bare row wires cross them.
// Left half: column 0's wire bends inwards between rows 1 and 2, round a block on the side wall.
sleeve_d = 1.6;
module column_wires() for (c = [0 : 5]) column_wire(c);
module column_wire(c) {
    l = by_y([for (i = keys_in_col(c)) if (rc[i][0] < 4) i]);
    for (k = [0 : len(l) - 2]) sleeved(mx > 0 && l[k] == 0 && l[k + 1] == 1 ? [at(0, pad_c), at(0, [-4, -8, pad_c[2]]), at(1, [-4, 8, pad_c[2]]), at(1, pad_c)] : [at(l[k], pad_c), at(l[k + 1], pad_c)]);
    t = [for (i = keys_in_col(c)) if (rc[i][0] == 4) i];
    if (len(t) > 0) sleeved([at(l[len(l) - 1], pad_c), each thumb_run[c], at(t[0], pad_c)]);
}
// a wire between two pads: bare for the first and last 2 mm, sleeved between
module sleeved(p) {
    n = len(p) - 1; a = p[0] + 2 * unit(p[1] - p[0]); b = p[n] + 2 * unit(p[n - 1] - p[n]);
    wire([p[0], a]); wire([b, p[n]]); wire([a, each [for (k = [1 : 1 : n - 1]) p[k]], b], sleeve_d);
}
// From each column's bottom key to its row-4 key, past the keys in between, as in the photos. The right half's
// column pads are on the other side of the keys, so there the wire also passes behind its row-4 key.
// Two wires share the space behind some keys: the one ending there takes the lane next to the switch.
function behind(i, near = 0) = let(z = i == 21 ? -7.8 : -6.4) [at(i, [-9, 9.5 - 1.8 * near, z]), at(i, [9, 9.5 - 1.8 * near, z])];     // T1 (21): under the socket of the key behind it
thumb_mid = [[at(2, [-9, -8, -8.2]), at(2, [-6, -11, -8.6]), at(2, [8, -11, -7.8]), at(6, [-9, -11, -7.8]), at(6, [9, -11, -5.5])],
             [at(6, [-8.8, -9.8, -6]), at(6, [9.5, -9, -6]), each behind(11)], [at(10, [-8.8, -8.6, -4.3]), each behind(16)],
             [at(15, [-8.8, -8.6, -4.3]), each behind(21, 1)], [at(20, [-8.8, -9.2, -3.7]), at(20, [8, -9.6, -3.5]), each behind(26)]];
thumb_right = [[at(2, [9, -9.3, -7.6]), at(6, [-9, -11, -7.6]), at(6, [10.8, -11.3, -7.8]), at(11, [-7.2, 7.7, -7.8]), at(11, [9, 7.7, -6.4])],
               [at(6, [9, -9, -5]), each behind(11), each behind(16, 1)], [at(10, [9, -8.3, -4.1]), each behind(16), each behind(21, 1)],
               [at(15, [9, -8.6, -4.3]), each behind(21), each behind(26, 1)], [at(20, [9, -8.4, -4.2]), each behind(26), at(27, [9.5, 9.5, -6])]];
thumb_run = [for (c = [0 : 4]) mx < 0 ? thumb_right[c] : [each thumb_mid[c], each c == 4 ? [at(27, [9, 9.5, -6]), at(27, [-9, 9.5, -6])] : []]];
// Row wires: the diodes' own legs, bare, over the sleeved columns.
row_d = 0.6; row_over = -5.8;
module row_wires() {
    for (r = [0 : 4]) let(l = by_x(keys_in_row(r))) wire([for (k = [0 : len(l) - 1]) each
        l[k] == NK - 1 ? (mx > 0 ? [at(27, [-9, 11.5, -7.5]), at(27, [4, 11.5, -7.5]), at(27, [6, 7.5, -7.5]), at(27, dio_k(27))] : [at(27, [-7.5, 9, -7.5]), at(27, dio_k(27))])
        : dio_front(l[k]) ? [at(l[k], dio_k(l[k]))] : [for (x = [k == 0 ? dio_x(l[k]) : -9.5, k == len(l) - 1 ? dio_x(l[k]) : 9.5]) at(l[k], [x, row_y(l[k]), row_over])]], row_d);
    for (i = [0 : NK - 1]) wire([at(i, [dio_x(i), dio_y(i)[1], dio_z(i)]), at(i, dio_k(i))], row_d);     // each diode's leg to the row
}
// the pegs under the switches, Choc v1 and v2 together
module pegs() for (i = [0 : NK - 1]) at_key(i) chir() translate([0, 0, -choc_below - choc_post[1]]) {
    cylinder(d = 4.9, h = choc_post[1], $fn = 24); translate([5, 5.15, 0]) cylinder(d = 1.5, h = choc_post[1], $fn = 12);
    for (x = [-5.5, 5.5]) translate([x, 0, 0]) cylinder(d = 1.9, h = choc_post[1], $fn = 12);
}

// ---------------- controller: nice!nano v2 / clone ----------------
// Mid-mount USB-C: the receptacle rests on the tray floor and the 1.0 mm PCB sits across its middle
// (3.2 mm total), so the USB centre lands at 8.73 = the case slot centre (7.12..11.03).
nn_x = [330.55, 348.35]; nn_y = [-67.47, -34.17];   // 17.8 x 33.3 (0.7 x 1.3 in)
nn_pcb_z = holder_floor + 1.1;     // PCB underside
pin_x = [331.98, 346.91];          // pin rows (tray slots)
// 13 holes a side, centred on the board's length. The first one at the USB end is B- (D1 row) or B+ (RAW row);
// D1 and RAW are the second, 3.95 from the USB edge (published nice!nano / SuperMini footprints: 3.8 to 4.1).
function pin_y(k) = nn_y[1] - 1.41 - 2.54 * (k + 1);   // k = 0: D1 / RAW; k = -1: battery pads
// Pins used (wiring table). "D1 row": D1 D0 GND GND D2 D3 D4 D5 D6 D7 D8 D9; "RAW row": RAW GND RST VCC D21 D20 D19 D18 D15 D14.
// Side 0 is the low-x side here: the D1 row on the left half, the RAW row on the right half.
d1_side = half == "right" ? 1 : 0;
pins_d1  = [0, 1, 2, 4, 5, 6, 7, 8, 9, 10, 11];
pins_raw = [3, 4, 5, 6, 7, 8, 9];
function pins(side) = side == d1_side ? pins_d1 : pins_raw;
// No header or Dupont housing on these: the wire is soldered straight into the board.
//   both halves: D1 - a housing hits the back wall by 0.8
//   headers = "side", right half: D0 too - it sits low enough there to hit the power switch's pins
direct_d1 = headers == "side" && half == "right" ? [0, 1] : [0];
function direct(side, k) = side == d1_side && len(search(k, direct_d1)) > 0;
module controller_full() {
    translate([nn_x[0], nn_y[0], nn_pcb_z]) cube([nn_x[1] - nn_x[0], 33.3, 1.0]);
    translate([339.45 - 4.47, nn_y[1] - 7.35, holder_floor]) cube([8.94, 7.35, 3.2]);              // USB-C
    translate([333.5, -60, nn_pcb_z + 1.0]) cube([11, 13, 1.0]);                                    // nRF52840 + parts
}
// Right-angle header + 1-pin Dupont housing per used pin, pointing out sideways.
dupont_len = 14.5;
strip_x = headers == "side" ? 1.5 : -1.27;     // plastic strip, outwards from the hole
plug_x  = headers == "side" ? 4.04 : 1.27;     // where the housing starts
plug_z  = headers == "side" ? 1.27 : 3.6;      // pin axis above the board
function hbase(side, k) = [pin_x[side] + (side == 0 ? -1 : 1) * plug_x, pin_y(k), nn_pcb_z + 1.0 + plug_z];
module plug(side, k) {
    s = side == 0 ? -1 : 1;
    translate([pin_x[side] + (s < 0 ? -strip_x - 2.54 : strip_x), pin_y(k) - 1.27, nn_pcb_z + 1.0]) cube([2.54, 2.54, 2.5]);   // strip
    translate(hbase(side, k) + [side == 0 ? -dupont_len : 0, -1.22, -1.27]) cube([dupont_len, 2.44, 2.54]);   // housing, 2.44 wide so they read apart
}
module headers_full() for (side = [0, 1], k = pins(side)) if (!direct(side, k)) {
    if (headers == "wires") wire([[pin_x[side], pin_y(k), nn_pcb_z + 1.0], lead_start(side, k)], lead_d); else plug(side, k);
}
// The two M2 screws that hold the tray, pan or cap heads.
tray_screws = [[322.32, -47.07], [355.99, -62.82]];
module tray_screw_heads() for (p = tray_screws) translate([p[0], p[1], 8.68]) cylinder(d = 4, h = 1.6, $fn = 24);
function lead_start(side, k) = direct(side, k) ? [pin_x[side], pin_y(k), nn_pcb_z + 1.5]
    : headers != "wires" ? hbase(side, k) + dupont_len * [side == 0 ? -1 : 1, 0, 0]
    : [pin_x[side] + (side == 0 ? -2 : 2), pin_y(k), nn_pcb_z + 2.5];

// ---------------- power: battery, switch, JST, leads ----------------
jst = [[306, -50.5, 2.2], [9.0, 5.0, 6.0]];   // JST-PH 2.0 plug + socket mated, on the floor between harness and tray
sw_pin_y = wall_in_y - 3.6 - 3.5;             // switch pin tips
module power_bits() {
    translate(jst[0]) cube(jst[1]);
    switch_body();
    for (k = [-1, 0, 1]) translate([trrs_hole[0] + 2.54 * k - 0.25, sw_pin_y, trrs_hole[1] - 0.25]) cube([0.5, 3.5, 0.5]);
}
// Routes keep to the free band: case bosses stop below z 8, the plate's ledges start at z 22,
// and the tray stands on its bosses with 3 mm free under it.
module power_leads() {
    // battery lead: out of the pocket's back-right gap, over the boss and the harness, into the JST plug
    bx = bat_c[0] + bat[0] / 2;
    wire([[bx + 0.8, -41, 5.5], [bx + 2, -44, 9.5], [305.4, -46.5, 9.5], [305.4, -48, 5.2]], 1.2);
    // battery + : JST socket -> under the tray, in front of its left boss -> up its right side -> switch middle pin
    wire([[315.6, -48.5, 4.5], [317, -53, 3.4], [357.5, -53, 3.4], [359.5, -45, 3.4], [359.5, -41.6, 9.6], [353.9, -41.6, 9.6]], 1.2);
    // to the battery pad at the switch's corner (first hole, USB end), under the plugs. That pad is B+ on the left half
    // and B- on the right one, where the switch's lead to B+ takes the other route, over the plugs.
    wire([[351.36, -41.6, 9.6], [349.3, -41.6, 10.2], [349.3, -39, 10.6], [348.8, -38, 12.6], [346.91, pin_y(-1), 12.4], [346.91, pin_y(-1), nn_pcb_z + 1.6]], 1.2);
    // the other battery lead: JST socket -> up and over the plugs -> battery pad at the other corner
    wire([[315.2, -47, 7.0], [314.8, -44, 16], [334.2, -42, 16], [334.2, -37, 13], [331.98, pin_y(-1), nn_pcb_z + 1.6]], 1.2);
}
module usb_plug() translate([339.57 - 6.2, -30.65 + 0.2, 8.73 - 3.25]) cube([12.4, 22, 6.5]);   // cable overmould, outside

// ---------------- display, encoder ----------------
module nice_view_full() {
    nice_view();
    // Leads: along the floor under the keywell and in front of the harness, then up to the D1 row:
    // beside the JST on the left half, along the far side wall on the right half. CS (D1) crosses on its own.
    if (d1_side == 0) {
        wire([from_oled_world([260, 6.1, -4.5]), [262, -138, 4], [262, -81, 4], [313.5, -81, 4], [313.5, -60, 6], lead_start(0, 5) + [-3, -1, 0]], 3.0);
        wire([[314.6, -50, 12], [314.6, -47, 16], [331.98, -40, 16], lead_start(0, 0) + [0, 0, 3.5], lead_start(0, 0)], wire_d);
    } else {
        wire([from_oled_world([260, 6.1, -4.5]), [262, -138, 4], [262, -81, 4], [364, -81, 4], [364.9, -69, 9], [364.9, -60, 10.5]], 3.0);
        wire([[364.9, -58, 12], [364.9, -50, 16], [346.91, -40, 16], lead_start(1, 0) + [0, 0, 3.5], lead_start(1, 0)], wire_d);
    }
}
function from_oled_world(v) = let(m = [[1, 0, 0, 0], [0, 1, 0, -150.04], [0, 0, 1, 19.17], [0, 0, 0, 1]]
    * [[1, 0, 0, 0], [0, cos(7.57), -sin(7.57), 0], [0, sin(7.57), cos(7.57), 0], [0, 0, 0, 1]], r = m * [v[0], v[1], v[2], 1]) [r[0], r[1], r[2]];

enc_hole = 4.34;                     // shaft hole length (two rims ~4.3 mm apart)
enc_body = [12.0, 12.5, 6.5];        // EC11 body below its mounting face
enc_knob = [16, 11];                 // knob d, h (BOM: about 16 x 16 x 11)
enc_drop = 0.2;                      // body face below the hole mid-depth - enc_hole/2: the plate underside dips 0.17 at the front
function eframe() = let(c = encoder_pose[0], n = unit(encoder_pose[1]), x = unit([1, 0, 0] - n[0] * n), y = cross(n, x))
    [[x[0], y[0], n[0], c[0]], [x[1], y[1], n[1], c[1]], [x[2], y[2], n[2], c[2]], [0, 0, 0, 1]];
module encoder_full() multmatrix(eframe()) {
    translate([-enc_body[0] / 2, -enc_body[1] / 2, -enc_hole / 2 - enc_drop - enc_body[2]]) cube(enc_body);
    translate([0, 0, -enc_hole / 2 - enc_drop]) cylinder(d = 6.8, h = enc_hole + enc_drop, $fn = 24);   // M7 bushing (hole is ~7)
    cylinder(d = 6, h = enc_hole / 2 + 12, $fn = 16);                                                     // shaft
    translate([0, 0, enc_hole / 2 + 1]) cylinder(d = enc_knob[0], h = enc_knob[1], $fn = 32);              // knob
    for (k = [-1, 0, 1]) translate([2.5 * k - 0.4, -enc_body[1] / 2 - 0.8, -enc_hole / 2 - enc_drop - enc_body[2] - 3.5]) cube([0.8, 0.8, 3.5]);
}
function enc_pt(v) = let(r = eframe() * [v[0], v[1], v[2], 1]) [r[0], r[1], r[2]];
module encoder_leads() wire([enc_pt([0, -7.05, -enc_hole / 2 - enc_drop - enc_body[2] - 4.7]), [234, -62, 11], [245, -52, 10], [287, -47, 10], [304, -44.5, 11],
    each d1_side == 0 ? [lead_start(0, 1) + [-3, -0.6, 0.5]] : [[308, -43, 16], [364.8, -43, 16], lead_start(1, 1) + [2, 0, 0]]], 2.0);

// ---------------- matrix harness: 12-pin Dupont pair + leads ----------------
harness = [[289, -72, 2.2], [15.2, 28, 5.1]];     // mated 2x6 housings on the floor behind the keywell: plate side front, case side back
function hp(dx, dy) = [harness[0][0] + dx, harness[0][1] + dy, harness[0][2] + 2.55];
lead_y = bat_c[1] - bat[1] / 2 - bat_clear - bat_wall - 1.5;     // leads reach the floor in front of the battery pocket
function drop(e) = e[0] < harness[0][0] && e[1] > lead_y ? [[e[0], lead_y, 10], [e[0], lead_y, 5]] : [[e[0], e[1], 5]];
module harness_full() {
    translate(harness[0]) cube(harness[1]);
    // column and row leads: from each column's back end / each row's inner end, down in front of the
    // harness and into the plate-side housing
    // Each lead leaves its column / row bus at one key, drops to the floor (in front of the battery
    // pocket if the key is above it) and runs along it into the plate-side housing.
    for (c = [0 : 5]) let(l = keys_in_col(c), i = nearest(l, 1, -85), e = at(i, pad_c), h = 1.27 + 2.54 * c)
        wire([e, each drop(e), [harness[0][0] + h, -77, 4.5], hp(h, -1)], lead_d);
    for (r = [0 : 4]) let(l = [for (i = keys_in_row(r)) if (key_poses[i][0][1] < -62) i], i = nearest(l, 0, 280), e = at(i, r == 4 ? dio_k(i) : [9.8 * mx, row_y(i), row_over]), h = 1.27 + 2.54 * r)
        wire([e, each drop(e), [harness[0][0] + 15.2 - h, -78, 4.5], hp(15.2 - h, -1)], lead_d);
    // the leads from the case-side housing to the controller's Dupont ends, as two bundles
    wire([hp(7.6, 27.5), [300, -46, 10.5], [310, -55, 11.5], lead_start(0, 8) + [-3, 0, 0]], 3.5);
    wire([hp(7.6, 27.5), [302, -45, 16.5], [338, -44, 16.5], [364.8, -44, 16.5], [365, -47, 14], [365, -52, 10.5]], 3.5);
}
// ---------------- the assembly ----------------
module switches()   for (i = [0 : NK - 1]) at_key(i) choc();
module sockets()    for (i = [0 : NK - 1]) at_key(i) chir() socket();
module diodes()     for (i = [0 : NK - 1]) at_key(i) diode(i);
module capset(p)    for (i = [0 : NK - 1]) at_key(i) keycap(p, i);
module case_()      import(str(STL, "Left_Case.stl"));
module bottom_()    import(str(STL, "Left_Bottom plate, 2mm thick, with 6.5cm palmrest.stl"));
module cover_()     import(str(STL, "Oled cover 1.5mm thickness.stl"));
module under_plate() { sockets(); diodes(); column_wires(); row_wires(); for (i = [0 : NK - 1]) at_key(i) translate([-6.9, -6.9, -choc_below]) cube([13.8, 13.8, choc_below]); }

if (part == "all") {
    color("silver", 0.25) case_();
    color("darkgreen", 0.35) plate_left();
    color("dimgray") bottom_();
    color("orange") { holder_left(); battery_walls(); }
    color("white", 0.5) cover_();
    color("ivory") switches();
    color("gold") sockets();
    color("black") diodes();
    color("goldenrod") column_wires();
    color("royalblue") row_wires();
    color("steelblue", 0.45) capset(caps == "pressed");
    color("blue") battery();
    color("purple") controller_full();
    color("black") headers_full();
    color("red") power_bits();
    color("crimson") power_leads();
    color("cyan") nice_view_full();
    color("tomato") encoder_full();
    color("tomato") encoder_leads();
    color("dimgray") harness_full();
    color("darkslategray", 0.6) usb_plug();
}
module real() if (half == "right") to_right(1189.12) children(); else children();   // the right half as it really is
if (part == "floor") real() {     // what sits on the floor and at the back: no keywell, no case
    color("dimgray") bottom_();
    color("orange") { holder_left(); battery_walls(); }
    color("blue") battery(); color("purple") controller_full(); color("black") headers_full();
    color("red") power_bits(); color("crimson") power_leads();
    color("cyan") nice_view_full(); color("tomato") { encoder_full(); encoder_leads(); }
    color("dimgray") harness_full();
    color("silver", 0.35) intersection() { case_(); translate([200, -170, 0]) cube([200, 150, 14]); }   // case cut at z 14
}
if (part == "inside") {    // no case, no caps, no plate: the internals only
    color("dimgray") bottom_();
    color("orange") { holder_left(); battery_walls(); }
    color("ivory") switches(); color("gold") sockets(); color("black") diodes();
    color("goldenrod") column_wires(); color("royalblue") row_wires();
    color("blue") battery(); color("purple") controller_full(); color("black") headers_full();
    color("red") power_bits(); color("crimson") power_leads();
    color("cyan") nice_view_full(); color("tomato") { encoder_full(); encoder_leads(); }
    color("dimgray") harness_full();
}

if (part == "layout") {    // where the bought parts go, seen from above, plate removed
    color("silver") case_(); color("dimgray") bottom_(); color("orange") { holder_left(); battery_walls(); }
    color("blue") battery(); color("purple") controller_full(); color("red") { switch_body(); switch_knob(); }
}

module cut() intersection() { children(); translate([269.5 - 0.4, -170, -5]) cube([0.8, 150, 50]); }
if (part == "section") {   // a slice through the middle column (col 2), seen from the right
    color("silver") cut() case_(); color("darkgreen") cut() plate_left(); color("dimgray") cut() bottom_();
    color("ivory") cut() switches(); color("gold") cut() sockets(); color("black") cut() diodes();
    color("steelblue") cut() capset(false); color("blue") cut() battery(); color("orange") cut() battery_walls();
    color("cyan") cut() nice_view_full(); color("white") cut() cover_();
    color("goldenrod") cut() column_wires(); color("royalblue") cut() row_wires(); color("dimgray") cut() harness_full();
}

// ---------------- checks: each must be EMPTY ----------------
module others_caps(i, p) for (j = [0 : NK - 1]) if (j != i) at_key(j) keycap(p, j);
module rigid_inside() { holder_left(); battery(); battery_walls(); controller_full(); power_bits(); nice_view(); harness_full_rigid(); }
if (part == "check_power_bits")  intersection() { power_bits(); union() { case_(); plate_left(); bottom_(); holder_left(); battery(); battery_walls(); harness_full_rigid(); headers_full(); } }
module harness_full_rigid() translate(harness[0]) cube(harness[1]);

if (part == "check_caps_released") for (i = [0 : NK - 1]) intersection() { at_key(i) keycap(false, i); others_caps(i, false); }
if (part == "check_caps_pressed")  for (i = [0 : NK - 1]) intersection() { at_key(i) keycap(true, i); others_caps(i, false); }
if (part == "check_caps_case")     intersection() { capset(true); union() { case_(); encoder_full(); } }
if (part == "check_caps_plate")    intersection() { capset(true); plate_left(); }
if (part == "check_switch_plate")  intersection() { switches(); plate_left(); }          // switch bodies vs the plate (hole fit)
if (part == "check_socket_plate")  intersection() { union() { sockets(); diodes(); } plate_left(); }
if (part == "check_wires_plate")   intersection() { union() { column_wires(); row_wires(); } plate_left(); }
if (part == "check_wires_pegs")    intersection() { union() { column_wires(); row_wires(); } pegs(); }
if (part == "check_columns")       for (a = [0 : 4], b = [a + 1 : 5]) intersection() { column_wire(a); column_wire(b); }     // two wires need the room of two
if (part == "check_row_column")    intersection() { column_wires(); row_wires(); }     // a touch here is a short circuit
if (part == "check_under_case")    intersection() { under_plate(); union() { case_(); bottom_(); } }
if (part == "check_under_inside")  intersection() { under_plate(); rigid_inside(); }
if (part == "check_under_encoder") intersection() { under_plate(); encoder_full(); }
if (part == "check_encoder_plate") intersection() { encoder_full(); plate_left(); }
if (part == "check_encoder_case")  intersection() { encoder_full(); union() { case_(); switches(); } }
if (part == "check_nv_switches")   intersection() { nice_view(); union() { switches(); sockets(); diodes(); column_wires(); row_wires(); encoder_full(); } }
if (part == "check_ctrl_parts")    intersection() { union() { controller_full(); headers_full(); } union() { case_(); plate_left(); power_bits(); battery(); battery_walls(); under_plate(); } }
if (part == "check_screws")        intersection() { tray_screw_heads(); union() { case_(); plate_left(); controller_full(); headers_full(); power_bits(); under_plate(); } }
if (part == "check_ctrl_tray")     intersection() { union() { controller_full(); headers_full(); } holder_left(); }
// the battery, already at its datasheet maximum, 1.2 higher (tape, uneven floor, some swelling); the leads over it can move
if (part == "check_bat_room")      intersection() { translate([0, 0, 1.2]) battery(); union() { case_(); plate_left(); switches(); under_plate(); encoder_full(); harness_full_rigid(); holder_left(); } }
if (part == "check_harness")       intersection() { harness_full_rigid(); union() { case_(); plate_left(); bottom_(); under_plate(); battery(); battery_walls(); holder_left(); encoder_full(); } }
if (part == "check_leads_case")    intersection() { union() { power_leads(); encoder_leads(); harness_leads(); nv_leads(); } union() { case_(); plate_left(); bottom_(); } }
// leads vs rigid parts; a lead's own end (into the JST, a pad, a pin or the encoder) is a joint, not a clash
if (part == "check_leads_parts")   intersection() { union() { power_leads(); encoder_leads(); harness_leads(); nv_leads(); } union() { battery(); battery_walls(); holder_left(); switches(); controller_full(); sockets(); headers_full(); harness_full_rigid(); nice_view(); } }
if (part == "check_usb_plug")      intersection() { usb_plug(); union() { case_(); bottom_(); power_bits(); } }
module harness_leads() difference() { harness_full(); harness_full_rigid(); }
module nv_leads() difference() { nice_view_full(); nice_view(); }
