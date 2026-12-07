// ChipBot v0.1 : throwable two-wheel rover with a microchip reader tail
// Part of the Overwatch project (animal control side).
//
// Every printable part lives in this one file. Pick a part with -D part="..."
//   openscad -o wheel.stl -D 'part="wheel"' chipbot.scad
// Parts: wheel, body_tube, end_cap, tail_collar, tail_boom, coil_paddle, assembly
//
// Units are mm. Untested geometry: print one of each, check fits, then tune
// the values in the "Fit" and "Hardware" sections.

part = "assembly";
model_rev = "0.1.0";  // bump when geometry changes; drawings must match
echo(str("model_rev = ", model_rev));
$fn = 96;

// ---------- Fit ----------
fit       = 0.25;  // general sliding clearance per side
shaft_fit = 0.0;   // extra on the D-shaft hole (TPU press fit, raise for PETG)

// ---------- Hardware: N20 micro gearmotor ----------
n20_w       = 12;   // gearbox face, wide side
n20_h       = 10;   // gearbox face, narrow side
n20_hole_sp = 9;    // M1.6 mounting holes on the gearbox face
n20_shaft_d = 3;    // D-shaft
n20_flat    = 2.5;  // D-shaft across the flat

// ---------- Wheels ----------
wheel_d   = 110;
wheel_w   = 28;
rim_th    = 4;
lugs      = 24;     // tread lugs for dirt, grass, gravel
lug_h     = 3.5;
lug_w     = 4;
hub_d     = 13;
hub_depth = 7;      // how far the shaft goes into the hub
web_th    = 3;
spoke_w   = 4;
wheel_gap = 1.2;    // space between end cap and wheel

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
tab_th      = 6;
boom_th     = 4;
boom_w      = 20;
knuckle_d   = 9;
knuckle_w   = 10;   // boom knuckle width (center of the hinge)
pk_w        = 8;    // each paddle knuckle width
pin_d       = 3.3;  // M3 nylon screw as the hinge pin
pivot_h     = knuckle_d/2 + 0.5;  // hinge height above ground when sitting level

// ---------- Coil paddle ----------
paddle_l       = 80;
paddle_w       = 70;
paddle_th      = 6;
paddle_r       = 8;    // corner radius
ramp_len       = 8;    // ski chamfer so it rides up onto the animal
coil_od        = 60;   // OUTER diameter of the reader coil. Measure yours.
coil_groove_w  = 4;    // radial width of the coil bundle
coil_floor     = 1.2;  // plastic between coil and animal. Thinner = more range.
wire_y         = 18;   // where the coil leads exit toward the hinge

// ---------- Derived ----------
wheel_r  = wheel_d/2;
tube_id  = tube_od - 2*tube_wall;
plug_d   = tube_id - 2*fit;
collar_ri = tube_od/2 + fit;
collar_ro = collar_ri + collar_wall;
// Boom length is solved so the hinge sits pivot_h above the ground.
hinge_off = tab_th/2 + knuckle_d/2;
r_end     = (wheel_r - pivot_h - hinge_off*cos(tail_angle)) / sin(tail_angle);
boom_len  = r_end - (collar_ro + 1);
echo(str("boom_len = ", boom_len, " mm"));
echo(str("hinge_behind_axle = ", r_end*cos(tail_angle) - hinge_off*sin(tail_angle)));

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
// Wheel (print 2, TPU 95A, inner face down)
// =====================================================================
module wheel() {
    rim_out = wheel_r - lug_h;
    rim_in  = rim_out - rim_th;
    difference() {
        union() {
            difference() {
                cylinder(r = rim_out, h = wheel_w);
                translate([0, 0, -1]) cylinder(r = rim_in, h = wheel_w + 2);
            }
            for (i = [0 : lugs - 1]) rotate(i * 360 / lugs)
                translate([rim_out - 0.5, -lug_w/2, 0]) cube([lug_h + 0.5, lug_w, wheel_w]);
            cylinder(r = rim_in + 0.5, h = web_th);
            for (i = [0 : 5]) rotate(i * 60 + 30)
                translate([0, -spoke_w/2, 0]) cube([rim_in + 0.5, spoke_w, wheel_w * 0.6]);
            cylinder(d = hub_d, h = hub_depth);
        }
        translate([0, 0, -1]) d_shaft(hub_depth + 2);
        // lightening holes between spokes
        for (i = [0 : 5]) rotate(i * 60)
            translate([(hub_d/2 + rim_in)/2 + 2, 0, -1])
                cylinder(d = (rim_in - hub_d/2) * 0.5, h = web_th + 2);
    }
}

// =====================================================================
// Body tube (print 1, PETG, standing up)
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
// End cap (print 2, PETG, flange down). Holds one N20 with 2x M1.6 screws.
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
// Tail collar (print 1, PETG, standing up). Slides onto the middle of the tube.
// =====================================================================
module tail_collar() {
    difference() {
        union() {
            cylinder(r = collar_ro, h = collar_h, center = true);
            rotate(180 - tail_angle)
                translate([collar_ro - 1, -tab_th/2, -collar_h/2]) cube([tab_len + 1, tab_th, collar_h]);
        }
        cylinder(r = collar_ri, h = collar_h + 2, center = true);
        // 2x M3 bolts into the boom
        rotate(180 - tail_angle) for (d = [6, 16])
            translate([collar_ro + d, 0, 0]) rotate([90, 0, 0]) cylinder(d = 3.3, h = tab_th + 2, center = true);
        // M3 set screw pilot on top so the collar cannot spin on the tube
        rotate(-90) translate([collar_ri - 1, 0, 0]) rotate([0, 90, 0]) cylinder(d = 2.8, h = collar_wall + 2);
    }
}

