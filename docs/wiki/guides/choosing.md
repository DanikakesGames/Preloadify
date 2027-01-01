# Choosing what to preload

You don't need to add your whole game. Go for the things that show up in the middle of play, since anything that's on
screen from the start gets drawn while the level loads anyway.

## Worth adding

- Particle effects: explosions, sparks, pickups, footsteps
- Scenes that appear while playing: enemies, projectiles, items, pop-ups
- Materials and shaders that are swapped in by code
- Big sounds and textures that would take a moment to load

## Let Scan Project find them

**Scan Project** looks through your project for particle effects, shaders, materials, scenes with their own materials,
and imported models. The models start unticked, because most games have a lot of them and they're usually in your levels
already. It skips `addons/` and anything you've already added.

![Scan Project](../assets/scan-project.png)

## Folders

Add a folder and you get everything in it, including files you put there later. Scripts are skipped.

## Keep it loaded, or only its shaders

Everything stays in memory by default, so it's ready the moment you need it. That's a waste for something big like a
level that you'll load again anyway. Open the menu on its row and turn off **Keep Loaded**, and only its shaders are
kept.

## Options for each row

| Option | What it does |
|---|---|
| **Keep Loaded** | Keeps the asset in memory. Off, only its shaders stay |
| **Overlays** | Also draws it with the list's overlay and override materials |
| **See-through** | Also draws its 3D meshes faded, for things that fade in or out |
| **Run Scripts** | Leaves the scene's scripts on while it's drawn |

## Scenes that build their look in code

A scene's scripts don't run while it's preloaded, so you won't hear sounds or get enemies spawning behind your loading
screen. If one of those scripts sets up how the scene looks, like adding a material in `_ready()`, you can either:

- Turn on **Run Scripts** for that row, or
- Write a `PreloadPrepare` that makes the same change, and set it as **Prepare** in the row's **All Settings**.

```gdscript
@tool
class_name PrepareEnemy
extends PreloadPrepare

const GLOW := preload("res://enemies/glow.tres")

func _prepare(root: Node) -> void:
	root.get_node("Body").material_overlay = GLOW
```

Try **Run Scripts** first. If the script needs the rest of your game to be running, use a `PreloadPrepare`.
