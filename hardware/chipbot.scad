// SPDX-License-Identifier: CERN-OHL-S-2.0
// Copyright 2026 Eric (esanacore) and Lantern contributors
// ChipBot v0.2 : throwable two-wheel rover with a microchip reader tail
// Part of the Overwatch project (animal control side).
//
// Every printable part lives in this one file. Pick a part with -D part="..."
//   openscad -o wheel.stl -D 'part="wheel"' chipbot.scad
// Parts: wheel, body_tube, end_cap, tail_collar, tail_boom, paddle_half,
//        assembly, assembly_flipped, exploded
//
// v0.2 makes the robot work whichever way it lands. The tail is symmetric
// about a plane through the axle and the paddle reads from either face, so
// when the robot lands "upside down", driving swings the tail over the top
// (motor reaction torque) and it lands as a mirror image of itself. See
// docs/adr/0005-symmetric-tail-self-righting.md.
//
// Materials: ASA body parts and TPU wheels (PETG is fine for bench prototypes).
// Never PLA: bleach cleaning, sun, and heat in a parked vehicle.
// Units are mm. Untested geometry: print one of each, check fits, then tune
// the values in the "Fit" and "Hardware" sections.

part = "assembly";
model_rev = "0.2.1";  // bump when geometry changes; drawings must match
echo(str("model_rev = ", model_rev));
$fn = 96;

// ---------- Fit ----------
fit        = 0.25;  // general sliding clearance per side
shaft_fit  = 0.0;   // extra on the D-shaft hole (TPU press fit, raise for ASA or PETG)
hinge_gap  = 0.8;   // loose on purpose: grit and mud must not jam the hinge

// ---------- Hardware: N20 micro gearmotor ----------
n20_w       = 12;   // gearbox face, wide side
n20_h       = 10;   // gearbox face, narrow side
n20_hole_sp = 9;    // M1.6 mounting holes on the gearbox face
n20_shaft_d = 3;    // D-shaft
n20_flat    = 2.5;  // D-shaft across the flat
n20_shaft_len = 9;  // shaft length past the gearbox face (Pololu MP: 9 mm)
screw_head_h  = 1.6; // tallest M1.6 head allowed (pan 1.3, socket cap 1.6)
screw_head_d  = 3.2; // M1.6 head diameter

// ---------- Wheels (closed, paddle tread for mud) ----------
wheel_d   = 110;    // over the tread
wheel_w   = 32;
lugs      = 14;     // few, tall paddles shed mud better than many small ones
lug_h     = 6;
lug_w     = 6;
hub_depth = 7;      // how far the shaft goes into the hub
wheel_gap = 1.2;    // space between end cap and wheel
side_chamfer = 2;   // softens the rim edge so it does not dig in sideways
screw_relief = 1.2; // pocket in the hub face so the wheel clears the M1.6 heads

// ---------- Body ----------
tube_od    = 52;
tube_wall  = 2.4;
tube_len   = 130;
cap_flange = 3;
cap_plug   = 10;    // depth the cap plugs into the tube
front_wall = 1.6;   // cap wall the gearbox face screws against
aux_d      = 7;     // hole in each cap for a power switch or charge port

// ---------- Tail ----------
tail_angle  = 25;   // boom angle below horizontal
collar_h    = 20;
collar_wall = 3;
tab_len     = 22;
cheek_th    = 3;    // each clevis cheek
boom_th     = 4;
boom_w      = 20;
knuckle_d   = 8;    // same as paddle_th so the hinge is flush both ways up
knuckle_w   = 10;   // boom knuckle width (center of the hinge)
pk_w        = 8;    // each paddle knuckle width
pin_d       = 3.6;  // 3 mm pin (M3 PEEK screw or G10 rod) with mud clearance

