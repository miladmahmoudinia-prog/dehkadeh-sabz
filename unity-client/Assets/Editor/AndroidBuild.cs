using System.IO;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
using DehkadehSabz.Client.World;
using DehkadehSabz.Client.Core.Bootstrap;
using DehkadehSabz.Client.Core.Quality;

namespace DehkadehSabz.Editor
{
    public static class AndroidBuild
    {
        private const string ScenePath = "Assets/Scenes/VillagePrototype.unity";

        public static void Build()
        {
            AnimalAssetPipeline.BuildPrefabs();
            Directory.CreateDirectory("Assets/Scenes");
            Scene scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            GameObject root = new GameObject("Dehkadeh Sabz - Village");
            root.AddComponent<GameBootstrap>();
            root.AddComponent<DeviceQualityController>();
            root.AddComponent<VillagePrototypeBootstrap>();
            root.AddComponent<VillageGameplayBootstrap>();
            EditorSceneManager.SaveScene(scene, ScenePath);

            EditorBuildSettings.scenes = new[]
            {
                new EditorBuildSettingsScene(ScenePath, true)
            };

            PlayerSettings.productName = "دهکده سبز";
            PlayerSettings.companyName = "Dehkadeh Sabz Studio";
            PlayerSettings.applicationIdentifier = "ir.dehkadehsabz.game";
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
            PlayerSettings.allowedAutorotateToPortrait = false;
            PlayerSettings.allowedAutorotateToPortraitUpsideDown = false;
            PlayerSettings.allowedAutorotateToLandscapeLeft = true;
            PlayerSettings.allowedAutorotateToLandscapeRight = true;
            PlayerSettings.SetScriptingBackend(BuildTargetGroup.Android, ScriptingImplementation.IL2CPP);
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;

            EditorUserBuildSettings.buildAppBundle = false;
            string output = System.Environment.GetEnvironmentVariable("UNITY_ANDROID_OUTPUT");
            if (string.IsNullOrEmpty(output)) output = "Build/Android/dehkadeh-sabz.apk";
            Directory.CreateDirectory(Path.GetDirectoryName(output));

            BuildPlayerOptions options = new BuildPlayerOptions
            {
                scenes = new[] { ScenePath },
                locationPathName = output,
                target = BuildTarget.Android,
                options = BuildOptions.None
            };
            BuildReport report = BuildPipeline.BuildPlayer(options);
            if (report.summary.result != BuildResult.Succeeded)
                throw new System.Exception("Android build failed: " + report.summary.result);
            Debug.Log("Android APK created: " + output);
        }
    }
}
