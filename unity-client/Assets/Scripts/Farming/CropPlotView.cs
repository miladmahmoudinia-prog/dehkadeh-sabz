using UnityEngine;

namespace DehkadehSabz.Client.Farming
{
    /// <summary>
    /// Displays the current crop growth-stage prefab. Assign a lightweight
    /// visual root and stage prefabs on CropDefinition assets in the Editor.
    /// </summary>
    [DisallowMultipleComponent]
    public sealed class CropPlotView : MonoBehaviour
    {
        [SerializeField] private CropPlot plot;
        [SerializeField] private Transform visualRoot;

        private GameObject currentVisual;
        private CropDefinition displayedCrop;
        private int displayedStage = int.MinValue;

        public void Configure(CropPlot cropPlot, Transform root)
        {
            plot = cropPlot;
            visualRoot = root;
        }

        private void Awake()
        {
            if (plot == null)
                plot = GetComponent<CropPlot>();
        }

        private void OnEnable()
        {
            if (plot != null)
                plot.StateChanged += Refresh;

            Refresh(plot);
        }

        private void OnDisable()
        {
            if (plot != null)
                plot.StateChanged -= Refresh;
        }

        private void Update()
        {
            if (plot != null && (plot.Crop != displayedCrop || plot.GrowthStage != displayedStage))
                Refresh(plot);
        }

        private void Refresh(CropPlot changedPlot)
        {
            if (changedPlot == null)
                return;

            displayedCrop = changedPlot.Crop;
            displayedStage = changedPlot.GrowthStage;

            if (currentVisual != null)
                Destroy(currentVisual);

            currentVisual = null;
            if (!changedPlot.IsPlanted || visualRoot == null)
                return;

            GameObject prefab = changedPlot.Crop.GetStagePrefab(changedPlot.GrowthStage);
            if (prefab != null)
            {
                currentVisual = Instantiate(prefab, visualRoot, false);
                currentVisual.SetActive(true);
            }
        }
    }
}