// ---------- Coil paddle (two identical halves, coil in the middle) ----------
paddle_l       = 80;
paddle_w       = 70;
paddle_th      = 8;    // both halves together
paddle_r       = 8;    // corner radius
ramp_len       = 8;    // ski chamfer so it rides up onto the animal
ramp_h         = 3;    // chamfer height on each face
coil_od        = 60;   // OUTER diameter of the reader coil. Measure yours.
coil_groove_w  = 4;    // radial width of the coil bundle
coil_skin      = 1.2;  // plastic between coil and animal on each face
wire_y         = 18;   // where the coil leads exit toward the hinge (both sides)
lead_w         = 3.2;  // lead channel width (two thin leads side by side)
lead_exit_h    = 1.2;  // channel height where it leaves the front edge. Keep it
                       // well under the edge thickness (paddle_th - 2*ramp_h)
                       // so the leads exit the edge, never a contact face.

// ---------- Derived ----------
wheel_r   = wheel_d/2;
tube_id   = tube_od - 2*tube_wall;
plug_d    = tube_id - 2*fit;
collar_ri = tube_od/2 + fit;
collar_ro = collar_ri + collar_wall;
slot_w    = boom_th + 2*fit;               // clevis slot for the boom
pivot_h   = paddle_th/2 + 0.5;             // hinge height above ground when level
// The boom sits on the clevis mid-plane, which passes through the axle, so
// the tail is a mirror image of itself front to back. Boom length is solved
// so the hinge sits pivot_h above the ground.
r_end     = (wheel_r - pivot_h) / sin(tail_angle);
boom_len  = r_end - (collar_ro + 1);
paddle_x0 = knuckle_d/2 + hinge_gap + 0.6; // paddle body starts here
echo(str("boom_len = ", boom_len, " mm"));
echo(str("hinge_behind_axle = ", r_end*cos(tail_angle)));
echo(str("hinge_height = ", wheel_r - r_end*sin(tail_angle)));
// Lowest fixed part of the body is the tail collar; the wheels must hold it
// off the ground (FR-001-AC-2).
echo(str("ground_clearance = ", wheel_r - collar_ro));
// The M1.6 heads that hold each motor sit proud of the cap face, inside the
// gap between cap and wheel. The wheel has a relief pocket so it clears them.
echo(str("screw_head_clearance = ", wheel_gap + screw_relief - screw_head_h));
// Shaft length actually inside the hub, past the cap wall, gap, and relief.
echo(str("shaft_engagement = ", min(hub_depth, n20_shaft_len - front_wall - wheel_gap) - screw_relief));
echo(str("paddle_x0 = ", paddle_x0));

// =====================================================================
// Helpers
// =====================================================================
module d_shaft(h) {
    d = n20_shaft_d + shaft_fit;
    intersection() {
        cylinder(d = d, h = h);
        translate([-d/2, -d/2, 0]) cube([d, n20_flat + shaft_fit/2, h]);
    }
}

module rrect(l, w, h, r) {
    linear_extrude(h) offset(r) offset(-r) square([l, w], center = true);
}

// =====================================================================
// Wheel (print 2, TPU 95A, hub face up). Closed: no pockets for mud to pack
// into. Print with 3 walls and 10 to 15% gyroid so it acts like a
// semi-pneumatic tire. Modeled with the hub face at Z = 0; flip it in the
// slicer so the shaft hole and screw relief are open pockets on top and
// nothing has to bridge. The lug ends start side_chamfer above the bed and
// need support (or accept a little droop on the first lug layers).
// =====================================================================
module wheel() {
    rim_r = wheel_r - lug_h;
    difference() {
        union() {
            // closed body with softened side edges
            hull() {
                translate([0, 0, side_chamfer]) cylinder(r = rim_r, h = wheel_w - 2*side_chamfer);
                cylinder(r = rim_r - side_chamfer, h = wheel_w);
            }
            // paddle lugs, stopped short of the faces so mud can leave sideways
            for (i = [0 : lugs - 1]) rotate(i * 360 / lugs)
                translate([rim_r - 1, -lug_w/2, side_chamfer])
                    cube([lug_h + 1, lug_w, wheel_w - 2*side_chamfer]);
        }
        translate([0, 0, -1]) d_shaft(hub_depth + 1);
        // relief for the two M1.6 screw heads on the cap face
        translate([0, 0, -1]) cylinder(d = n20_hole_sp + screw_head_d + 3, h = screw_relief + 1);
    }
}

