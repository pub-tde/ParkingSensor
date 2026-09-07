
$fn=72;

part = "shell";

// Exact user measurements (mm)
RELAY_L=50; RELAY_W=26; RELAY_H=17;
NANO_L=44.05; NANO_W=18.42; NANO_H=18.4;
HC_L=45.08; HC_W=25.84; HC_H=14.87;
BUTTON_D=16;

DEPTH=35;
WALL=2.0;    // shell is only a cover now - all load is on the back plate, so it can be thin
BACK_T=4.0;  // back plate carries the wall screws AND every component mount, so it's the thick one
FIT=0.65;

// ---- Board mounting / wiring ----
// Every mount is welded WELD mm into the back plate (genuine volumetric
// overlap, not just a coincident face) so it's fused to the plate by
// construction. An exact face-to-face touch (z0 == BACK_T, no overlap)
// turned out to be numerically fragile: one wall merges fine alone, but a
// whole tray's worth of coincident faces at the same z tripped up CGAL's
// boolean engine and silently produced a disconnected mesh.
WELD=0.3;
// ---- Clamshell joint ----
// The case is two halves that meet at JOINT_Z, rather than a thin plate with
// a deep cover over it. Both halves then print face-down on a full-size flat
// first layer with no supports and nothing bridging open air.
//
// JOINT_Z is 22 rather than a true half of DEPTH because every mount has to
// live below it. The tallest is the HC-SR04 corner posts *including* their
// locating lips, which reach HC_SHELF_Z+PCB_T+1 = 21.03 - at 20 the lips
// poked through the seam into the front half. Nothing solid crosses it now;
// the sensor's cans do, but they hang in open space inside the case.
JOINT_Z=22;
TONGUE_H=3.0;    // spigot on the back half that locates the front half
TONGUE_T=1.0;    // its thickness
TONGUE_CLR=0.2;  // gap between the spigot and the front half's inner wall
PCB_T=1.6;          // typical PCB thickness
RAIL_T=2.0;         // thickness of a tray's rails/end walls (defined up here because
                    // the layout constants below size the gaps around it)
STANDOFF=1.5;       // lifts each board off the plate so underside solder joints/pins clear it
NIB_OVER=0.8;       // how far a retention nib overhangs INWARD over the board's top face
RAIL_H=STANDOFF+PCB_T+1.6;
NIB_Z=STANDOFF+PCB_T;   // nib sits right at the board's top face, so it clips the board down
WIRE_NOTCH_W=7;     // wire pass-throughs cut in the tray walls, so bundles exit at board
                    // level instead of having to climb over the wall

// HC-SR04 sits on posts high enough that its transducer cans reach the
// holes in the shell's front wall. Can height above the PCB = HC_H-PCB_T.
HC_SHELF_Z = DEPTH - WALL - (HC_H-PCB_T) - PCB_T;

// Wall-mount screw holes (back plate), sized for #6-#7 wood screws.
// Diameters trimmed down (was 4.5/8.5) so a hole fits inside GAP with a
// little margin instead of needing a wider gap between components.
SCREW_CLR_D=4.0;
SCREW_HEAD_D=7.0;
SCREW_CSK_DEPTH=1.3;

// ---- Back-plate component layout ----
// HC-SR04, the relay, and the Nano all used to be laid out with
// overlapping footprints (verified: HC-SR04's tower cut straight through
// the relay board's space, and the relay/Nano boards overlapped each
// other by ~7x9mm) - fine when mounts lived on the shell's thin walls
// and nothing had real volume to collide with, but now that they're
// solid trays on the back plate, overlapping footprints means the parts
// physically occupy the same space. Laid out fresh here, left to right,
// each with real clearance, and the torso lengthened/heightened to fit:
GAP = 8;  // clear space between component zones, for wire runs and tie posts
// Torso radius is driven by the tallest tray that has to fit the cavity
// (2*TORSO_R - 2*WALL). With all three boards running lengthwise the tallest
// is the relay at 27.3 + a rail each side = 31.3, so the body can be far
// slimmer than it was: rotating the relay made it 55.3 tall and forced r=31,
// while the HC-SR04 and Nano zones then used barely half that height.
TORSO_R = 21;

