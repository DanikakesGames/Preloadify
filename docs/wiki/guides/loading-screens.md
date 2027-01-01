# Loading screens

Preloadify comes with a simple loading screen, or you can hook up your own.

## The ready-made screen

Make a scene that inherits `addons/preloadify/preload_screen.tscn` and restyle it however you like. It has these
settings:

| Setting | What it does |
|---|---|
| **List** | What to preload |
| **Next Scene** | The scene to open afterwards. Leave it empty to stay where you are |
| **Message** | The text above the bar |
| **Show Asset Names** | Shows which asset it's on |
| **Shortest Time** | The shortest time the screen stays up, in seconds |
| **Fade Time** | How long the fade out takes |

You can also show it in the middle of your game, like between levels. Add it from code and wait for `done`:

```gdscript
var screen: PreloadScreen = preload("res://ui/level_loading.tscn").instantiate()
add_child(screen)
await screen.done
```

## Watch it preload

Turn on **Debug View** in the screen's **Debug** group to see each asset up close as it's drawn, next to a list of how
many shaders each one built. The same list is printed to the Output panel, so you can read it afterwards.

![The debug view, showing an effect and how many shaders each asset built](../assets/debug-view.png)

It's handy for checking that everything shows up the way it does in your game, and for finding rows that build nothing
and could come off the list. Assets that share a shader only count it once, for whichever comes first.

**Debug Seconds** is how long each thing stays in view. The debug view makes loading slower, so exported release builds
ignore it. The Compatibility renderer doesn't count shaders, so there you'll always see 0.

## Your own screen

One line is enough if you don't need a progress bar:

```gdscript
await Preloadify.run(preload("res://preload_list.tres"))
```

If you do:

```gdscript
var job := Preloadify.start(preload("res://preload_list.tres"))
job.progressed.connect(func(ratio: float, asset: String): bar.value = ratio)
await job.finished
```

!!! tip "Let your screen appear first"
    Preloadify gets to work straight away, so give your screen a frame to show up first with
    `await RenderingServer.frame_post_draw`.

Your loading screen can still freeze for short moments while shaders are being built. You'd notice that on a spinner,
but not really on a bar.

## Smoother or faster

In the list's **Speed** group, **Batch Size** is how many things it draws at once. Lower it for a smoother bar, or
raise it to finish sooner.
