# Troubleshooting and FAQ

**Kunai sit still / spawn constantly when I press Play in the Game scene.**
The game scene reads kunai speed and spawn time from `PlayerPrefs`, which are only written by the main menu's Start button. Start from `Main Menu`. (On a first visit, an older version of the menu also left kunai speed at 0; that is fixed: the menu now reads the slider values back after loading them.)

**Right-click deflect sometimes didn't register.**
Fixed. The click used to be polled in `FixedUpdate`, which skips frames with no physics step, so quick clicks were lost. It's now polled every frame.

**Left click does nothing.**
The rope only attaches when the cursor is over a collider (a tree canopy or a floating island). Clicking the sky does nothing. Clicking while the rope is attached releases it.

**The browser build shows "Unable to parse Build/…" or a decompression error.**
The server is serving the `.br` files with the wrong headers. The build script turns on the decompression fallback, so a rebuild with `build-webgl.ps1` fixes it. Alternatively, configure the server to send `Content-Encoding: br` for `*.br`.

**The build fails with a licence error.**
Batch-mode builds need an activated licence. Sign in to Unity Hub once and activate a Personal licence (Preferences > Licenses).

**Unity asks to upgrade the project.**
Only if you open it with a different editor version. A later 2020.3 patch is safe; jumping to 2021+ may need fixes in the TextMesh Pro and 2D packages.

**How do I reset my high score?**
In the editor: Edit > Clear All PlayerPrefs. In the browser: clear the site data for the page.

**Can I play with a keyboard only?**
No: aiming the rope needs the mouse. Esc pauses and resumes.