// =====================================================================
// Body tube (print 1, ASA, standing up)
// =====================================================================
module body_tube() {
    difference() {
        cylinder(d = tube_od, h = tube_len);
        translate([0, 0, -1]) cylinder(d = tube_id, h = tube_len + 2);
        // coil lead pass-through, just outboard of the tail collar, facing the boom
        translate([0, 0, tube_len/2 + collar_h/2 + 6])
            rotate(180 - tail_angle) rotate([0, 90, 0]) cylinder(d = 5, h = tube_od);
    }
}

// =====================================================================
// End cap (print 2, ASA, flange down). Holds one N20 with 2x M1.6 screws.
// =====================================================================
module end_cap() {
    h = cap_flange + cap_plug;
    bx = n20_w + fit + 4;
    by = n20_h + fit + 4;
    difference() {
        union() {
            cylinder(d = tube_od, h = cap_flange);
            difference() {
                cylinder(d = plug_d, h = h);
                translate([0, 0, -1]) cylinder(d = plug_d - 4.8, h = h + 2);
            }
            translate([-bx/2, -by/2, 0]) cube([bx, by, h]);
            for (a = [0, 90, 180, 270]) rotate(a)
                translate([0, -1.2, 0]) cube([plug_d/2 - 1, 2.4, cap_flange + cap_plug * 0.6]);
        }
        // gearbox pocket, motor slides in from the inside
        translate([-(n20_w + fit)/2, -(n20_h + fit)/2, front_wall]) cube([n20_w + fit, n20_h + fit, h]);
        // shaft and bearing boss
        translate([0, 0, -1]) cylinder(d = 5, h = front_wall + 2);
        // M1.6 screws into the gearbox face
        for (s = [-1, 1]) translate([s * n20_hole_sp/2, 0, -1]) cylinder(d = 1.9, h = front_wall + 2);
        // aux hole: switch, charge port, or status LED
        translate([11, 11, -1]) cylinder(d = aux_d, h = h + 2);
    }
}

// =====================================================================
// Tail collar (print 1, ASA, standing up). Slides onto the middle of the
// tube. A clevis holds the boom on its mid-plane.
// =====================================================================
module tail_collar() {
    difference() {
        union() {
            cylinder(r = collar_ro, h = collar_h, center = true);
            rotate(180 - tail_angle)
                translate([collar_ro - 1, -(slot_w/2 + cheek_th), -collar_h/2])
                    cube([tab_len + 1, slot_w + 2*cheek_th, collar_h]);
        }
        cylinder(r = collar_ri, h = collar_h + 2, center = true);
        rotate(180 - tail_angle) {
            // boom slot
            translate([collar_ro + 0.5, -slot_w/2, -collar_h/2 - 1]) cube([tab_len + 2, slot_w, collar_h + 2]);
            // 2x M3 bolts through both cheeks and the boom
            for (d = [6, 16]) translate([collar_ro + d, 0, 0]) rotate([90, 0, 0])
                cylinder(d = 3.3, h = slot_w + 2*cheek_th + 2, center = true);
        }
        // M3 set screw pilot on top so the collar cannot spin on the tube
        rotate(-90) translate([collar_ri - 1, 0, 0]) rotate([0, 90, 0]) cylinder(d = 2.8, h = collar_wall + 2);
    }
}

// =====================================================================
// Tail boom (print 1, ASA, standing on its long edge so the hinge knuckle
// prints as an upright cylinder and the layers run along the boom). The
// knuckle and neck are narrower than the boom, so in that orientation they
// start (boom_w - knuckle_w)/2 above the bed and need support under them.
// Frame: X along the boom, Y through the thickness (centered), Z across the
// width (0 to boom_w).
// =====================================================================
module tail_boom() {
    neck_start = boom_len - knuckle_d/2 - 2;
    kz = (boom_w - knuckle_w)/2;
    difference() {
        union() {
            translate([0, -boom_th/2, 0]) cube([neck_start, boom_th, boom_w]);
            translate([0, -boom_th/2, kz]) cube([boom_len, boom_th, knuckle_w]);
            translate([boom_len, 0, kz]) cylinder(d = knuckle_d, h = knuckle_w);
        }
        for (x = [5, 15]) translate([x, 0, boom_w/2]) rotate([90, 0, 0])
            cylinder(d = 3.3, h = boom_th + 2, center = true);
        translate([boom_len, 0, kz - 1]) cylinder(d = pin_d, h = knuckle_w + 2);
        // zip-tie slots for the coil leads
        for (x = [28, 28 + (neck_start - 36)/2, neck_start - 8]) for (zz = [3.5, boom_w - 3.5])
            translate([x - 0.9, -boom_th/2 - 1, zz - 2.1]) cube([1.8, boom_th + 2, 4.2]);
    }
}

