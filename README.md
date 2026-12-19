# Escape from Edo

A 2D endless runner where a ninja swings through a cherry-blossom forest on a grappling rope, deflecting incoming kunai to score. Built in Unity (C#) for the Diploma in Game Design and Development, 2022.

**[Play it in your browser at edo.liewjiaen.com](https://edo.liewjiaen.com)** (desktop, mouse needed; the server starts on your first visit, so give it a few seconds).

![Gameplay: the ninja swings between sakura trees and deflects a kunai](docs/media/gameplay.gif)

Full recording from the WebGL build: [docs/media/gameplay.mp4](docs/media/gameplay.mp4)

> **Skills demonstrated:** C#, Unity 2020.3 (2D physics, `DistanceJoint2D`, `LineRenderer`, uGUI, `PlayerPrefs`), procedural endless-level spawning, grappling-hook physics, raycast input, scene management, game-state and pause handling, 3D low-poly assets in a 2D game.

## Features

- **Grappling rope.** Left-click any tree or floating island to fire a rope. A `DistanceJoint2D` locks the rope length so the ninja swings like a pendulum; left-click again to let go.
- **Deflect.** Right-click opens a short (0.5 s) deflect window around the ninja. Every kunai deflected is +1 score.
- **Endless forest.** Sakura trees and floating islands spawn ahead of the player and get cleaned up behind, so the level never ends and the scene never grows.
- **Difficulty sliders.** The main menu sets kunai speed (1–50) and the longest gap between kunai (4–13 s). Settings and the high score are saved with `PlayerPrefs`.
- **Tutorial level.** A fixed course with slow kunai. Falling resets it; deflecting one kunai clears it.
- **Pause and game over.** Esc pauses and resumes. Hitting the ground or a kunai ends the run and shows the score.

## Screens

| Main menu | Swinging |
|---|---|
| ![Main menu with difficulty sliders, high score, Tutorial and Start](docs/media/main-menu.png) | ![The ninja on a rope between two sakura trees, a kunai incoming](docs/media/swing.png) |
| **Game over** | **Tutorial** |
| ![Game-over panel with score, high score, Menu and Restart](docs/media/game-over.png) | ![Tutorial course start with the left-click hint](docs/media/tutorial.png) |

## Controls

| Input | Action |
|---|---|
| Left click on a tree or island | Fire rope / release rope |
| Right click | Deflect kunai (0.5 s window) |
| Esc | Pause / resume |

## Architecture

```mermaid
flowchart LR
    MM["Main Menu scene<br/>MainMenu.cs"] -- "Start: saves sliders to PlayerPrefs" --> G
    MM -- Tutorial --> T["Tutorial scene<br/>TutorialUI, RopeSystemTutorial,<br/>CatchTutorial, EnemySpawnTutorial"]
    subgraph G["Game scene"]
        P["Ninja (player)<br/>Ninja.cs + RopeSystemPoint.cs"]
        C["Catch.cs<br/>deflect collider + score"]
        UI["UserInterface.cs<br/>HUD, pause, lose menu"]
        ES["EnemySpawn.cs"] -- spawns --> K["Kunai prefab<br/>KunaiMovement.cs"]
        TS["TreeSpawn.cs + TreeChecker.cs"] -- spawns --> TR["Sakura tree prefab"]
        IS["IslandSpawn.cs + IslandChecker.cs"] -- spawns --> IL["Floating island prefab"]
        D["Destroy.cs<br/>cleans up behind player"]
        CAM["CameraFollow / FloorMoveScript"]
    end
    K -- hits --> P
    K -- deflected --> C
    C -- score --> UI
    P -- "lose: high score" --> PP[("PlayerPrefs")]
    MM <--> PP
    UI -- "Menu / Restart" --> MM
```

Everything that needs to follow the player (spawners, checkers, the cleanup trigger, the floor, the camera) copies the player's x position each frame with a fixed offset. More in [docs/architecture.md](docs/architecture.md).

## Tech stack

Unity **2020.3.26f1** (LTS), C#, Unity 2D physics, uGUI + TextMesh Pro, low-poly FBX models (sakura tree, floating island, kunai) with watercolour textures, Sakurata font.

## Run it

- **In the browser:** play at https://edo.liewjiaen.com. The Brotli-compressed WebGL build is committed in [`webgl/`](webgl); to run it locally, serve it with any static server (`python -m http.server 8000 --directory webgl`) and open http://localhost:8000.
- **In the editor:** open the folder in Unity Hub with editor 2020.3.26f1, open `Assets/Scenes/Main Menu.unity` and press Play.

## Docs

| Doc | What's in it |
|---|---|
| [docs/how-to-play.md](docs/how-to-play.md) | Tutorial walkthrough, scoring, tips for swinging |
| [docs/architecture.md](docs/architecture.md) | Scenes, the spawn/cleanup loop, the rope system, game state |
| [docs/reference.md](docs/reference.md) | Every script: public fields, methods, tags, PlayerPrefs keys |
| [docs/building.md](docs/building.md) | Opening the project, the WebGL build script, deploying |
| [docs/troubleshooting.md](docs/troubleshooting.md) | FAQ and known issues |

## Credits

Rope sound: "Whip Swish Cracks 02" sound effect. Font: Sakurata. Grappling-hook approach adapted from the Kodeco (raywenderlich.com) 2D grappling hook tutorial.