// Head, ear and legs are drawn against a torso of r=31, so they get scaled to
// suit the current one. Not a straight TORSO_R/31 though: the body also got
// longer, and at that ratio (0.68) the head looked like a sausage end rather
// than a dog, and left too little material around the 16mm button hole.
HEAD_S = 0.85;

// All three boards run lengthwise in one row, each centred on the body's
// midline, so the cavity only has to be as tall as the widest single board.
// X positions are BOARD-pocket edges; each tray also occupies RAIL_T beyond
// them on every side, so the gaps add RAIL_T on each facing side.
MID_Y = 42;
HC_X0 = -HC_L/2-FIT; HC_X1 = HC_L/2+FIT;   // -23.19 .. 23.19
HC_Y0 = MID_Y - (HC_W+2*FIT)/2;

RELAY_BL = RELAY_L+2*FIT;   // 51.3 along X
RELAY_BW = RELAY_W+2*FIT;   // 27.3 along Y
RELAY_X0 = HC_X1 + GAP + RAIL_T;
RELAY_X1 = RELAY_X0 + RELAY_BL;
RELAY_Y0 = MID_Y - RELAY_BW/2;

// Nano keeps its open/USB-C end toward +X at the butt.
NANO_LEN = NANO_L+2*FIT;
NANO_BW  = NANO_W+2*FIT;
NANO_X0 = RELAY_X1 + RAIL_T + GAP + RAIL_T;
NANO_X1 = NANO_X0 + NANO_LEN;
NANO_Y0 = MID_Y - NANO_BW/2;

// Torso right circle center, chosen so the hull clears the END of the Nano
// tray - which is NANO_X1 plus a rail - not just the board edge. The old
// +3 margin measured to the board and left the tray's rails poking out
// through the back of the shell.
RIGHT_CX = NANO_X1 + RAIL_T + WALL + 5 - TORSO_R;

// Torso LEFT circle centre. Used to sit at a hardcoded -58, which left ~30mm
// of empty body between the head and the first board - the head end was mostly
// dead space. It only has to clear the HC-SR04, which is the leftmost mount,
// with enough cavity height left at that X for the board to sit in.
LEFT_CX = HC_X0 - 2;

// Cable/USB-C cutouts sit just past the Nano tray's
// open end, same relative offset as the original design.
CUTOUT_X = NANO_X1 + 2;

// Wall mounting moved OUT of the case onto two flanges on the body, one above
// the back and one below the belly, on the same vertical line near the middle
// of the body. Previously the four screws were inside the cavity: you had to
// reach in past the boards to drive them, their heads competed with the boards
// for space, and every component position had to dodge them. Outside, they
// cost nothing internally and the case can be tighter.
// Flange X is derived from the body's real extents rather than guessed, so it
// stays centred when the layout moves. The left end is the tip of the scaled
// nose; the right is the torso's rear cap (which reaches further than the rear
// foot does). It was a hardcoded 20, which stopped being the middle as soon as
// the head was pulled in toward the boards.
BODY_X0 = LEFT_CX - HEAD_S*(58+8.5);   // nose circle centre, less its radius
BODY_X1 = RIGHT_CX + TORSO_R;
TAB_X = (BODY_X0+BODY_X1)/2;
TAB_OUT = 8;                      // how far each flange reaches past the body
TAB_TOP_Y = MID_Y + TORSO_R + TAB_OUT;
TAB_BOT_Y = MID_Y - TORSO_R - TAB_OUT;
SCREW_POS=[ [TAB_X,TAB_TOP_Y], [TAB_X,TAB_BOT_Y] ];

