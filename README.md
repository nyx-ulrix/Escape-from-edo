<h1 align="center">Escape from Edo</h1>
<p align="center"><strong>Swing through a cherry-blossom forest on a grappling rope, and knock kunai out of the air.</strong></p>
<p align="center">
  <a href="https://edo.liewjiaen.com">Live demo</a> ·
  <a href="docs/how-to-play.md">How to play</a> ·
  <a href="docs/architecture.md">Architecture</a> ·
  <a href="docs/implementation.md">Implementation</a> ·
  <a href="docs/reference.md">Reference</a> ·
  <a href="docs/decisions.md">Decisions</a> ·
  <a href="docs/building.md">Building</a> ·
  <a href="docs/troubleshooting.md">Troubleshooting</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Unity-2020.3.26f1-000000?logo=unity&logoColor=white" alt="Unity 2020.3.26f1">
  <img src="https://img.shields.io/badge/Language-C%23-512BD4" alt="C#">
  <img src="https://img.shields.io/badge/Physics-Unity_2D-2B825B" alt="Unity 2D physics">
  <img src="https://img.shields.io/badge/Target-WebGL-990000?logo=webgl&logoColor=white" alt="WebGL">
</p>

Escape from Edo is a 2D endless runner for a mouse and a desktop browser. There is no run button: a ninja stays in the air only by swinging from tree to tree on a rope, while kunai fly in from the right. The rope is real 2D physics, so timing and momentum decide how far you get.