// =====================================================================
// Coil paddle. The whole paddle is symmetric about its mid-plane (Z = 0):
// the coil sits in the middle with coil_skin of plastic on each face, so it
// reads whichever face is down. It is printed as two identical halves
// (paddle_half), mating face down, then bonded with epoxy around the coil.
// Frame: hinge axis along Y at X = 0, Z = 0.
// =====================================================================
module paddle_full() {
    cx = paddle_x0 + paddle_l/2;
    groove_r = coil_od/2 + 0.3;
    gz = paddle_th/2 - coil_skin;               // groove half-height
    yk = knuckle_w/2 + hinge_gap + pk_w/2;      // paddle knuckle centers
    difference() {
        union() {
            // body with ski chamfers on both ends, on both faces
            hull() {
                translate([cx, 0, -paddle_th/2 + ramp_h]) rrect(paddle_l, paddle_w, paddle_th - 2*ramp_h, paddle_r);
                translate([cx, 0, -paddle_th/2]) rrect(paddle_l - 2*ramp_len, paddle_w, paddle_th, paddle_r);
            }
            for (s = [-1, 1]) hull() {
                translate([0, s*yk, 0]) rotate([90, 0, 0]) cylinder(d = knuckle_d, h = pk_w, center = true);
                translate([paddle_x0 + ramp_len + 1, s*yk - pk_w/2, -paddle_th/2]) cube([1, pk_w, paddle_th]);
            }
        }
        // hinge pin
        rotate([90, 0, 0]) cylinder(d = pin_d, h = paddle_w + 2, center = true);
        // swing clearance for the boom knuckle and neck
        rotate([90, 0, 0]) cylinder(d = knuckle_d + 2*hinge_gap, h = knuckle_w + 2*hinge_gap, center = true);
        translate([0, -(knuckle_w + 2*hinge_gap)/2, -paddle_th/2 - 1])
            cube([paddle_x0 + 0.5, knuckle_w + 2*hinge_gap, paddle_th + 2]);
        // coil groove, centered on the mid-plane
        translate([cx, 0, -gz]) difference() {
            cylinder(r = groove_r, h = 2*gz);
            translate([0, 0, -1]) cylinder(r = groove_r - coil_groove_w, h = 2*gz + 2);
        }
        // Lead channels on both sides so the two halves are identical. Each
        // one is full height at the coil groove and tapers under the ski
        // chamfer to lead_exit_h at the front edge, so it opens on the edge
        // and never breaks through a contact face (NFR-004). Pot both exits
        // with epoxy when bonding the halves.
        gx = cx - sqrt(groove_r * groove_r - wire_y * wire_y);
        flat_x = paddle_x0 + ramp_len;   // where the body reaches full thickness
        for (s = [-1, 1]) hull() {
            // thin slab right at the front edge (a longer one would move
            // the start of the taper and thin the skin)
            translate([paddle_x0 - 0.01, s*wire_y - lead_w/2, -lead_exit_h/2])
                cube([0.02, lead_w, lead_exit_h]);
            translate([flat_x, s*wire_y - lead_w/2, -gz])
                cube([gx + 3 - flat_x, lead_w, 2*gz]);
        }
    }
}

// One half: the top half of the paddle. Its mating face (Z = 0, where the
// coil groove opens) goes on the bed. Print two and bond them face to face.
module paddle_half() {
    intersection() {
        paddle_full();
        translate([-50, -paddle_w, 0]) cube([paddle_l + 100, 2*paddle_w, paddle_th]);
    }
}

