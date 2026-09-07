# Enclosure

3D printing files for the parking sensor's electronics enclosure (dachshund wall-mount, V2).

- `cad/` — editable CAD source files (e.g. `.f3d`, `.step`, `.scad`)
- `stl/` — print-ready `.stl` files, generated from `dachshund_parking_sensor_v2.scad`
- `previews/` — reference renders

## The two parts

It's a clamshell: two halves that meet at a seam 22mm from the wall.

| | file | depth | holds |
|---|---|---|---|
| **Back half** | `dachshund_v2_back_half.stl` | 25mm | 4mm wall panel, all component mounts, all wiring openings, wall screws |
| **Front half** | `dachshund_v2_front_half.stl` | 13mm | the visible face and the two sensor holes — nothing else |

Everything electrical lives in the back half, so the front is a plain cover you
can lift off without disturbing any wiring.

Overall ~233 × 80 × 35mm. All three boards run lengthwise in a single row, each
centred on the body's midline, so the cavity only has to be as tall as the
widest board. Wall mounting is on two flanges on the body — above the back and
below the belly, on the same vertical line near the middle.

![plan view](previews/plan.png)
![back half](previews/back.png)

## Assembly

1. Screw the back half to the wall through the two mounting flanges.
2. Clip the Relay and Nano into their trays; drop the HC-SR04 onto its four corner posts.
3. Wire it up. Each tray wall has a pass-through notch at board level, and there's a
   zip-tie post in each gap to anchor the bundle along the way.
4. Press the front half on. A spigot around the back half's rim locates it, and four
   friction ribs hold it; the step where the front wall returns to full thickness is the
   hard stop that sets how far it closes.

### How the boards are held

- Each board sits on **standoff pads** (1.5mm) so its underside solder joints clear the panel.
- **Retention nibs** overhang the board's top face and clip it down.
- The HC-SR04 rests on four corner posts set at the height where its transducers line up
  with the holes in the front half's face.
- Roughly 9mm of headroom above the tallest board, which is the working space for wiring.

## Printing

Both halves print **face-down with no supports**. That's the whole reason there are no
raised ear/muzzle/collar pieces any more — see the note below.

1. **Fit check first:** `dachshund_v2_fit_test.stl` — a slice of the real back half with the
   HC-SR04 posts, relay tray and Nano tray. Single colour, cheap. Confirms clearances before
   committing filament to the full part.

   ![fit test](previews/fit_test.png)

2. **Back half** — panel flat on the plate, mounts pointing up. Single colour (black).

3. **Front half** — face flat on the plate, opening upward. This is the multi-colour part.

   ![front half](previews/front.png)

## Colours (P2S + AMS)

The ear, muzzle and collar are **not separate parts** — they're colour painted onto the flat
face. With the face printing directly on the plate, the first ~2mm of the print is where those
colours live, and the AMS swaps filament automatically.

1. Load `dachshund_v2_front_half.stl` and orient it face-down.
2. Open the **colour painting** tool.
3. Paint the ear and muzzle white and the collar blue; leave the body black.
4. Slice and print.

If you'd rather not hand-paint, say so — the alternative is to model those regions as separate
meshes set *flush* into the face (exact CAD boundaries, assigned automatically, still flat).

> Any 3MF that Bambu Studio did not write itself will prompt **"invalid config — load geometry
> only"**. That's about a missing Bambu *print profile*, not a broken model; say yes. To get a
> file that never prompts, set the plate up once and use **File → Save Project As**.

## Notes

- **Mounting screws moved out of the case onto flanges.** They used to be four holes
  through the floor of the cavity: you had to reach in past the boards to drive them, the
  heads competed with the boards for space, and every component position had to dodge them.
  On flanges they cost nothing internally, and two screws spread top-to-bottom hold as well
  as four crowded inside.
- **All three boards run the same direction now.** The relay used to be turned 90°, which
  made its tray 55mm tall and forced the torso to r=31 — and the HC-SR04 and Nano zones then
  used barely half that height. Turned back, the tallest tray is 31.3mm, the torso drops to
  r=21, and the body gets much slimmer for the same job.
- **The mounting flanges are centred on the body's real extents**, computed from the tip of
  the scaled nose to the torso's rear cap, rather than at a hardcoded X. That X had been set
  when the case was longer, so pulling the head in left the flanges ~15mm off centre.
- **Both torso hull centres are derived, not hardcoded.** `LEFT_CX` used to be a fixed -58,
  which left ~30mm of empty body between the head and the first board — the head end was
  mostly dead space. It's now placed off the HC-SR04 (the leftmost mount) with enough cavity
  height still available at that X for the board, which took the case from 265mm to 233mm.
- **The paws pointed backwards.** Both feet tapered from a big radius toward a small one in
  the +X direction — i.e. toward the tail — while the dog faces -X. Each is now mirrored
  about its own leg's bottom centre.
- Head, ear and legs are drawn against a torso of r=31 and scaled by `HEAD_S`, so re-tuning
  `TORSO_R` doesn't require redrawing them by hand. `HEAD_S` isn't simply `TORSO_R/31`: the
  body also got longer, and at that exact ratio the head read as a sausage end rather than a
  dog and left too little material around the 16mm button hole.
- **The raised cosmetics were the reason nothing printed flat.** The ear/muzzle/collar used to
  stand 2mm proud of the face. Printed face-down that made the first layer three small islands
  with the entire dog-shaped face starting 2mm up in mid-air; printed face-up, the face became a
  roof bridging the whole cavity. Deleting them makes the face a single flat first layer.
- **Assembly is checked geometrically, not by eye.** The build runs `intersection()` between the
  two halves, between the spigot and the front half's recess, between every pair of components,
  and between the mounts and the seam plane — all must come back empty except the four friction
  ribs, whose 0.1mm interference is deliberate. That has caught, in order: a back plate 1.55mm
  too large to fit the shell it went into; trays sized 2mm narrower than their own boards while
  growing 2mm past their footprint; Nano rails overhanging into the curved rear; and HC-SR04
  lips poking through the seam.
- **Board retention used to retain nothing** — the nibs sat on top of the rails pointing
  outward, overhanging nothing, and the HC-SR04's "tower" had no ledge at any height, so the
  board would have dropped to the panel ~14mm short of its holes.
- Small features are welded `WELD` into their parent rather than meeting on a bare coincident
  face; a whole tray's worth of exact face-to-face contacts at one Z was enough to make CGAL
  silently emit a disconnected mesh. The joint spigot hit the same class of bug — as a
  free-floating ring just inside the wall it touched nothing and printed as a loose loop.
- All parts verified as single connected solids (`Volumes: 2` in OpenSCAD's CGAL stats — one
  solid plus the surrounding exterior) before export.
