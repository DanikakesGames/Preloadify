# Your first steps

This takes a few minutes. When you're done, your game will open on a loading screen that gets your effects ready
before it starts.

## Make a list

1. In the FileSystem dock, right-click a folder and choose **Create New > Resource**, then pick **PreloadList**.
2. Save it, for example as `res://preload_list.tres`, and select it.
3. In the Inspector, press **Scan Project**. It finds your particles, shaders, materials, and any scenes
   that use their own. Untick what you don't want, then press **Add to List**.
4. If it missed something, drag it from the FileSystem dock onto the list, or use **Add Assets** and **Add Folder**.
5. Save the list.

![A list in the Inspector](../assets/inspector.png){ width="288" }

## Add the loading screen

1. In the FileSystem dock, right-click `addons/preloadify/preload_screen.tscn` and choose **New Inherited Scene**.
2. Select the root node. Set **List** to your list and **Next Scene** to the scene your game starts with.
3. Save the scene, then right-click it and choose **Set as Main Scene**.
4. Press play. The bar fills up, then it fades out into your scene.

![The ready-made loading screen](../assets/loading-screen.png)

**Show Asset Names** is handy while you're setting up, since it shows which file it's on.

## See the difference

There's a demo in the project on [GitHub](https://github.com/DanikakesGames/Preloadify). Start it without preloading and
try each effect, then close it and do the same with preloading on. It tells you how many shaders had to be built and how
long the slowest frame took.

!!! note
    Finished shaders are saved on your computer, so you've probably stopped seeing these hitches in your own game.
    Your players will still get them the first time they play.

Next: [Choosing what to preload](../guides/choosing.md).
