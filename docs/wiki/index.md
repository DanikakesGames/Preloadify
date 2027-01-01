# Preloadify: Fewer Hitches in Your Godot Game

**Stop your game from stuttering the first time an explosion goes off.**

The first time Godot draws something new, it often has to build a shader for it, and your game freezes for a moment
while it does. Preloadify draws everything once behind your loading screen instead, where nobody minds the wait. Make a
list, drop your files and folders on it, and run it with one line of code.

[Download Preloadify](https://github.com/DanikakesGames/Preloadify/archive/refs/heads/main.zip){ .md-button .md-button--primary } [Contribute](https://github.com/DanikakesGames/Preloadify){ .md-button } [More plugins](https://danikakes.dev/){ .md-button }

Preloadify is free and open source under the MIT Licence.

![The demo: six 2D and 3D effects, all ready before they first appear](assets/demo.png)

<div class="grid cards" markdown>

- **[Installation](getting-started/installation.md)**: add Preloadify to your project.
- **[Your first steps](getting-started/first-steps.md)**: from an empty list to a working loading screen.
- **[Choosing what to preload](guides/choosing.md)**: what's worth adding, and what isn't.
- **[Troubleshooting](reference/troubleshooting.md)**: when something doesn't work as expected.

</div>

## What you get

- One list for everything you want ready
- Scenes, materials, shaders, particles, meshes, fonts, textures, sounds or a whole folder
- 2D and 3D
- Scan Project finds the effects worth adding for you
- A ready-made loading screen that opens your next scene and fades out
- A progress signal for your own loading screen
- Covers highlights, fades and your game's own environment too
- Can keep just the shaders of big scenes, to save memory
- Your scripts don't run while it preloads, unless you want them to
- A demo you can play with and without it

## What it can't do

It won't catch every hitch. If your game makes a new look on the fly, or the player changes their graphics settings,
Godot may still need to build something new. [Matching your game's look](guides/looks.md) shows how to catch as much as
you can.

## Requirements

- Godot 4.4 or newer
- Any renderer: Forward+, Mobile or Compatibility

## More from Danikakes

Preloadify, UE2GD, GoDNA and the rest of my Godot plugins are all on [danikakes.dev](https://danikakes.dev/). My Unreal
tools are on [Fab](https://www.fab.com/sellers/Danikakes).

[Visit danikakes.dev](https://danikakes.dev/){ .md-button } [Danikakes on Fab](https://www.fab.com/sellers/Danikakes){ .md-button }
