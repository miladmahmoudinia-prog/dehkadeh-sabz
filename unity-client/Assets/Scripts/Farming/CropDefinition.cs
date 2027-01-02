using UnityEngine;

namespace DehkadehSabz.Client.Farming
{
    /// <summary>
    /// Authoring data for a crop. Create one asset per crop in the Unity Editor.
    /// Keep stage prefabs lightweight and use shared materials/atlases where possible.
    /// </summary>
    [CreateAssetMenu(fileName = "CropDefinition", menuName = "Dehkadeh Sabz/Farming/Crop Definition")]
    public sealed class CropDefinition : ScriptableObject
    {
        [Header("Identity")]
        [SerializeField] private string cropId = "rice";
        [SerializeField] private string displayName = "برنج";

        [Header("Growth")]
        [Min(1f)]
        [SerializeField] private float growthDurationSeconds = 300f;

        [Tooltip("Visual prefabs ordered from planted to mature. Four stages are recommended.")]
        [SerializeField] private GameObject[] growthStagePrefabs = new GameObject[4];

        [Header("Harvest")]
        [Min(1)] [SerializeField] private int minimumYield = 1;
        [Min(1)] [SerializeField] private int maximumYield = 3;

        public void ConfigureRuntime(string id, string label, float growthSeconds, GameObject[] stagePrefabs, int minYield = 1, int maxYield = 3)
        {
            cropId = id;
            displayName = label;
            growthDurationSeconds = Mathf.Max(1f, growthSeconds);
            growthStagePrefabs = stagePrefabs;
            minimumYield = Mathf.Max(1, minYield);
            maximumYield = Mathf.Max(minimumYield, maxYield);
        }

        public string CropId => cropId;
        public string DisplayName => displayName;
        public float GrowthDurationSeconds => Mathf.Max(1f, growthDurationSeconds);
        public int StageCount => growthStagePrefabs == null ? 0 : growthStagePrefabs.Length;
        public int MinimumYield => Mathf.Max(1, minimumYield);
        public int MaximumYield => Mathf.Max(MinimumYield, maximumYield);

        public GameObject GetStagePrefab(int stage)
        {
            if (growthStagePrefabs == null || growthStagePrefabs.Length == 0)
                return null;

            return growthStagePrefabs[Mathf.Clamp(stage, 0, growthStagePrefabs.Length - 1)];
        }

#if UNITY_EDITOR
        private void OnValidate()
        {
            growthDurationSeconds = Mathf.Max(1f, growthDurationSeconds);
            minimumYield = Mathf.Max(1, minimumYield);
            maximumYield = Mathf.Max(minimumYield, maximumYield);
        }
#endif
    }
}