It was built in Unity (C#) for the Diploma in Game Design and Development, 2022. The live server starts on your first visit, so give it a few seconds.

![Gameplay: the ninja swings between sakura trees and deflects a kunai](docs/media/gameplay.gif)

[Full recording](docs/media/gameplay.mp4) from the WebGL build.

## Contents

[Features](#features) · [Screens](#screens) · [Controls](#controls) · [Skills demonstrated](#skills-demonstrated) · [System diagram](#system-diagram) · [Data flow](#data-flow) · [Engineering trade-offs](#engineering-trade-offs) · [Tech stack](#tech-stack) · [Quickstart](#quickstart) · [Configuration](#configuration) · [Testing](#testing) · [Deployment](#deployment) · [Known limitations](#known-limitations) · [Project structure](#project-structure) · [Documentation](#documentation) · [Credits](#credits)

## Features

| Feature | What it does |
|---|---|
| Grappling rope | Left-click a tree or floating island to fire a rope. A `DistanceJoint2D` fixes the rope length, so the ninja swings like a pendulum. Click again to let go |
| Deflect | Right-click opens a 0.5 s deflect window around the ninja. Every kunai deflected is +1 score |
| Endless forest | Trees and floating islands spawn ahead of the player and are deleted behind |
| Difficulty sliders | The main menu sets kunai speed (1–50) and the longest gap between kunai (4–13 s) |
| Saved progress | Slider settings and the high score are kept with `PlayerPrefs` |
| Tutorial | A practice course with slow kunai. Falling resets it; deflecting one kunai clears it |
| Pause and game over | Esc pauses and resumes. Hitting the ground or a kunai ends the run and shows the score |

## Screens

| Main menu | Swinging |
|---|---|
| ![Main menu with difficulty sliders, high score, Tutorial and Start](docs/media/main-menu.png) | ![The ninja on a rope between two sakura trees, a kunai incoming](docs/media/swing.png) |
| **Game over** | **Tutorial** |
| ![Game-over panel with score, high score, Menu and Restart](docs/media/game-over.png) | ![Tutorial course start with the left-click hint](docs/media/tutorial.png) |

## Controls

| Input | Action |
|---|---|
| Left click on a tree or island | Fire the rope |
| Left click while swinging | Release the rope |
| Right click | Deflect kunai (0.5 s window) |
| Esc | Pause / resume |

## Skills demonstrated

| Skill | Where to see it |
|---|---|
| 2D physics gameplay | The rope in [`RopeSystemPoint.cs`](Assets/Scripts/RopeSystemPoint.cs), explained [step by step](docs/implementation.md#the-grappling-rope) |
| Endless level generation | Spawner and checker triggers in [`TreeSpawn.cs`](Assets/Scripts/TreeSpawn.cs) and [`TreeChecker.cs`](Assets/Scripts/TreeChecker.cs), with cleanup in [`Destroy.cs`](Assets/Scripts/Destroy.cs) |
| Game state and UI | Pause, lose and restart in [`UserInterface.cs`](Assets/Scripts/UserInterface.cs) and [`Ninja.cs`](Assets/Scripts/Ninja.cs) |
| Saving settings between scenes | [`MainMenu.cs`](Assets/Scripts/MainMenu.cs) and `PlayerPrefs` |
| Finding and fixing input bugs | Deflect clicks lost in `FixedUpdate`, fixed in [`Catch.cs`](Assets/Scripts/Catch.cs); see [ADR 5](docs/decisions.md#adr-5-poll-the-deflect-click-every-frame) |
| Build automation | A headless WebGL build in [`WebGLBuild.cs`](Assets/Editor/WebGLBuild.cs) and [`build-webgl.ps1`](build-webgl.ps1) |

## System diagram

```mermaid
flowchart LR
    MM["Main Menu scene<br/>MainMenu.cs"] -- "Start: saves sliders" --> PP[("PlayerPrefs")]
    MM -- "Start" --> G
    MM -- "Tutorial" --> T["Tutorial scene<br/>6 tutorial scripts"]
    subgraph G["Game scene"]
        P["Ninja<br/>Ninja.cs + RopeSystemPoint.cs"]
        C["Catch.cs<br/>deflect collider + score"]
        UI["UserInterface.cs<br/>HUD, pause"]
        ES["EnemySpawn.cs"] -- "timer" --> K["Kunai prefab<br/>KunaiMovement.cs"]
        TS["TreeSpawn.cs + TreeChecker.cs"] -- "trigger exit" --> TR["Sakura tree prefab"]
        IS["IslandSpawn.cs"] -- "trigger exit" --> IL["Floating island prefab"]
        D["Destroy.cs<br/>cleans up behind the player"]
        CAM["CameraFollow, FloorMoveScript"]
    end
    K -- "hits" --> P
    K -- "deflected" --> C
    C -- "score" --> UI
    P -- "lose: high score" --> PP
    PP -- "speed, spawn time" --> G
    UI -- "Menu" --> MM
```

The world doesn't scroll. The ninja moves through it, and the camera, floor, spawners and cleanup trigger copy the ninja's x position every frame. More in [Architecture](docs/architecture.md).

## Data flow

1. **Set up.** The menu loads the saved sliders and high score. **Start** saves the sliders and loads the game scene.
2. **Swing.** A left click tests for a collider under the cursor. A hit fixes the rope at that point; physics does the rest.
3. **Spawn.** As trees and islands pass the trigger ahead of the player, new ones appear 25 units ahead. Kunai come from a random timer.
4. **Score.** While the deflect collider is on, a kunai that touches it is destroyed and the score goes up.
5. **Lose.** Touching the floor or a kunai stops time, shows the score and saves a new high score.

## Engineering trade-offs

| Choice | Benefit | Cost |
|---|---|---|
| [Rope as one distance joint](docs/decisions.md#adr-1-model-the-rope-as-one-distance-joint) | Natural swinging with very little code | The rope is rigid and can't wrap round things |
| [Click detection without a filter](docs/decisions.md#adr-2-detect-the-rope-target-with-an-unfiltered-raycast) | One line covers every tree and island | Any collider under the cursor counts |
| [Spawn by trigger, not by distance](docs/decisions.md#adr-3-spawn-scenery-from-trigger-events) | No timers or position bookkeeping | Spacing depends on collider sizes and on moving forwards |
| [Tutorial scripts are copies](docs/decisions.md#adr-4-give-the-tutorial-its-own-scripts) | The tutorial can change without touching the game | The rope code exists twice |
| [Settings travel by `PlayerPrefs`](docs/decisions.md#adr-6-pass-settings-through-playerprefs) | One mechanism both saves settings and passes them between scenes | The game scene needs the menu to have run at least once |
| [Brotli with a fallback](docs/decisions.md#adr-7-ship-brotli-with-a-decompression-fallback) | Loads from any static server | Slower start than native Brotli |

## Tech stack

| Layer | Technology |
|---|---|
| Engine | Unity 2020.3.26f1 (LTS) |
| Language | C#, 20 gameplay scripts |
| Physics | Unity 2D physics (`Rigidbody2D`, `DistanceJoint2D`, triggers) |
| UI | uGUI, TextMesh Pro resources |
| Art | Low-poly FBX models (sakura tree, floating island, kunai) with watercolour textures |
| Build | WebGL with Brotli compression |

## Prerequisites

- To play: a desktop browser and a mouse. Use the [live demo](https://edo.liewjiaen.com).
- To run the committed build locally: any static web server. The command below uses Python 3.
- To open or rebuild the project: Unity Hub and **Unity 2020.3.26f1**, with **WebGL Build Support** for builds.

## Quickstart

**Play the committed build:**

```bash
git clone https://github.com/nyx-ulrix/Escape-from-edo.git
cd Escape-from-edo
python -m http.server 8000 --directory webgl
```

Open <http://localhost:8000>.

**Open in Unity:** add the repo folder in Unity Hub, open `Assets/Scenes/Main Menu.unity` and press Play. Start from the menu, because it saves the settings the game scene reads.

**Rebuild for WebGL:** run `.\build-webgl.ps1` in PowerShell. See [Building](docs/building.md).

## Configuration

There are no environment variables or API keys. Players set the difficulty with the two menu sliders. Developers can change spawn offsets, forces and timings in the scripts and the Inspector; the [reference](docs/reference.md) lists them.

## Testing

There are no automated tests. The WebGL build was played to produce the recording above. The [test checklist](docs/implementation.md#testing) covers each rule of the game.

## Deployment

[`deploy/deployer.json`](deploy/deployer.json) describes the static site (type `webgl`, output `webgl/`) for a self-hosted deployer. The built `webgl/` folder is committed, so deploying needs no Unity installation. Details are in [Building](docs/building.md#deploying).

## Known limitations

- The rope attaches to any collider under the cursor, including the floor and kunai.
- The high score is saved only when you lose, not when you leave from the pause menu.
- Difficulty is fixed for a run; it doesn't rise over time.
- It needs a mouse, so it can't be played on a phone.

The full list is in [Implementation](docs/implementation.md#limitations).

## Project structure

```text
Assets/
  Scenes/                 Main Menu, Game, Tutorial
  Scripts/                gameplay scripts
    Tutorial/             tutorial versions of six scripts
  Editor/                 headless WebGL build script
  3d asset/               models, textures and prefabs
  TextMesh Pro/           third party: Unity's TextMesh Pro resources
webgl/                    committed WebGL build
build-webgl.ps1           one-command build
deploy/deployer.json      hosting manifest
docs/                     documentation and media
```

## Documentation

| Document | What it covers |
|---|---|
| [How to play](docs/how-to-play.md) | Menu, tutorial walkthrough, scoring, tips |
| [Architecture](docs/architecture.md) | Scenes, the follow-the-player pattern, spawning, game state |
| [Implementation](docs/implementation.md) | Each system step by step, edge cases, tests and limitations |
| [Reference](docs/reference.md) | Every script, tag, prefab and `PlayerPrefs` key |
| [Decisions](docs/decisions.md) | Why it is built this way and what each choice costs |
| [Building and deploying](docs/building.md) | Opening the project, the WebGL build script, hosting |
| [Troubleshooting](docs/troubleshooting.md) | FAQ and fixed issues |

## Credits

- Grappling hook adapted from the Kodeco (raywenderlich.com) 2D grappling hook tutorial.
- Rope sound: "Whip Swish Cracks 02" sound effect.
- Font: Sakurata.
- TextMesh Pro resources by Unity Technologies.
