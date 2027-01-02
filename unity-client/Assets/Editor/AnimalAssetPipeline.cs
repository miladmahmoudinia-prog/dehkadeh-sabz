using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Animations;
using UnityEngine;
using DehkadehSabz.Client.Animals;

namespace DehkadehSabz.Editor
{
    /// <summary>
    /// Converts Blender-exported FBX animation takes into Unity controllers and Resources prefabs.
    /// </summary>
    public static class AnimalAssetPipeline
    {
        private const string Root = "Assets/Art/Models/Animals";
        private const string Generated = Root + "/Generated";
        private const string Controllers = Root + "/Controllers";
        private const string Resources = Root + "/Resources/Animals";

        public static void BuildPrefabs()
        {
            AssetDatabase.Refresh(ImportAssetOptions.ForceSynchronousImport);
            EnsureFolder(Root);
            EnsureFolder(Controllers);
            EnsureFolder(Root + "/Resources");
            EnsureFolder(Resources);

            BuildAnimal("Cow", "cow_animated.fbx", "Cow_Idle", "Cow_Walk", "Cow_Eat", "Eat");
            BuildAnimal("Chicken", "chicken_animated.fbx", "Chicken_Idle", "Chicken_Walk", "Chicken_Peck", "Eat");
            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();
            Debug.Log("Animal FBX import, Animator Controllers, and prefabs are ready.");
        }

        private static void BuildAnimal(string animal, string fbxFile,
            string idleName, string walkName, string thirdName, string thirdTrigger)
        {
            string fbxPath = Generated + "/" + fbxFile;
            if (!File.Exists(fbxPath))
                throw new FileNotFoundException("Generated animal FBX is missing: " + fbxPath);

            ModelImporter importer = AssetImporter.GetAtPath(fbxPath) as ModelImporter;
            if (importer == null)
                throw new InvalidOperationException("Unity did not recognize the animal FBX: " + fbxPath);
            importer.animationType = ModelImporterAnimationType.Generic;
            importer.importAnimation = true;
            importer.SaveAndReimport();

            GameObject model = AssetDatabase.LoadAssetAtPath<GameObject>(fbxPath);
            AnimationClip[] clips = AssetDatabase.LoadAllAssetsAtPath(fbxPath)
                .OfType<AnimationClip>()
                .Where(c => c != null && !c.name.StartsWith("__preview__", StringComparison.OrdinalIgnoreCase))
                .ToArray();

            AnimationClip idle = FindClip(clips, idleName, "Idle");
            AnimationClip walk = FindClip(clips, walkName, "Walk");
            AnimationClip third = FindClip(clips, thirdName, thirdTrigger == "Eat" ? "Eat" : "Peck");
            if (model == null || idle == null || walk == null || third == null)
                throw new InvalidOperationException("Missing model or animation clips for " + animal +
                    ". Imported clips: " + string.Join(", ", clips.Select(c => c.name)));

            string controllerPath = Controllers + "/" + animal + ".controller";
            AnimatorController controller = AnimatorController.CreateAnimatorControllerAtPath(controllerPath);
            controller.AddParameter("Walk", AnimatorControllerParameterType.Trigger);
            controller.AddParameter("Eat", AnimatorControllerParameterType.Trigger);
            controller.AddParameter("Idle", AnimatorControllerParameterType.Trigger);

            AnimatorStateMachine machine = controller.layers[0].stateMachine;
            AnimatorState idleState = machine.AddState("Idle");
            AnimatorState walkState = machine.AddState("Walk");
            AnimatorState thirdState = machine.AddState(animal == "Cow" ? "Eat" : "Peck");
            idleState.motion = idle;
            walkState.motion = walk;
            thirdState.motion = third;
            machine.defaultState = idleState;

            AddTriggerTransition(machine, walkState, "Walk");
            AddTriggerTransition(machine, thirdState, thirdTrigger);
            AddTriggerTransition(machine, idleState, "Idle");

            GameObject instance = PrefabUtility.InstantiatePrefab(model) as GameObject;
            if (instance == null)
                throw new InvalidOperationException("Could not instantiate imported FBX model: " + fbxPath);
            instance.name = animal + "_Animated";
            Animator animator = instance.GetComponent<Animator>();
            if (animator == null) animator = instance.AddComponent<Animator>();
            animator.runtimeAnimatorController = controller;
            animator.applyRootMotion = false;
            if (instance.GetComponent<FarmAnimalController>() == null)
                instance.AddComponent<FarmAnimalController>();

            string prefabPath = Resources + "/" + animal + "_Animated.prefab";
            PrefabUtility.SaveAsPrefabAsset(instance, prefabPath);
            UnityEngine.Object.DestroyImmediate(instance);
            Debug.Log(animal + " prefab created with clips: " +
                idle.name + ", " + walk.name + ", " + third.name);
        }

        private static AnimationClip FindClip(AnimationClip[] clips, string exact, string fallback)
        {
            return clips.FirstOrDefault(c => string.Equals(c.name, exact, StringComparison.OrdinalIgnoreCase))
                ?? clips.FirstOrDefault(c => c.name.IndexOf(fallback, StringComparison.OrdinalIgnoreCase) >= 0);
        }

        private static void AddTriggerTransition(AnimatorStateMachine machine, AnimatorState destination, string trigger)
        {
            AnimatorStateTransition transition = machine.AddAnyStateTransition(destination);
            transition.hasExitTime = false;
            transition.duration = 0.08f;
            transition.canTransitionToSelf = false;
            transition.AddCondition(AnimatorConditionMode.If, 0f, trigger);
        }

        private static void EnsureFolder(string path)
        {
            if (AssetDatabase.IsValidFolder(path)) return;
            string parent = Path.GetDirectoryName(path).Replace("\\", "/");
            string folder = Path.GetFileName(path);
            if (!AssetDatabase.IsValidFolder(parent)) EnsureFolder(parent);
            AssetDatabase.CreateFolder(parent, folder);
        }
    }
}