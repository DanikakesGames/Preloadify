# Matching your game's look

The same material can need a different shader depending on your lighting, environment and graphics settings. The more
Preloadify knows about how your game looks, the more it catches. You'll find these in the list's **Looks** group.

## Environment

Set **Environment** to the one your game uses. It matters most if you use things like reflections or SDFGI.

## Overlays and overrides

If your game draws a highlight or an outline over things with `material_overlay`, add that material to **Overlays**. If
it swaps the whole material, like for a cloak, add that one to **Overrides**. Then turn on **Overlays** in the menu of
each row that uses them.

## Lights in 2D

**Lights 2D** is on by default, and draws your 2D things both with and without a Light2D. If your game doesn't use 2D
lights, you can turn it off.

## Clear backgrounds

Do you show 3D items in a menu, using a `SubViewport` with a clear background? Turn on **Clear Background**, and set
**Clear Background Msaa** to match that viewport.

## Graphics settings

Changing something like MSAA means new shaders. Apply the player's settings before you preload, and run the list again
if they change them:

```gdscript
func _on_settings_applied() -> void:
	await Preloadify.run(preload("res://preload_list.tres"))
```

## Check what's left

In Godot's debugger, the **Monitors** tab has **Pipeline Compilations**. Play your game and keep an eye on **Draw**. If it
goes up, a shader was just built in the middle of play, so add whatever just appeared to your list. This doesn't work on
the Compatibility renderer, where the counters stay at zero.
