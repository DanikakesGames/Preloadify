# Scripting API

## Preloadify

| Function | What it does |
|---|---|
| `run(list)` | Preloads the list. Use it with `await` |
| `start(list, extra_paths := PackedStringArray())` | Starts preloading and returns a `PreloadJob`. `extra_paths` are files to load along with the list |
| `is_loaded(path)` | Whether an asset is being kept in memory |
| `release(path)` | Lets go of one asset. Its shaders stay built |
| `release_all()` | Lets go of everything, shaders too |

## PreloadJob

Returned by `start()`. It frees itself when it's done.

| Member | What it is |
|---|---|
| `progressed(ratio, asset)` | Signal. `ratio` goes from 0 to 1, `asset` is the file it's on |
| `finished` | Signal. Everything is ready |
| `failed` | The files that couldn't be loaded |
| `debug` | Draws one thing at a time, up close. Set it right after `start()` |
| `debug_seconds` | How long each thing stays in view when `debug` is on |
| `drawing(asset)` | Signal. Sent before each thing is drawn when `debug` is on |
| `get_picture()` | A texture of what's being drawn |

## PreloadList

| Member | Default | What it is |
|---|---|---|
| `entries` | empty | The `PreloadEntry` rows |
| `overlays`, `overrides` | empty | Materials your game draws over or in place of a mesh's own |
| `environment` | none | The environment your game uses |
| `lights_2d` | `true` | Also draws 2D things under a light |
| `clear_background` | `false` | Also draws 3D things in a view with a clear background |
| `clear_background_msaa` | disabled | The smoothing used in that view |
| `batch_size` | `8` | How many things are drawn at once, 1 to 64 |
| `frames` | `3` | How many frames each batch is drawn for, 2 to 10 |
| `add(path, keep)` | | Adds an asset or a folder and returns its `PreloadEntry` |

A list can be made in code too:

```gdscript
var list := PreloadList.new()
list.add("res://effects/")
list.add("res://levels/castle.tscn", PreloadEntry.Keep.SHADERS_ONLY)
await Preloadify.run(list)
```

## PreloadEntry

| Member | Default | What it is |
|---|---|---|
| `asset` | | A `res://` path, a `uid://`, or a folder ending in `/` |
| `keep` | `LOADED` | `LOADED` or `SHADERS_ONLY` |
| `enabled` | `true` | Off, the row is skipped |
| `with_overlays` | `false` | Also draws it with the list's overlays and overrides |
| `see_through` | `false` | Also draws its 3D meshes see-through |
| `run_scripts` | `false` | Leaves the scene's scripts on |
| `prepare` | none | A `PreloadPrepare` that changes the scene first |

## PreloadPrepare

Extend it and write `_prepare(root: Node)`. It's called before the scene is added to the tree. See
[Choosing what to preload](../guides/choosing.md#scenes-that-build-their-look-in-code).

## PreloadScreen

The ready-made screen's root. Its settings are in [Loading screens](../guides/loading-screens.md). The `done` signal is
sent after it has faded out.
