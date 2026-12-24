# Script reference

All scripts are `MonoBehaviour`s in `Assets/Scripts/`. Public fields are set in the Inspector.

## Game scene

| Script | Public fields | Behaviour |
|---|---|---|
| `Ninja` | `loseUI`, `catchScript`, `score`, `lose`, `loseTXT` | On trigger with `Dead` or `Enemy`: sets the score from `Catch.Shuriken`, shows the lose panel, sets `Time.timeScale = 0` and `lose = true`, and saves a new high score. |
| `RopeSystemPoint` | `ropeHingeAnchor`, `ropeJoint` (`DistanceJoint2D`), `ropeRenderer` (`LineRenderer`), `ropeVFX`, `player` (`Ninja`), `GameIsPaused` (`UserInterface`), `PauseState` | Grappling rope. See [architecture](architecture.md#rope-system-ropesystempoint). |
| `Catch` | `player`, `Shuriken` (score) | Follows the player. Right click enables its trigger collider for 0.5 s; an `Enemy` that touches it is destroyed and `Shuriken` goes up by 1. |
| `UserInterface` | `pauseUI`, `loseUI`, `scoreTXT`, `pauseTXT`, `GameIsPaused`, `catchScript`, `score`, `highscore`, `highscoretext`, `player` | HUD score and high score; Esc toggles `Pause()` / `Resume()`; buttons call `Restart()` and `Menu()`. |
| `EnemySpawn` | `player`, `enemy` (kunai prefab), `range`, `timeMin` (3 in the scene, 1 by default in code), `timeMax` (from prefs), `charater` (`Ninja`) | Spawns a kunai 25 units ahead, at player height −2, −1, 0 or +1, then re-invokes itself after a random delay. |
| `KunaiMovement` | `rb`, `speed` (from prefs) | Sets a constant leftward velocity on `Start`. |
| `TreeSpawn` / `TreeChecker` | `tree`, `player`, `check` / `player`, `treeSpawned` | Endless tree spawning (spawner + checker). |
| `IslandSpawn` / `IslandChecker` | `island`, `player`, `range`, `check` / `player`, `islandSpawned` | Endless floating islands at a random whole-number height of 20–24. `check` is assigned but never read. |
| `Destroy` | `player` | Trigger 50 units behind the player that destroys `Tree`, `Island` and `Enemy` objects. |
| `CameraFollow` | `Player` | Camera at player + (0.5, 0.5), z = −10. |
| `FloorMoveScript` | `Player` | Keeps the deadly floor under the player. |

## Main menu

| Script | Public fields | Methods (wired to UI) |
|---|---|---|
| `MainMenu` | `frequencyMax`, `enemySpeed`, `HighscoreTXT`, `score`, `highscore`, `highscoreNum`, `speed` (Slider), `freq` (Slider) | `Game()` saves both settings and loads `Game`. `tutorial()` loads `Tutorial`. `EnemyFrequency(float)` and `EnemySpeed(float)` are the sliders' `OnValueChanged` handlers. |

## Tutorial scene (`Assets/Scripts/Tutorial/`)

| Script | Difference from the game version |
|---|---|
| `RopeSystemTutorial` | Same rope logic, but checks `TutorialUI.GameIsPaused` and has no lose state. |
| `CatchTutorial` | A deflect shows the "tutorial clear" panel and pauses time. |
| `EnemySpawnTutorial` | Spawns at the fixed point (112, 24) every 3–5 s. |
| `KunaiTutorial` | Fixed speed of 3. |
| `TutorialPlayer` | Touching `Dead` reloads the tutorial. |
| `TutorialUI` | Esc pause; `Menu()` goes back to the main menu. |

## Tags

| Tag | Used on | Read by |
|---|---|---|
| `Dead` | Floor | `Ninja`, `TutorialPlayer` |
| `Enemy` | Kunai prefabs | `Ninja`, `Catch`, `CatchTutorial`, `Destroy` |
| `Tree` | Sakura tree prefab | `TreeSpawn`, `TreeChecker`, `Destroy` |
| `Island` | Floating island prefab | `IslandSpawn`, `IslandChecker`, `Destroy` |

## PlayerPrefs keys

| Key | Type | Written by | Read by |
|---|---|---|---|
| `H I G H S C O R E` | int | `Ninja` (when beaten) | `MainMenu`, `UserInterface` |
| `EnemySpeed` | float | `MainMenu.Game()` | `MainMenu` (slider), `KunaiMovement` |
| `SpawnTime` | float | `MainMenu.Game()` | `MainMenu` (slider), `EnemySpawn` (`timeMax`) |

## Prefabs

`Kunai Variant` (game kunai), `Kunai Variant Tutorial`, `Sakura_tree Variant`, `Floating_island Variant`. All are variants of the imported FBX models in `Assets/3d asset/`.

## Editor tooling

`Assets/Editor/WebGLBuild.cs` adds **Build > WebGL (Brotli)** and the `WebGLBuild.Build` entry point for command-line builds. See [building.md](building.md).
