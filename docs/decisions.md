# Architecture decision records

The decisions that shape the code, with what each one costs. They were written up on 24 December 2026 from the code and commit history. Dates are when each change landed.

| # | Decision | Status |
|---|---|---|
| [1](#adr-1-model-the-rope-as-one-distance-joint) | Model the rope as one distance joint | Accepted |
| [2](#adr-2-detect-the-rope-target-with-an-unfiltered-raycast) | Detect the rope target with an unfiltered raycast | Accepted |
| [3](#adr-3-spawn-scenery-from-trigger-events) | Spawn scenery from trigger events | Accepted |
| [4](#adr-4-give-the-tutorial-its-own-scripts) | Give the tutorial its own scripts | Accepted |
| [5](#adr-5-poll-the-deflect-click-every-frame) | Poll the deflect click every frame | Accepted |
| [6](#adr-6-pass-settings-through-playerprefs) | Pass settings through `PlayerPrefs` | Accepted |
| [7](#adr-7-ship-brotli-with-a-decompression-fallback) | Ship Brotli with a decompression fallback | Accepted |

## ADR 1: Model the rope as one distance joint

**May 2022**

- **Context.** The rope code is adapted from the Kodeco 2D grappling hook tutorial, and part of it handles ropes with several points.
- **Decision.** Keep a single anchor point and one `DistanceJoint2D` with a fixed length.
- **Trade-off.** Physics gives a pendulum swing for free. In return, the rope never bends or shortens, and the branches for several rope points are still there but never run.

## ADR 2: Detect the rope target with an unfiltered raycast

**May 2022**

- **Context.** A click must land on something the rope can hold.
- **Decision.** Cast a zero-length `Physics2D.Raycast` at the cursor and accept any collider.
- **Trade-off.** Every tree and island works without extra set-up. In return, the floor, kunai and invisible trigger zones also count as targets. A layer mask would fix this.

## ADR 3: Spawn scenery from trigger events

**May 2022**

- **Context.** The level is endless, so trees and islands have to appear ahead of the player.
- **Decision.** Move a trigger along ahead of the player. When a tree or island leaves it, create the next one 25 units ahead. For trees, a second trigger checks that the place is free.
- **Trade-off.** No timers or lists are needed, and scenery appears only as the player advances. In return, spacing depends on collider sizes, and each new object depends on an earlier one passing the trigger.

## ADR 4: Give the tutorial its own scripts

**May 2022**

- **Context.** The tutorial needs different rules: slow kunai from a fixed point, no lose screen, and a "clear" panel.
- **Decision.** Keep separate tutorial versions of six scripts in `Assets/Scripts/Tutorial/`.
- **Trade-off.** The game scripts carry no tutorial special cases. In return, the rope code exists twice, and a fix must be made in both places, as the one in ADR 5 was.

## ADR 5: Poll the deflect click every frame

**18 December 2026**

- **Context.** The click was read in `FixedUpdate`. `GetMouseButtonDown` is true for one rendered frame only, so clicks on frames without a physics step were lost.
- **Decision.** Read it in `LateUpdate`, in both `Catch` and `CatchTutorial`.
- **Trade-off.** Quick clicks are no longer lost. The physics change they trigger still waits for the next physics step.

## ADR 6: Pass settings through `PlayerPrefs`

**May 2022, corrected 18 December 2026**

- **Context.** The sliders are in one scene and used in another.
- **Decision.** The menu writes both values to `PlayerPrefs` and the game scene reads them.
- **Trade-off.** Settings also survive closing the game. In return, the game scene depends on the menu having run first. On a first visit the menu itself left the kunai speed at 0, because a slider doesn't report a value that hasn't changed; it now reads the sliders back after loading them.

## ADR 7: Ship Brotli with a decompression fallback

**18 December 2026**

- **Context.** Unity's compressed files normally need the server to send `Content-Encoding: br`.
- **Decision.** Compress with Brotli and turn the decompression fallback on.
- **Trade-off.** The build runs from any static server, including Python's. In return, the browser decompresses in JavaScript, which starts more slowly than native decoding.