module mount_tabs(){
    for(y=[TAB_TOP_Y,TAB_BOT_Y])
        linear_extrude(height=BACK_T)
            hull(){
                // inner circle sits inside the body so the flange merges with it
                translate([TAB_X, MID_Y + (y>MID_Y? TORSO_R-5 : -(TORSO_R-5))]) circle(r=8);
                translate([TAB_X, y]) circle(r=6.5);
            }
}

// Side-profile dachshund. X nose->butt, Y feet->back, Z wall->sensor-facing side.
// Head, ear and legs are drawn at their original size and then scaled by
// HEAD_S about the torso circle they hang off, so they stay in proportion
// automatically when TORSO_R changes instead of needing to be re-tuned by
// hand. Without it, shrinking the torso to r=21 would have left a head with
// a neck of r=20 - a head as big as the body.
module dog2d(){
    union(){
        hull(){
            translate([LEFT_CX,MID_Y]) circle(r=TORSO_R);
            translate([RIGHT_CX,MID_Y]) circle(r=TORSO_R);
        }
        // head, muzzle, ear and front leg, scaled about the front hull circle
        translate([LEFT_CX,MID_Y]) scale(HEAD_S) translate([58,-42]){
            hull(){
                translate([-66,50]) circle(r=18);
                translate([-92,57]) circle(r=20);
            }
            hull(){
                translate([-101,54]) circle(r=13);
                translate([-116,51]) circle(r=8.5);
            }
            hull(){translate([-84,59])circle(r=9); translate([-75,36])circle(r=10);}
            polygon([[-74,39],[-55,35],[-52,-5],[-65,-5],[-69,25]]);
            // Paw mirrored about the leg's bottom centre (x=-58.5). It used to
            // taper from r6 at -62 to r5 at -49, i.e. toward the tail - the
            // dog faces -X, so both paws pointed backwards.
            hull(){translate([-55,-4])circle(r=6); translate([-68,-4])circle(r=5);}
        }
        // rear leg, scaled about the rear hull circle
        translate([RIGHT_CX,MID_Y]) scale(HEAD_S) translate([-58,-42]){
            polygon([[47,35],[64,32],[69,-5],[56,-5],[52,20]]);
            // likewise mirrored about this leg's bottom centre (x=62.5)
            hull(){translate([67,-4])circle(r=6); translate([55,-4])circle(r=5);}
        }
    }
}

// Full-depth solid body. Unused by the two halves, which each extrude their
// own slice, but kept as the reference for the assembled outside shape.
module outer(){
    linear_extrude(height=DEPTH) dog2d();
}

// Every opening that carries a wire or a control lives in the BACK half, so
// all the wiring stays on the side that holds all the boards. Z centres are
// chosen so each cut sits fully below JOINT_Z instead of straddling the seam
// (the button in particular is 16mm across and cannot span the joint).
module back_half_cuts(){
    // Button through the top of the head. Its X/Y ride the same scaling as
    // the head itself so it stays on the head's top edge at any TORSO_R.
    translate([LEFT_CX + HEAD_S*(-88+58), MID_Y + HEAD_S*(72-42), 11])
        rotate([90,0,0])
            cylinder(h=12,d=BUTTON_D+0.5,center=true);

    // Nano USB-C power opening at butt. Nano is mounted lengthwise,
    // USB-C end toward +X so cable plugs directly into the onboard port.
    translate([CUTOUT_X,MID_Y-2,10])
        cube([18,15,15],center=true);

    // Separate tail cable exit for the relay's switched USB-A pigtail
    translate([CUTOUT_X,MID_Y+11,12])
        rotate([0,90,0]) cylinder(h=18,d=7.5,center=true);
}

