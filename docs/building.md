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

This runs Unity in batch mode with `-executeMethod WebGLBuild.Build`, which:

- sets the product name to "Escape from Edo",
- uses **Brotli** compression with the **decompression fallback** turned on, so the build loads on any static host even if it doesn't send `Content-Encoding: br` (if your host does send the right headers you can turn the fallback off for slightly faster loads),
- builds the three scenes into `webgl/` and writes the log to `build.log`.

In the editor, the same build is under **Build > WebGL (Brotli)**.

Test it locally with any static server, for example:

```powershell
python -m http.server 8000 --directory webgl
```

Then open http://localhost:8000. Opening `index.html` straight from disk won't work.

## Deploying

`deploy/deployer.json` describes the app for the shared deployer: type `webgl`, static files from `webgl/`, health check `/index.html`, no API keys. Commit `webgl/` once it's built (use Git LFS if it grows past ~50 MB) and set `build_committed` to `true` in the manifest.
