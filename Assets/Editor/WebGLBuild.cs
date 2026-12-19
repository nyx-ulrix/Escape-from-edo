using UnityEditor;
using UnityEngine;

// Command-line WebGL build:
//   Unity.exe -batchmode -quit -projectPath . -executeMethod WebGLBuild.Build -logFile build.log
// Output goes to webgl/ (Brotli-compressed, with decompression fallback so any static host works).
public static class WebGLBuild
{
    [MenuItem("Build/WebGL (Brotli)")]
    public static void Build()
    {
        PlayerSettings.productName = "Escape from Edo";
        PlayerSettings.WebGL.compressionFormat = WebGLCompressionFormat.Brotli;
        // fallback adds a JS decompressor so the build loads even if the server
        // doesn't send Content-Encoding: br headers
        PlayerSettings.WebGL.decompressionFallback = true;
        // the UI was laid out at 1920x1080, so keep the web canvas 16:9
        PlayerSettings.defaultWebScreenWidth = 960;
        PlayerSettings.defaultWebScreenHeight = 540;

        var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions
        {
            scenes = new[] { "Assets/Scenes/Main Menu.unity", "Assets/Scenes/Game.unity", "Assets/Scenes/Tutorial.unity" },
            locationPathName = "webgl",
            target = BuildTarget.WebGL,
            options = BuildOptions.None,
        });
        Debug.Log("WebGL build: " + report.summary.result + ", " + report.summary.totalSize + " bytes");
        if (report.summary.result != UnityEditor.Build.Reporting.BuildResult.Succeeded)
            EditorApplication.Exit(1);
    }
}
