# GTA SPPU 2.0

Map-first, mobile-oriented Godot project.

## Version 1.0: campus ground and roads
- Campus grass surface
- First-pass outer campus boundary
- First-pass internal road network
- White map footprints represented as empty reserved plots
- No buildings or gameplay objects yet

## Scale and orientation
- Target: 1 Godot unit = 1 metre.
- North is up on the supplied Pune University Plan.
- Calibration uses the printed 0–400 m scale bar, measured at approximately 255 image pixels: 400 / 255 = 1.5686 m per source-image pixel.
- All features use one shared source-image coordinate system. No campus section is independently stretched.
- The supplied plan is schematic, not a survey drawing. This geometry is a first-pass visual trace and must be checked against current satellite imagery or authoritative campus GIS before it is treated as geographically exact.

## Open in Godot
Open this repository folder in Godot 4.7.x and run `scenes/main.tscn`.

The current scene is a top-down 3D overview prototype. It is not yet player-controlled and has not been runtime-tested in Godot in this workflow.

## Next mapping work
1. Refine the outer boundary against a georeferenced satellite image.
2. Refine road centre-lines and junction connections.
3. Add all visible reserved white footprints from the reference plan.
4. Add terrain collision and a walk/drive test scene.
5. Only then begin building models.

## Version 1.2: first walkable prototype

- Walkable campus ground with collision generated from the campus outline.
- Low-poly third-person player character.
- Touch joystick on the lower-left side of the screen.
- Drag on the right side to rotate the camera.
- On-screen Sprint and Jump buttons.
- Keyboard fallback: WASD / arrow keys, Shift to sprint, Space to jump.
- Character movement is camera-relative.

Controls are a first functional prototype, not yet the final PUBG/BGMI-style HUD editor. Custom button dragging, resizing, opacity, saved layouts, vehicles, and a minimap remain future work.

## Test notes

This project has been updated in GitHub, but it has not been run in a Godot runtime by the assistant. Test on the target Android device. If the player spawns outside the ground, falls through it, or a script error appears, send the full debugger message and screenshot.
