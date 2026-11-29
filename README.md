# Tamagotchi Simulator

A 3D virtual-pet game rendered entirely with raymarching in a GLSL fragment shader and driven by a Qt 6 and C++ application. Care for a bouncing blob pet by pressing buttons to pet, play with, feed, clean, discipline, and put it to bed. Its needs drain constantly, and if you neglect it for too long, it explodes.

![The pet's animation states](animation-states.png)

*The pet's animation states, rendered from the project's raymarching shader: idle, feed, pet, play, clean, sleep, discipline, and death.*

Final project for CS 40: Computer Graphics (Fall 2025), built with two other students (see [My role](#my-role)). It is built on the course's Qt and OpenGL starter code, written by Andrew Danner at Swarthmore College.

## Gameplay

- **Six needs.** Attention, activity, hygiene, hunger, tiredness, and discipline are each tracked by a meter that depletes over time, even after you refill it, which is what creates the constant sense of urgency.
- **Six buttons.** Pet, Play, Clean, Feed, Sleep, and Discipline each refill the matching meter and trigger their own animation.
- **Status messages.** When a meter runs low, a message appears in the corner of the window, such as "Your pet is hungry!" or "Your pet is tired!", telling you which need to meet.
- **Animations.** Cleaning starts a bubble bath of swirling blue and purple spheres, petting makes a heart appear, playing has the pet bounce a ball on its head, feeding brings a piece of cheese that the pet chews, sleeping turns off the lights and closes its eyes, and disciplining makes the pet yell and gradually turn red.
- **Death and restart.** If every need goes unmet, the pet turns blue and explodes into orange and yellow spheres, and a new pet appears with fresh meters.

## Technical highlights

- **Raymarching.** The entire scene, including the pet, props, ground, lighting, and shadows, is rendered per pixel in a fragment shader using signed distance functions for spheres, ellipsoids, a heart, and a piece of cheese. A smooth-minimum function blends the shapes into one soft body, and Phong lighting with shadows shades it.
- **Procedural animation.** The pet's idle bounce and the squish of its ears and body when it lands are driven by time, adapted from Inigo Quilez's "Happy Jumping" raymarching tutorial. The pet bounces by shifting the point passed into every distance function, so all of its parts follow the same curve.
- **Connecting the game logic to the shader.** The game state lives in a C++ `QOpenGLWidget` subclass with a 20 ms timer, and it sends integer uniform flags such as `being_fed`, `sleeping`, `dead`, and animation start times into the shader every frame. The shader checks those flags and plays the matching animation, which lets events in the application drive what you see on screen.
- **Lighting and material changes.** Sleeping dims the light source in the lighting function, while discipline and death fade the pet's color using `smoothstep` and `mix`.
- **Qt interface.** The buttons were added in Qt Designer and connected to slots on the widget, and the status messages appear through a signal to the window.

## Try the shader in your browser

The game itself needs Qt to build, but the shader can run in any browser. [`shadertoy/tamagotchi.glsl`](shadertoy/tamagotchi.glsl) is a version of the project's raymarcher that cycles through every animation on its own. To view it, go to [shadertoy.com/new](https://www.shadertoy.com/new), paste the file's contents into the editor, and press the play button. Near the bottom of the file, you can set `FORCE_STATE` to hold a single animation instead of cycling.

## Tech stack

C++, Qt 6 (OpenGL Widgets), OpenGL 4.1 core profile, GLSL, CMake

## Building and running

You need Qt 6, CMake 3.20 or newer, and OpenGL support.

```bash
mkdir build
cd build
cmake ..
make
./raymarch
```

The build links the `shaders` folder next to the executable, so run the program from the build directory. The **Reload** button in the window reloads the shaders from disk, which is useful when editing them.

## Project structure

| Path | Contents |
| --- | --- |
| `myoglwidget.cpp`, `myoglwidget.h` | Game logic: need meters, timers, status messages, button slots, and uniforms sent to the shader |
| `shaders/fshader.glsl` | The raymarching shader: scene, pet, animations, lighting, and shadows |
| `shaders/vshader.glsl` | Vertex shader for the full-screen quad the scene is drawn on |
| `shaders/fshader_orig.glsl` | The earlier raymarching shader the project started from |
| `shadertoy/tamagotchi.glsl` | Browser-friendly version of the shader that cycles through the animations |
| `mainwindow.*`, `main.cpp` | Qt window and application setup |
| `final_writeup.md` | Full project write-up |
| `references.md` | Sources and references |

## My role

The work on this project was fairly evenly distributed among the three of us. I suggested the Tamagotchi concept and contributed to the creative direction, helped flesh out the character model, sorted out the variables the animations depended on, polished the animations, and wrote the logic for the need meters. I also wrote the entire project write-up.

## Write-up and references

The [full write-up](final_writeup.md) covers the gameplay, implementation, challenges, and changes from our original proposal, and [`references.md`](references.md) lists the sources we used, including the "Happy Jumping" tutorial and The Book of Shaders.

## What we didn't get to

Our original proposal was more ambitious than what we finished. We planned three selectable characters, a playpen the pet could roam around in, and speech bubbles drawn in the window instead of text status messages. We chose to focus on the core gameplay loop and the animations instead.
