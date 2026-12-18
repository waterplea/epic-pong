# Epic Pong

A two-player arcade prototype built with Godot 4.8 and GDScript.

Open `project.godot` in Godot and press **F5**. Both players share one keyboard.

| Input | Action |
| --- | --- |
| W / S | Move the left paddle |
| ↑ / ↓ | Move the right paddle |
| Space | Serve, pause, resume or start a rematch |

First to seven wins. Hit near the end of a paddle for a sharper angle.
Move through the hit to add speed and steer the return.

## Smoke test

Run from the project root with Godot on your PATH.

```sh
godot --headless --import
godot --headless --script tests/smoke.gd
```
