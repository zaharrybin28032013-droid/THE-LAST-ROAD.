using System.IO;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;

public static class LastRoadAndroidBuild
{
    public static void Build()
    {
        LastRoadSceneBuilder.Build();

        const string scenePath = "Assets/Scenes/Desert_Prototype.unity";
        const string outputDirectory = "build/Android";
        const string apkPath = outputDirectory + "/THE_LAST_ROAD.apk";

        Directory.CreateDirectory(outputDirectory);

        EditorBuildSettings.scenes = new[]
        {
            new EditorBuildSettingsScene(scenePath, true)
        };

        PlayerSettings.productName = "THE LAST ROAD";
        PlayerSettings.companyName = "Last Road Studio";
        PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.Android, "com.lastroad.game");
        PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
        PlayerSettings.Android.minSdkVersion = Android最低SdkVersion();
        PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;

        var options = new BuildPlayerOptions
        {
            scenes = new[] { scenePath },
            locationPathName = apkPath,
            target = BuildTarget.Android,
            options = BuildOptions.None
        };

        BuildReport report = BuildPipeline.BuildPlayer(options);
        if (report.summary.result != BuildResult.Succeeded)
            throw new System.Exception("Android build failed: " + report.summary.result);

        Debug.Log("THE LAST ROAD APK created: " + Path.GetFullPath(apkPath));
    }

    private static Android最低SdkVersion Android最低SdkVersion()
    {
        return Android最低SdkVersion.AndroidApiLevel23;
    }
}
