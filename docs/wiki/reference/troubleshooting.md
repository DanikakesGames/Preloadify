# Troubleshooting

## There's still a hitch when something appears

It probably looked a little different from what was preloaded. Check these in order:

1. It's on the list, and its row is turned on.
2. If a script makes its look, turn on **Run Scripts** or use a `PreloadPrepare`.
3. If it gets a highlight or fades, turn on **Overlays** or **See-through** in its row's menu.
4. The list's **Environment** is the one your game uses.

[Check what's left](../guides/looks.md#check-whats-left) shows how to find shaders that are built in the middle of play.
It might not be a shader at all. A slow script, or loading a big file during play, can freeze the game too.

## I don't see a difference

You've probably played your game already, so its shaders are saved on your computer. To see what a new player gets,
close the game and delete the `shader_cache` and `vulkan` folders in its user
data folder (**Project > Open User Data Folder**). Your graphics driver keeps its own copies as well, so
it might still be a bit smoother than the real thing.

## The loading screen freezes for a moment

That's normal, it's building your shaders. If it bothers you, lower **Batch Size** in the list's **Speed** group.

## An asset can't be loaded

`failed` on the `PreloadJob` has the files that didn't load. They've usually been moved or deleted, so remove the row
and add the file again.

## It uses too much memory

Turn off **Keep Loaded** for big scenes, or call `Preloadify.release("res://big_scene.tscn")` when you're done with one.

## The list has no Add Assets or Scan Project buttons

Enable **Preloadify** in **Project > Project Settings > Plugins**.

## Still stuck?

Come ask on the [Discord server](https://discord.gg/vKyVXppN75). Tell me your Godot version and what you've tried.