// =====================================================================
// Assembly (robot faces +X, axle along Y, ground at Z = 0)
// =====================================================================
module to_world() { translate([0, 0, wheel_r]) rotate([-90, 0, 0]) children(); }

module tab_frame() { to_world() rotate(180 - tail_angle) children(); }

// Part index used by the assembly, the exploded view, and the drawing script.
//   0 body_tube   1 end_cap (+Y)   2 end_cap (-Y)   3 wheel (+Y)   4 wheel (-Y)
//   5 tail_collar 6 tail_boom      7 coil paddle (both halves)
part_names  = ["body_tube", "end_cap", "end_cap", "wheel", "wheel",
               "tail_collar", "tail_boom", "paddle_half"];
part_colors = ["SlateGray", "DimGray", "DimGray", "#2b2b2b", "#2b2b2b",
               "DarkOrange", "Orange", "Gold"];

// Direction the tail points (back and down), for exploding it outward.
tail_dir = [-cos(tail_angle), 0, -sin(tail_angle)];

// Frame of the boom: on the clevis mid-plane, width along the tube axis.
module boom_frame() {
    tab_frame() translate([collar_ro + 1, 0, -boom_w/2]) children();
}

// Place part i where it sits on the robot. e = explode distance scale (0 = assembled).
module placed(i, e = 0) {
    cap_y   = tube_len/2 + cap_flange;
    wheel_y = cap_y + wheel_gap;
    if (i == 0) to_world() translate([0, 0, -tube_len/2]) body_tube();
    if (i == 1) translate([0,  cap_y + 45*e, wheel_r]) rotate([ 90, 0, 0]) end_cap();
    if (i == 2) translate([0, -cap_y - 45*e, wheel_r]) rotate([-90, 0, 0]) end_cap();
    if (i == 3) translate([0,  wheel_y + 90*e, wheel_r]) rotate([-90, 0, 0]) wheel();
    if (i == 4) translate([0, -wheel_y - 90*e, wheel_r]) rotate([ 90, 0, 0]) wheel();
    if (i == 5) translate([0, 0, 55*e]) to_world() tail_collar();
    if (i == 6) translate(tail_dir * 40*e) boom_frame() tail_boom();
    if (i == 7) translate(tail_dir * 80*e) paddle_on_robot(1);
}

// The paddle hangs level from the hinge. side = 1 as built, -1 when the
// robot has landed the other way (the paddle swings to the mirror angle).
module paddle_on_robot(side = 1) {
    boom_frame() translate([boom_len, 0, boom_w/2]) rotate([-90, 0, 0])
        rotate([0, -side * tail_angle, 0]) paddle_full();
}

module assembly() { for (i = [0 : 7]) color(part_colors[i]) placed(i, 0); }
module exploded() { for (i = [0 : 7]) color(part_colors[i]) placed(i, 1); }

// The robot after landing the other way: everything turned about the axle
// so the tail rests on the ground in front, paddle swung to the mirror angle.
module assembly_flipped() {
    translate([0, 0, wheel_r]) rotate([0, -(180 - 2*tail_angle), 0]) translate([0, 0, -wheel_r]) {
        for (i = [0 : 6]) color(part_colors[i]) placed(i, 0);
        color(part_colors[7]) paddle_on_robot(-1);
    }
}

// =====================================================================
if      (part == "wheel")       wheel();
else if (part == "body_tube")   body_tube();
else if (part == "end_cap")     end_cap();
else if (part == "tail_collar") tail_collar();
else if (part == "tail_boom")   tail_boom();
else if (part == "paddle_half") paddle_half();
else if (part == "paddle_full") paddle_full();
else if (part == "paddle_assembled") paddle_on_robot(1);
else if (part == "paddle_flipped") assembly_flipped_paddle();
else if (part == "assembly")    assembly();
else if (part == "exploded")    exploded();
else if (part == "assembly_flipped") assembly_flipped();
// part = "none" draws nothing, for scripts that include this file

// Just the paddle, in the flipped pose (used by the tests).
module assembly_flipped_paddle() {
    translate([0, 0, wheel_r]) rotate([0, -(180 - 2*tail_angle), 0]) translate([0, 0, -wheel_r])
        paddle_on_robot(-1);
}