// A drop-in board tray. The board rests on STANDOFF pads (not flat on the
// plate, so its underside solder joints clear), is corralled by side rails
// and end walls, and is clipped down by nibs that overhang its top face.
//
// The previous version's "nibs" sat at y=-0.2..2.2 against a rail occupying
// y=0..2 - i.e. straddling the rail and poking OUTWARD, away from the board.
// They overhung nothing and retained nothing; a board would have just lifted
// straight out. These overhang inward over the board instead.
//
// Each end wall can carry a wire pass-through notch so a bundle leaves the
// tray at board level rather than climbing over the wall.
// `origin` is the corner of the BOARD POCKET and `board` is the board's own
// size (clearance already included). Rails sit OUTSIDE that, so the tray's
// real footprint is board + RAIL_T on all four sides.
//
// The old signature conflated the two: it took a `size` and then ran the
// pocket from y=2 to y=W+FIT, making the usable pocket 2mm *narrower* than
// the board it was named after (a 26mm relay got a 25.95mm slot) while the
// tray silently grew 2mm past its nominal footprint - which is how the relay
// tray ended up wider than the shell cavity it had to live in.
module rail_tray(origin=[0,0,0], board=[50,25], open_right=false,
                 notch_left=true, notch_right=true){
    x0=origin[0]; y0=origin[1]; z0=origin[2];
    BL=board[0]; BW=board[1];
    translate([x0,y0,z0]) difference(){
        union(){
            // Side rails and end walls, all outside the board pocket. On an
            // open end the rails stop level with the board instead of running
            // RAIL_T past it - there's no end wall to meet out there, and the
            // overhang is what used to clip the shell's curved rear.
            railL = RAIL_T + BL + (open_right? 0 : RAIL_T);
            translate([-RAIL_T,-RAIL_T,0]) cube([railL,RAIL_T,RAIL_H]);
            translate([-RAIL_T,BW,0])      cube([railL,RAIL_T,RAIL_H]);
            translate([-RAIL_T,-RAIL_T,0]) cube([RAIL_T,BW+2*RAIL_T,RAIL_H]);
            if(!open_right)
                translate([BL,-RAIL_T,0])  cube([RAIL_T,BW+2*RAIL_T,RAIL_H]);

            // standoff pads the board actually rests on
            for(xx=[1,BL-5]) for(yy=[0,BW-2])
                translate([xx,yy,0]) cube([4,2,STANDOFF]);

            // Retention nibs, overhanging inward across the board's top face.
            // Each reaches WELD back into its rail so it shares real volume
            // with it rather than meeting it on a bare coincident face.
            for(xx=[3,BL-7]){
                translate([xx,-WELD,NIB_Z]) cube([4,NIB_OVER+WELD,1.4]);
                translate([xx,BW-NIB_OVER,NIB_Z]) cube([4,NIB_OVER+WELD,1.4]);
            }
        }
        // wire pass-throughs in the end walls, cut down to the board surface
        if(notch_left)
            translate([-RAIL_T-1,BW/2-WIRE_NOTCH_W/2,STANDOFF])
                cube([RAIL_T+2,WIRE_NOTCH_W,RAIL_H]);
        if(notch_right && !open_right)
            translate([BL-1,BW/2-WIRE_NOTCH_W/2,STANDOFF])
                cube([RAIL_T+2,WIRE_NOTCH_W,RAIL_H]);
    }
}

// Zip-tie / wire-bundle anchor: a small post with a slot through it.
// The slot's roof is a 2.5mm bridge, which prints fine unsupported.
module tie_post(x,y){
    translate([x,y,BACK_T-WELD]) difference(){
        translate([-3,-2,0]) cube([6,4,8]);
        translate([-4,-1.25,3]) cube([8,2.5,3]);
    }
}