// =====================================================================
// Tail boom (print 1, PETG or TPU 95A for more forgiveness, flat)
// =====================================================================
module tail_boom() {
    neck_start = boom_len - knuckle_d/2 - 1;
    difference() {
        union() {
            translate([0, -boom_w/2, 0]) cube([neck_start, boom_w, boom_th]);
            translate([0, -knuckle_w/2, 0]) cube([boom_len, knuckle_w, boom_th]);
            hull() {
                translate([boom_len - 8, -knuckle_w/2, 0]) cube([1, knuckle_w, boom_th]);
                translate([boom_len, 0, knuckle_d/2]) rotate([90, 0, 0])
                    cylinder(d = knuckle_d, h = knuckle_w, center = true);
            }
        }
        for (x = [5, 15]) translate([x, 0, -1]) cylinder(d = 3.3, h = boom_th + 2);
        translate([boom_len, 0, knuckle_d/2]) rotate([90, 0, 0])
            cylinder(d = pin_d, h = knuckle_w + 2, center = true);
        // zip-tie slots for the coil leads
        for (x = [28, 28 + (neck_start - 36)/2, neck_start - 8]) for (s = [-1, 1])
            translate([x - 0.9, s * (boom_w/2 - 3.5) - 2.1, -1]) cube([1.8, 4.2, boom_th + 2]);
    }
}

// =====================================================================
// Coil paddle (print 1, PETG, flat). Coil goes in the groove from the top,
// then pot it with epoxy or hot glue. The bottom skin is what touches fur.
// =====================================================================
module coil_paddle() {
    x0 = knuckle_d/2 + 0.8;        // paddle body starts here
    cx = x0 + paddle_l/2;
    groove_r = coil_od/2 + 0.3;
    difference() {
        union() {
            // body with ski chamfers on both ends
            hull() {
                translate([cx, 0, 0]) rrect(paddle_l - 2*ramp_len, paddle_w, 0.01, paddle_r);
                translate([cx, 0, paddle_th - 0.01]) rrect(paddle_l, paddle_w, 0.01, paddle_r);
            }
            // hinge knuckles either side of the boom knuckle
            for (s = [-1, 1]) {
                y = s * (knuckle_w/2 + 0.4 + pk_w/2);
                hull() {
                    translate([0, y, knuckle_d/2]) rotate([90, 0, 0]) cylinder(d = knuckle_d, h = pk_w, center = true);
                    translate([x0 + ramp_len + 2, y - pk_w/2, 0]) cube([1, pk_w, paddle_th]);
                }
            }
        }
        // hinge pin
        translate([0, 0, knuckle_d/2]) rotate([90, 0, 0])
            cylinder(d = pin_d, h = paddle_w, center = true);
        // clearance for the boom knuckle to swing
        translate([0, 0, knuckle_d/2]) rotate([90, 0, 0])
            cylinder(d = knuckle_d + 1.5, h = knuckle_w + 0.8, center = true);
        translate([0, -(knuckle_w + 0.8)/2, -1]) cube([x0 + 1, knuckle_w + 0.8, paddle_th + 2]);
        // coil groove, open on top
        translate([cx, 0, coil_floor]) difference() {
            cylinder(r = groove_r, h = paddle_th);
            translate([0, 0, -1]) cylinder(r = groove_r - coil_groove_w, h = paddle_th + 2);
        }
        // lead channel from the groove out to the hinge end
        gx = cx - sqrt(groove_r * groove_r - wire_y * wire_y);
        translate([-1, wire_y - 1.25, coil_floor]) cube([gx + 3, 2.5, paddle_th]);
    }
}

// =====================================================================
// Assembly preview (robot faces +X, axle along Y, ground at Z = 0)
// =====================================================================
module to_world() { translate([0, 0, wheel_r]) rotate([-90, 0, 0]) children(); }

module tab_frame() { to_world() rotate(180 - tail_angle) children(); }

// Part index used by the assembly, the exploded view, and the drawing script.
//   0 body_tube   1 end_cap (+Y)   2 end_cap (-Y)   3 wheel (+Y)   4 wheel (-Y)
//   5 tail_collar 6 tail_boom      7 coil_paddle
part_names  = ["body_tube", "end_cap", "end_cap", "wheel", "wheel",
               "tail_collar", "tail_boom", "coil_paddle"];
part_colors = ["SlateGray", "DimGray", "DimGray", "#2b2b2b", "#2b2b2b",
               "DarkOrange", "Orange", "Gold"];

// Direction the tail points (back and down), for exploding it outward.
tail_dir = [-cos(tail_angle), 0, -sin(tail_angle)];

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
    if (i == 7) translate(tail_dir * 80*e) boom_frame()
        // paddle hangs level from the hinge
        translate([boom_len, 0, knuckle_d/2]) rotate([0, tail_angle, 0])
            translate([0, 0, -knuckle_d/2]) coil_paddle();
}

// Frame of the boom: bolted to the lower face of the collar tab.
module boom_frame() {
    tab_frame() translate([collar_ro + 1, -tab_th/2, 0]) rotate([90, 0, 0]) children();
}

module assembly() { for (i = [0 : 7]) color(part_colors[i]) placed(i, 0); }
module exploded() { for (i = [0 : 7]) color(part_colors[i]) placed(i, 1); }

// =====================================================================
if      (part == "wheel")       wheel();
else if (part == "body_tube")   body_tube();
else if (part == "end_cap")     end_cap();
else if (part == "tail_collar") tail_collar();
else if (part == "tail_boom")   tail_boom();
else if (part == "coil_paddle") coil_paddle();
else if (part == "assembly")    assembly();
else if (part == "exploded")    exploded();
// part = "none" draws nothing, for scripts that include this file
