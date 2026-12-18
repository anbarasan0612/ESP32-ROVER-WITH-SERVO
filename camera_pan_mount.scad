// ESP32-CAM Rover pan mount
// Units: millimetres. Select part = 0 (servo cradle), 1 (upright camera pan
// bracket), or 2 (both parts laid out for preview).

part = 2;
$fn = 64;

// Tune these values to the actual servo before printing.
servo_body_x = 23.2;
servo_body_y = 12.4;
servo_body_z = 23.0;
servo_lug_span = 32.0;
servo_lug_hole = 2.2;       // M2 self-tapping / clearance, adjust for screw

// AI-Thinker ESP32-CAM DIP-16 header geometry (datasheet dimensions).
pin_row_spacing = 22.86;
pin_pitch = 2.54;
pin_hole_d = 1.0;           // Tune for printer tolerance / header pin size.
board_bottom_z = 2.6;
pin_first_from_bottom = 4.58;
board_height = 40.5;
pin_count = 8;

// Base: flat mounting plate with a servo pocket, two end-lug slots,
// and four chassis mounting holes. The servo shaft faces upward.
module servo_cradle() {
    difference() {
        translate([-25,-20,0]) cube([50,40,4]);
        // Servo body pocket; leaves a 1.4 mm bottom so it can be taped/glued.
        translate([-servo_body_x/2,-servo_body_y/2,1.4])
            cube([servo_body_x,servo_body_y,servo_body_z+1]);
        // Openings at the ends for the servo mounting ears / screw access.
        for (x=[-servo_lug_span/2,servo_lug_span/2])
            translate([x,0,-0.1]) cylinder(d=servo_lug_hole,h=4.2);
        // Chassis mounting holes, 40 x 30 mm pattern.
        for (x=[-20,20], y=[-15,15])
            translate([x,y,-0.1]) cylinder(d=3.2,h=4.2);
    }
    // Short side rails keep the servo from sliding out of the shallow pocket.
    for (y=[-servo_body_y/2-1.2, servo_body_y/2+1.2])
        translate([-servo_body_x/2,y-1,4]) cube([servo_body_x,2,5]);
}

// Upright pan bracket. The square hub attaches to a standard four-arm SG90
// servo horn. Its backplate stands perpendicular to the horn/servo bed.
// Flush 2x8 pin holes and outer board-edge supports; lens points +Y.
module camera_plate() {
    difference() {
        union() {
            // Compact square rotating foot, sits on the servo horn.
            // The 20 mm pad clears the nominal 16 mm horn screw pattern.
            translate([-10,-10,0]) cube([20,20,2.6]);
            // Upright board backplate, in XZ plane, lens faces +Y.
            translate([-22,-8.2,2.6]) cube([44,1.2,41]);
            // Two 45-degree gussets stiffen the perpendicular joint and
            // stay outside the pin rows while remaining within plate width.
            for (side=[-1,1])
                translate([side*21,-5.8,2.6])
                    rotate([90,0,0]) linear_extrude(height=2.4)
                        polygon([[0,0],[0,25],[-side*8,0]]);
            // Thin edge ledges support the PCB without standing proud around
            // its GPIO rows. They sit just outside the nominal 27 mm board.
            for (side=[-1,1])
                translate([side*14.0-0.5,-7.0,board_bottom_z+2])
                    cube([1.0,1.2,board_height-4]);
        }
        // Horn cross pattern and center retaining screw.
        for (a=[0,90,180,270]) rotate([0,0,a])
            translate([8,0,-0.1]) cylinder(d=2.0,h=2.8);
        translate([0,0,-0.1]) cylinder(d=2.2,h=2.8);
        // 2 x 8 header-pin holes, flush through the backplate.
        for (x=[-pin_row_spacing/2,pin_row_spacing/2], i=[0:pin_count-1])
            translate([x,-6.9,board_bottom_z+pin_first_from_bottom+i*pin_pitch])
                rotate([90,0,0]) cylinder(d=pin_hole_d,h=1.4);
        // Six larger rounded slots for ventilation and weight reduction.
        for (x=[-8,0,8], z=[15,29])
            hull() {
                translate([x,-7.0,z-1.5]) rotate([90,0,0]) cylinder(d=4.5,h=1.4);
                translate([x,-7.0,z+1.5]) rotate([90,0,0]) cylinder(d=4.5,h=1.4);
            }
    }
}

if (part == 0) servo_cradle();
if (part == 1) camera_plate();
if (part == 2) {
    servo_cradle();
    translate([65,0,0]) camera_plate();
}