// All component mounts live on the BACK PLATE, not the shell.
module mounts(){
    // HC-SR04 sits on four corner posts, not in a tower. The old version was
    // four bare walls with no ledge anywhere - the board had nothing to rest
    // on, so it would have dropped to the plate and left its transducers
    // ~14mm short of the holes in the shell's front wall. Here the post tops
    // ARE the shelf, set so the cans line up with those holes, and a lip on
    // each post's two outer faces locates the board in X and Y. Nothing
    // clamps it from above because the shell does that job: the cans seat
    // into the front-wall holes once the cover goes on. Open on all four
    // sides, so the sensor's wires run straight out to the Nano.
    hc_bw = HC_L+2*FIT; hc_bh = HC_W+2*FIT;
    post_h = HC_SHELF_Z-(BACK_T-WELD);
    for(i=[0,1]) for(j=[0,1])
        translate([HC_X0+i*(hc_bw-6), HC_Y0+j*(hc_bh-6), BACK_T-WELD]){
            cube([6,6,post_h]);
            // corner lip, on the two faces pointing away from the board.
            // Starts WELD below the post top so it shares volume with the post.
            translate([i? 4.5:0, 0, post_h-WELD]) cube([1.5,6,PCB_T+1+WELD]);
            translate([0, j? 4.5:0, post_h-WELD]) cube([6,1.5,PCB_T+1+WELD]);
        }

    // Relay tray, lengthwise like the others. Notched both ends: sensor wires
    // come in from -X, control/output wires leave +X.
    rail_tray(origin=[RELAY_X0,RELAY_Y0,BACK_T-WELD], board=[RELAY_BL, RELAY_BW]);

    // Nano tray at the BUTT. Open on +X end so onboard USB-C is unobstructed.
    // Board long axis along X, connector toward +X. Notched on -X so the
    // relay/sensor bundle lands on the header pins without crossing a wall.
    rail_tray(origin=[NANO_X0,NANO_Y0,BACK_T-WELD], board=[NANO_LEN, NANO_BW], open_right=true);

    // Wire anchors, centred in the two clear gaps. Centred on the midline now
    // that the body is slimmer - at the old y=56 a post ran straight into the
    // relay tray's top rail. The gaps are the full height of the cavity, so
    // this is the one place a post costs nothing.
    tie_post((HC_X1 + RELAY_X0-RAIL_T)/2, MID_Y);
    tie_post((RELAY_X1+RAIL_T + NANO_X0-RAIL_T)/2, MID_Y);
}

// Straight screw-clearance hole with a countersink on the interior-facing
// (top, z=BACK_T) side, so a flat-head screw sits flush inside the case.
// The wall-facing (z=0) side is a plain through-hole.
module screw_hole(){
    union(){
        translate([0,0,-0.5]) cylinder(h=BACK_T+1, d=SCREW_CLR_D);
        translate([0,0,BACK_T-SCREW_CSK_DEPTH])
            cylinder(h=SCREW_CSK_DEPTH+0.5, d1=SCREW_CLR_D, d2=SCREW_HEAD_D);
    }
}

// BACK HALF: solid BACK_T panel against the wall, walls up to JOINT_Z, every
// component mount, and a spigot that locates the front half. Prints panel-down
// on a full-size flat first layer; the mounts point up into open air.
module back_half(){
    union(){
        difference(){
            union(){
                linear_extrude(height=JOINT_Z) dog2d();
                mount_tabs();   // flanges are BACK_T thick and sit outside the walls
            }
            // cavity above the back panel
            translate([0,0,BACK_T])
                linear_extrude(height=JOINT_Z) offset(delta=-WALL) dog2d();
            for(p=SCREW_POS) translate([p[0],p[1],0]) screw_hole();
            back_half_cuts();
        }
        // Locating spigot: the INNER HALF of the wall carried on past the
        // seam, so it stands on the wall's own top face and is part of it.
        // (Made as a free-floating ring just inside the wall it never
        // touched anything - it printed as a loose loop of plastic.)
        translate([0,0,JOINT_Z-WELD])
            linear_extrude(height=TONGUE_H+WELD)
                difference(){
                    offset(delta=-(WALL-TONGUE_T)) dog2d();
                    offset(delta=-WALL) dog2d();
                }
        joint_ribs();
        mounts();
    }
}

