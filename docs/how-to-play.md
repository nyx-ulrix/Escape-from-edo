# How to play

## Goal

Stay in the air as long as you can and deflect as many kunai as possible. Your score is the number of kunai you deflect. Touching the ground or getting hit by a kunai ends the run.

## Main menu

| Control | Effect |
|---|---|
| **Enemy Speed** slider (1–50) | How fast kunai fly towards you. |
| **Enemy frequency** slider (4–13) | The *longest* gap, in seconds, between two kunai. The shortest gap is always 3 s, so sliding it left means more kunai. |
| **Start** | Saves both sliders and starts a run. |
| **Tutorial** | Opens the practice course. |

Your high score and both slider positions are remembered between sessions (in the browser this is IndexedDB, via Unity's `PlayerPrefs`).

## Tutorial walkthrough

1. **Swing.** Left-click a tree canopy or a floating island. A rope shoots out, you get a small push up and forward, and you swing from that point. Left-click again anywhere to let go.
2. **Chain swings.** Let go near the top of the forward swing, then click the next tree. Your momentum carries over.
3. **Don't touch the ground.** Falling resets the tutorial.
4. **Deflect.** Slow kunai fly in from the right. Right-click as one reaches you: the deflect lasts 0.5 s. Deflecting one clears the tutorial.
5. Esc opens the pause menu, where **Quit Tutorial** goes back to the main menu.

## Tips

- Clicking empty sky does nothing: the rope needs a collider under the cursor. Aim for trees and islands. Other objects, such as the floor, also count, so a low click can pull you the wrong way.
- Longer ropes give bigger, slower swings; short ropes are quick but drop you sooner.
- Kunai spawn 25 units ahead, from 2 units below your height to 1 above. If you're swinging high you can often let them pass underneath.
- Right-click a moment early: the 0.5 s window covers the kunai's arrival.
