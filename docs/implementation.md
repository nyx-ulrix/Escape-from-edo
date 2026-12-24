# Implementation

How each system works, written from the scripts. For the overall shape see [Architecture](architecture.md); for a flat list of fields see [Reference](reference.md).

## Contents

- [The problem](#the-problem)
- [The grappling rope](#the-grappling-rope)
- [Endless scenery](#endless-scenery)
- [Kunai](#kunai)
- [Deflecting and scoring](#deflecting-and-scoring)
- [Losing, pausing and restarting](#losing-pausing-and-restarting)
- [Menu and saved data](#menu-and-saved-data)
- [The tutorial](#the-tutorial)
- [Edge cases](#edge-cases)
- [Complexity](#complexity)
- [Testing](#testing)
- [Limitations](#limitations)

## The problem

The game needs movement that feels physical, a level that never ends, and a threat that the player can tune. Each of those is one small system: the rope, the spawners and the kunai. They communicate through trigger colliders, tags and a few public fields.

## The grappling rope

Source: [`RopeSystemPoint.cs`](../Assets/Scripts/RopeSystemPoint.cs), adapted from the Kodeco 2D grappling hook tutorial.

Four components do the work: the ninja's `Rigidbody2D`, a `DistanceJoint2D`, an anchor object with its own `Rigidbody2D`, and a `LineRenderer`.

```text
every frame:
    mouse = cursor position in world space
    if not paused and not lost and left button went down:
        if rope is attached:
            release: disable the joint, clear the line
        else:
            hit = zero-length raycast at mouse
            if hit something:
                play the sound
                push the ninja by (5, 5) as an impulse
                remember mouse as the anchor point
                joint.distance = distance(ninja, mouse)
                enable the joint
    if rope is attached:
        move the anchor object to the anchor point
        draw the line from the anchor to the ninja
```

**Why it swings.** The joint has "Max Distance Only" switched off, so it behaves like a rigid rod: it holds the ninja at the starting distance. Gravity (−9.81) pulls down, the joint cancels the part of that pull along the rope, and what is left moves the ninja along an arc.

**Why it gains ground.** The impulse is applied on every new rope, up and to the right. Releasing keeps the current velocity, so letting go on the way up carries the ninja forward.

**The hit test.** `Physics2D.Raycast(mouse, mouse, 0f)` has zero length, so it works as a point test: "is any collider here?". It has no layer mask or tag check.

**Unused branches.** `ropePositions` can hold several points. Here it never holds more than one, so the branches for two or more points don't run.

## Endless scenery

The ninja moves through the world, and the helper objects copy its x position every frame.

### Trees

Source: [`TreeSpawn.cs`](../Assets/Scripts/TreeSpawn.cs), [`TreeChecker.cs`](../Assets/Scripts/TreeChecker.cs).

```text
TreeSpawn  (trigger at player.x + 10):
    when a Tree leaves the trigger:
        if not checker.treeSpawned:
            create a tree at player.x + 25

TreeChecker (trigger at player.x + 25):
    a Tree enters: treeSpawned = true
    a Tree leaves: treeSpawned = false
```

The checker sits at the x position where a new tree would appear. If one is already there, nothing is created, so trees don't stack.

### Islands

Source: [`IslandSpawn.cs`](../Assets/Scripts/IslandSpawn.cs).

An island leaving the trigger at `player.x + 3` creates another at `player.x + 25`. Its height comes from `Random.Range(20, 25)`, which with integers gives 20, 21, 22, 23 or 24.

There is an [`IslandChecker`](../Assets/Scripts/IslandChecker.cs) and it keeps `islandSpawned` up to date, but `IslandSpawn` never reads it. It tests its own private `islandDetect`, which is always false. So each time an island leaves the trigger, a new one is created.

### Cleanup

[`Destroy.cs`](../Assets/Scripts/Destroy.cs) is a trigger 50 units behind the player. It destroys anything tagged `Tree`, `Island` or `Enemy` that enters it, so old scenery doesn't pile up.

### Floor and camera

[`FloorMoveScript`](../Assets/Scripts/FloorMoveScript.cs) keeps a `Dead`-tagged strip under the ninja at y = 0. [`CameraFollow`](../Assets/Scripts/CameraFollow.cs) keeps the camera at an offset of (0.5, 0.5).

## Kunai

Source: [`EnemySpawn.cs`](../Assets/Scripts/EnemySpawn.cs), [`KunaiMovement.cs`](../Assets/Scripts/KunaiMovement.cs).

```text
on start: timeMax = saved SpawnTime; Spawn()

Spawn():
    if the player hasn't lost:
        offset = one of -2, -1, 0, 1
        create a kunai at (player.x + 25, player.y + offset)
    call Spawn() again after a random time from timeMin to timeMax
```

| Value | Source |
|---|---|
| `timeMin` | 3 s, set in the Game scene (the script's default is 1 s) |
| `timeMax` | 4–13 s, from the menu slider |
| Speed | 1–50 units per second, from the menu slider |

The first kunai appears as the scene starts. Each one flies left at a constant speed; it isn't aimed after it spawns. The height offset includes −2 but not +2, because an integer `Random.Range` leaves out its upper bound.

The ninja usually moves towards the kunai, so the time to react depends on both speeds, not only on the slider.

## Deflecting and scoring

Source: [`Catch.cs`](../Assets/Scripts/Catch.cs).

The deflect zone is a trigger collider that follows the ninja and is normally off. A right click switches it on and schedules it to switch off after 0.5 s. A kunai that enters is destroyed and `Shuriken`, the score, goes up by one.

```mermaid
stateDiagram-v2
    [*] --> Off
    Off --> On: right click
    On --> Off: 0.5 s later
    On --> On: kunai enters, score +1
```

There is no cooldown. A second click while the zone is on doesn't extend it, because the first timer still switches it off.

## Losing, pausing and restarting

Source: [`Ninja.cs`](../Assets/Scripts/Ninja.cs), [`UserInterface.cs`](../Assets/Scripts/UserInterface.cs).

| Event | Effect |
|---|---|
| Ninja touches `Dead` or `Enemy` | Copies the score, shows the lose panel, sets `Time.timeScale = 0` and `lose = true`, and saves the high score if beaten |
| Esc while playing | Shows the pause panel and sets `Time.timeScale = 0` |
| Esc or Resume while paused | Hides the panel and sets `Time.timeScale = 1` |
| Restart | Reloads the scene and sets `Time.timeScale = 1` |
| Menu | Loads the main menu and sets `Time.timeScale = 1` |

`timeScale` is global and survives a scene load, which is why both buttons set it back. Esc is ignored after losing, so the pause and lose panels can't both be open.

## Menu and saved data

Source: [`MainMenu.cs`](../Assets/Scripts/MainMenu.cs).

| Key | Type | Written | Read |
|---|---|---|---|
| `EnemySpeed` | float | On **Start** | Menu slider, `KunaiMovement` |
| `SpawnTime` | float | On **Start** | Menu slider, `EnemySpawn` |
| `H I G H S C O R E` | int | On losing, if beaten | Menu, HUD |

On a first visit nothing is saved, so both reads return 0 and the sliders clamp that to their minimum. A slider only reports a value when it changes, so the menu reads both sliders back at the end of `Start()`. Without that step the kunai speed stayed at 0.

## The tutorial

Source: [`Assets/Scripts/Tutorial/`](../Assets/Scripts/Tutorial).

| Rule | Game | Tutorial |
|---|---|---|
| Kunai origin | 25 units ahead of the ninja | Fixed point (112, 24) |
| Kunai speed | From the slider | 3 |
| Kunai gap | 3 s to the slider value | 3–5 s |
| Touching the floor | Run ends | Scene reloads |
| Hit by a kunai | Run ends | Nothing |
| Deflecting | +1 score | Shows "tutorial clear" and stops time |

## Edge cases

| Case | What happens |
|---|---|
| Click on empty sky | Nothing; the line stays hidden |
| Click while attached | Always releases, whatever is under the cursor |
| Rope attached to a tree that is later deleted | The rope holds: it is tied to a point in the world, not to the tree |
| Rope input while paused or after losing | Ignored |
| Right click while paused | The zone switches on but its timer is frozen, so the 0.5 s runs after resuming |
| Game scene opened without the menu | Uses saved settings, or 0 for both if there are none |

## Complexity

Every script does a fixed amount of work per frame, and the rope loop runs over two points. Cleanup removes scenery 50 units behind the player, so the number of live objects doesn't grow with the length of a run.

## Testing

There are no automated tests. To check each rule by hand:

| Check | How |
|---|---|
| Rope | Click a tree: the ninja swings at a fixed distance. Click again: it lets go |
| Endless scenery | Swing for a minute in the editor and watch the Hierarchy: trees and islands appear ahead and vanish behind |
| Kunai speed and gap | Set each slider to both ends and start a run |
| Deflect | Right-click as a kunai arrives: score +1 |
| Lose by floor and by kunai | Both show the lose panel with the right score |
| High score | Beat it, lose, return to the menu |
| Pause | Esc stops everything, and the rope ignores clicks |
| First visit | Clear the site data, then press Start: kunai must move |
| Tutorial | Fall once (it reloads), then deflect one kunai (it clears) |

## Limitations

- **Unfiltered rope target.** The floor, kunai, and the invisible spawner and checker triggers all count as something to grab.
- **Unused island check.** Islands don't check for free space, unlike trees.
- **High score.** It is saved only on losing. Leaving through the pause menu drops a better score.
- **Flat difficulty.** Speed and gap don't change during a run.
- **Tutorial pause.** After "tutorial clear", Esc still toggles the pause menu, and Resume restarts time behind the clear panel.
- **Duplicated rope code.** `RopeSystemTutorial` is a near copy of `RopeSystemPoint`.
- **Tracked editor files.** Some files in `Logs/` and `UserSettings/` are still in the repo.