// Retention: short friction ribs on the spigot's outer face, standing 0.1mm
// proud of the recess they slide into, so the halves press together and stay
// put. Built as a ring clipped to a few boxes and overlapping the spigot, so
// each rib is attached by construction. Sanding a rib is an easy fix if the
// fit comes out tight; adding a positive detent is easy once the real fit is
// known from a test print.
// Placed at X ranges where no mount reaches the wall. Not over the relay:
// rotated, it spans nearly the full torso height, so anything on the wall in
// its X range collides with its rails at both the top and bottom edge.
SNAP_SEG=[[0,15],[0,69],[90,15],[90,69]];
module joint_ribs(){
    intersection(){
        translate([0,0,JOINT_Z+0.5])
            linear_extrude(height=TONGUE_H-1)
                difference(){
                    offset(delta=-(WALL-TONGUE_T-0.3)) dog2d();
                    offset(delta=-(WALL-TONGUE_T+0.2)) dog2d();
                }
        union(){ for(p=SNAP_SEG) translate([p[0],p[1],0]) cube([14,14,60],center=true); }
    }
}

// FRONT HALF: the visible face plus walls back down to the seam. Nothing is
// raised off the face, so it prints face-down on a full flat first layer -
// no supports, and no material starting in mid-air.
module front_half(){
    difference(){
        translate([0,0,JOINT_Z])
            linear_extrude(height=DEPTH-JOINT_Z) dog2d();
        // cavity, open at the seam and stopping under the face
        translate([0,0,JOINT_Z-1])
            linear_extrude(height=DEPTH-WALL-JOINT_Z+1) offset(delta=-WALL) dog2d();
        // Recess for the back half's spigot: over the joint band this wall
        // thins to its outer half, and the step where it returns to full
        // thickness is the hard stop that sets how far the halves close.
        translate([0,0,JOINT_Z-1])
            linear_extrude(height=TONGUE_H+1+0.3)
                offset(delta=-(WALL-TONGUE_T-TONGUE_CLR)) dog2d();
        // HC-SR04 transducers look out through the face
        for(x=[-18,18])
            translate([x,44,DEPTH-2]) cylinder(h=5,d=17.3);
    }
}

// First-print fit-check: a slice of the REAL back half spanning the HC-SR04
// posts, relay tray and Nano tray, so it's a true sample of the actual fit
// rather than a re-derived approximation.
// Built from the plate + mounts rather than the whole back half: the walls
// and the joint spigot aren't part of what this is checking, and clipping
// through that thin ring left a non-manifold edge in the exported mesh.
module fit_test(){
    intersection(){
        union(){
            difference(){
                linear_extrude(height=BACK_T) dog2d();
                for(p=SCREW_POS) translate([p[0],p[1],0]) screw_hole();
            }
            mounts();
        }
        translate([HC_X0-3,13,-1]) cube([(NANO_X1+3)-(HC_X0-3),56,JOINT_Z+2]);
    }
}

// First-print fit-check: an intersection of the REAL back plate (mounts
// included) with a box spanning the HC-SR04 tower, relay tray, and Nano
// tray, so it's a true sample of the actual fit (not a re-derived
// approximation) before committing filament to the full dog. Since the
// three mounts are now spread out (with real clearance between them,
// instead of overlapping) this strip is longer than before, but it's
// still just the bare mounting strip - no head/nose/leg/cosmetic detail -
// The ear / muzzle / collar are no longer geometry at all. They used to be
// separate 2mm-proud overlays, which is exactly what stopped the face from
// lying flat on the print bed: face-down, the first layer was just those
// three small islands and the whole dog-shaped face then started 2mm up in
// mid-air. They're colour now, painted on the flat face in the slicer.

if(part=="front") front_half();
else if(part=="back") back_half();
else if(part=="fit_test") fit_test();
