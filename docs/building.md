# Building and deploying

## Requirements

- Unity Hub with editor **2020.3.26f1** (changeset `7298b473bc1a`) and the **WebGL Build Support** module. Any later 2020.3 LTS patch should also work; Unity will offer to upgrade the project.
- An activated Unity licence (a free Personal licence is fine), which needs a signed-in Unity account in Hub.

Install the editor and module from Hub (Installs > Install Editor > Archive, 2020.3.26f1, tick WebGL Build Support), or from the command line once Hub is installed:

```powershell
& "C:\Program Files\Unity Hub\Unity Hub.exe" -- --headless install --version 2020.3.26f1 --changeset 7298b473bc1a --module webgl
```

## Open in the editor

1. Hub > Projects > Add, then pick this folder.
2. The first import builds `Library/` (a few minutes).
3. Open `Assets/Scenes/Main Menu.unity` and press Play. Always start from the main menu: the game scene reads its difficulty from `PlayerPrefs`.

## WebGL build

From the repo root:

```powershell
.\build-webgl.ps1
```

This runs Unity in batch mode with `-executeMethod WebGLBuild.Build`. The script waits for Unity to exit (it's a GUI-subsystem program, so a plain `& Unity.exe` returns at once). It also points `UPM_CACHE_ROOT` at `Library/upm-cache`, because the shared package cache under `%LOCALAPPDATA%` can fail with `EPERM` when another Unity process holds it. The build method:

- sets the product name to "Escape from Edo",
- uses **Brotli** compression with the **decompression fallback** turned on, so the build loads on any static host even if it doesn't send `Content-Encoding: br` (if your host does send the right headers you can turn the fallback off for slightly faster loads),
- sets the web canvas to 960×540 (16:9, matching the UI's 1920×1080 reference layout),
- builds the three scenes into `webgl/` and writes the log to `build.log`.

In the editor, the same build is under **Build > WebGL (Brotli)**.

Test it locally with any static server, for example:

```powershell
python -m http.server 8000 --directory webgl
```

Then open http://localhost:8000. Opening `index.html` straight from disk won't work.

## Deploying

The live build is at https://edo.liewjiaen.com. `deploy/deployer.json` describes the app for the shared deployer: type `webgl`, static files from `webgl/`, health check `/index.html`, no API keys. The built `webgl/` (about 7 MB) is committed. After a rebuild, commit it again (use Git LFS if it ever grows past ~50 MB).
