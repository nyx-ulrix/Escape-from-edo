# Architecture

How the scenes and scripts fit together. For each system step by step, see [implementation.md](implementation.md).

## Scenes

| Scene | Build index | Role |
|---|---|---|
| `Main Menu` | 0 | Sliders, high score, Start / Tutorial buttons (`MainMenu.cs`). |
| `Game` | 1 | The endless run. |
| `Tutorial` | 2 | Fixed course with slow kunai and tutorial-only scripts in `Assets/Scripts/Tutorial/`. |

Scene changes use `SceneManager.LoadScene` by name. Data passes between scenes only through `PlayerPrefs` (see [reference.md](reference.md#playerprefs-keys)).

## The follow-the-player pattern

The world never scrolls. The ninja moves through it, and helper objects copy the ninja's x position every `Update` with a fixed offset:

| Object | Offset from player | Purpose |
|---|---|---|
| Camera (`CameraFollow`) | x + 0.5, y + 0.5 | Keeps the ninja centred. |
| Floor (`FloorMoveScript`) | x + 0.5, y = 0 | A `Dead`-tagged strip that is always under the player. |
| Enemy spawner (`EnemySpawn`) | x + 25, player y | Where kunai appear. |
| Tree spawner / checker | x + 10 / x + 25 | Spawns sakura trees ahead. |
| Island spawner / checker | x + 3 / x + 22 | Spawns floating islands ahead. |
| Destroyer (`Destroy`) | x − 50, y = 18 | Deletes trees, islands and kunai left behind. |
| Deflect zone (`Catch`) | on the player | The right-click deflect collider. |

## Endless spawning

Trees use a **spawner + checker** pair of trigger colliders:

```mermaid
sequenceDiagram
    participant S as TreeSpawn (x+10)
    participant C as TreeChecker (x+25)
    participant T as Tree prefab
    Note over S,T: player moves right, so both triggers move right
    T->>S: OnTriggerExit2D (a tree leaves the spawner trigger)
    S->>C: treeSpawned?
    alt no tree at x+25
        S->>T: Instantiate new tree at x+25
    end
    T-->>C: OnTriggerEnter2D / Exit2D keep treeSpawned up to date
```

As a tree passes behind the spawner, the spawner asks the checker whether there is already a tree further ahead. If not, it spawns one there. This keeps roughly even spacing with no timers. Islands use only the spawner: each island that passes it creates the next one 25 units ahead of the player, at a random whole-number height from 20 to 24. An `IslandChecker` exists, but `IslandSpawn` never reads it. The `Destroy` trigger 50 units behind removes anything tagged `Tree`, `Island` or `Enemy`, so the object count stays flat.

Kunai use a timer instead: `EnemySpawn.Spawn()` instantiates one, then re-`Invoke`s itself after `Random.Range(timeMin, timeMax)` seconds (3 s, as set in the scene, up to the menu's frequency value). It stops spawning once `Ninja.lose` is true.

## Rope system (`RopeSystemPoint`)

1. Each frame the mouse is converted to world space with `Camera.main.ScreenToWorldPoint`.
2. On left click, `Physics2D.Raycast` with zero distance tests whether the cursor is over a collider. There is no layer or tag filter, so any collider counts, not only trees and islands.
3. On a hit: play the rope sound, add a (5, 5) impulse, store the point, set `DistanceJoint2D.distance` to the current player-to-point distance and enable the joint. The joint keeps the ninja at a fixed rope length, which gives the pendulum swing from 2D physics.
4. `UpdateRopePositions` moves the anchor rigidbody to the hook point and draws the `LineRenderer` from the hook point to the ninja.
5. A second left click calls `ResetRope()`, which disables the joint and clears the line.

Input is ignored while paused (`UserInterface.GameIsPaused`) or after losing (`Ninja.lose`).

## Game state

```mermaid
stateDiagram-v2
    [*] --> Playing
    Playing --> Paused: Esc
    Paused --> Playing: Esc / Resume
    Playing --> Lost: hit Dead or Enemy
    Paused --> MainMenu: Menu
    Lost --> Playing: Restart (reload scene)
    Lost --> MainMenu: Menu
```

Pausing and losing both set `Time.timeScale = 0`. `Restart` and `Menu` set it back to 1. On losing, `Ninja` copies `Catch.Shuriken` into the score, shows the lose panel and updates the high score if it was beaten.
