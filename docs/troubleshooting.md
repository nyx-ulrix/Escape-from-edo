# Troubleshooting and FAQ

**Kunai sit still / spawn constantly when I press Play in the Game scene.**
The game scene reads kunai speed and spawn time from `PlayerPrefs`, which are only written by the main menu's Start button. Start from `Main Menu`. (On a first visit, an older version of the menu also left kunai speed at 0; that is fixed: the menu now reads the slider values back after loading them.)

**Right-click deflect sometimes didn't register.**
Fixed. The click used to be polled in `FixedUpdate`, which skips frames with no physics step, so quick clicks were lost. It's now polled every frame.

**The menu has no Start button or sliders (or the pause/lose panels are off-centre).**
Fixed. The canvases used *Constant Pixel Size* but were laid out on a 1920×1080 screen, so in a smaller window (like the 960×600 web canvas) Start and the sliders fell off-screen. All three scenes now use *Scale With Screen Size* with a 1920×1080 reference, and the web canvas is 16:9.

**I die straight after pressing Start.**
That's the design: the ninja starts in mid-air. Left-click the canopy up and to the right straight away. The tutorial practises this.

**Left click does nothing.**
The rope only attaches when the cursor is over a collider. Aim for a tree canopy or a floating island. Clicking the sky does nothing. Clicking while the rope is attached releases it.

**The browser build shows "Unable to parse Build/…" or a decompression error.**
The server is serving the `.br` files with the wrong headers. The build script turns on the decompression fallback, so a rebuild with `build-webgl.ps1` fixes it. Alternatively, configure the server to send `Content-Encoding: br` for `*.br`.

**The build fails with `EPERM: operation not permitted, rename ...Unity\cache\npm...`.**
Another Unity process is using the shared package cache. `build-webgl.ps1` already uses a private cache in `Library/upm-cache`; if you run Unity by hand, set `UPM_CACHE_ROOT` the same way.

**The build fails with a licence error.**
Batch-mode builds need an activated licence. Sign in to Unity Hub once and activate a Personal licence (Preferences > Licenses).

**Unity asks to upgrade the project.**
Only if you open it with a different editor version. A later 2020.3 patch is safe; jumping to 2021+ may need fixes in the TextMesh Pro and 2D packages.

**How do I reset my high score?**
In the editor: Edit > Clear All PlayerPrefs. In the browser: clear the site data for the page.

**The rope grabbed something that isn't a tree or an island.**
The click accepts any collider, including the floor, kunai and invisible trigger zones. Click again to let go. See [limitations](implementation.md#limitations).

**My high score didn't save.**
It is saved when a run ends by losing. Leaving through the pause menu doesn't save it.

**Can I play with a keyboard only?**
No: aiming the rope needs the mouse. Esc pauses and resumes.
