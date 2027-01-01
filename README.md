# Preloadify

Stops your Godot game from stuttering the first time an explosion goes off.

The first time Godot draws something new, it often has to build a shader for it, and your game freezes for a moment
while it does. Preloadify draws everything once behind your loading screen instead, where nobody minds the wait.

**[Read the docs](https://preloadify.danikakes.dev/)**

- Works with scenes, materials, shaders, particles, meshes, fonts, textures, sounds, or a whole folder at once
- 2D and 3D
- Comes with a loading screen, or you can use your own
- Scan Project finds the effects worth adding for you
- Godot 4.4 and newer, on Forward+, Mobile and Compatibility

## Getting started

1. [Download it](https://github.com/DanikakesGames/Preloadify/archive/refs/heads/main.zip), copy `addons/preloadify` into your project, and turn it on in Project Settings > Plugins
2. Make a new `PreloadList` resource in the FileSystem dock
3. Select it and press **Scan Project**, or drop your own files and folders on it

Then run it from your loading screen:

```gdscript
await Preloadify.run(preload("res://preload_list.tres"))
```

If you don't have a loading screen yet, make a scene that inherits `addons/preloadify/preload_screen.tscn`, pick your
list and the scene to open next, and set it as your main scene.

If you want a progress bar:

```gdscript
var job := Preloadify.start(preload("res://preload_list.tres"))
job.progressed.connect(func(ratio: float, asset: String): bar.value = ratio)
await job.finished
```

## Will it fix every stutter?

No, but it gets most of the shader ones. If your game makes a new look on the fly, or the player changes their graphics
settings, Godot may still need to build something new. You can run the list again after a settings change.

## Try the demo

Get the demo zip from the [latest release](https://github.com/DanikakesGames/Preloadify/releases/latest), unzip it, open it in Godot
and press play. You can start it with or without preloading and see the difference.

## License

MIT, so use it in whatever you like.
