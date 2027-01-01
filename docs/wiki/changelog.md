# Changelog

## 1.1.1

- **Faster with menus.** Scenes with big menus inside them no longer take many seconds to preload
- **Fixed container errors.** Godot's own signals stay connected when a scene's scripts are turned off
- **Fixed material errors.** Skinned meshes and materials made by a script no longer log errors

## 1.1.0

- **Debug view.** Watch each asset as it preloads and see how many shaders it built

## 1.0.0

- **First release.** Load assets and build their shaders behind a loading screen, in 2D and 3D
- **Preload lists.** Drop files and folders on a list in the Inspector, with options for each one
- **Scan Project.** Finds the particles, shaders, materials and scenes worth adding
- **Loading screen.** A ready-made screen that opens your next scene, or a progress signal for your own
