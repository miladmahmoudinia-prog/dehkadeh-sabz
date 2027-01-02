using System;
using UnityEngine;

namespace DehkadehSabz.Client.Farming
{
    [Serializable]
    public struct CropPlotSaveData
    {
        public string PlotId;
        public string CropId;
        public long PlantedAtUnixSeconds;
    }

    /// <summary>
    /// Local vertical-slice crop state. In the online game, the server must
    /// validate planting time, ownership and harvest rewards; this client state
    /// is only a presentation/prototype representation.
    /// </summary>
    public sealed class CropPlot : MonoBehaviour
    {
        [SerializeField] private string plotId;
        [SerializeField] private CropDefinition crop;
        [SerializeField] private long plantedAtUnixSeconds;
        private string lastHarvestCropId;

        public string PlotId => plotId;
        public CropDefinition Crop => crop;
        public string LastHarvestCropId => lastHarvestCropId;
        public bool IsPlanted => crop != null && plantedAtUnixSeconds > 0;
        public float GrowthProgress01
        {
            get
            {
                if (!IsPlanted) return 0f;
                double elapsed = Math.Max(0d, DateTimeOffset.UtcNow.ToUnixTimeSeconds() - plantedAtUnixSeconds);
                return Mathf.Clamp01((float)(elapsed / crop.GrowthDurationSeconds));
            }
        }

        public bool IsReadyToHarvest => IsPlanted && GrowthProgress01 >= 1f;

        public int GrowthStage
        {
            get
            {
                if (!IsPlanted) return -1;
                int count = Mathf.Max(1, crop.StageCount);
                return Mathf.Min(count - 1, Mathf.FloorToInt(GrowthProgress01 * count));
            }
        }

        public event Action<CropPlot> StateChanged;

        public void Initialize(string stablePlotId)
        {
            plotId = stablePlotId;
        }

        public bool TryPlant(CropDefinition definition)
        {
            if (IsPlanted || definition == null)
                return false;

            crop = definition;
            plantedAtUnixSeconds = DateTimeOffset.UtcNow.ToUnixTimeSeconds();
            StateChanged?.Invoke(this);
            return true;
        }

        public bool TryHarvest(out int amount)
        {
            amount = 0;
            if (!IsReadyToHarvest)
                return false;

            lastHarvestCropId = crop.CropId;
            amount = UnityEngine.Random.Range(crop.MinimumYield, crop.MaximumYield + 1);
            crop = null;
            plantedAtUnixSeconds = 0;
            StateChanged?.Invoke(this);
            return true;
        }

        public CropPlotSaveData CaptureSaveData()
        {
            return new CropPlotSaveData
            {
                PlotId = plotId,
                CropId = IsPlanted ? crop.CropId : string.Empty,
                PlantedAtUnixSeconds = IsPlanted ? plantedAtUnixSeconds : 0
            };
        }

        /// <summary>
        /// Restore after resolving CropId through the local content catalog.
        /// Never accept this client payload as authoritative online state.
        /// </summary>
        public void Restore(CropPlotSaveData data, CropDefinition resolvedCrop)
        {
            if (!string.Equals(data.PlotId, plotId, StringComparison.Ordinal))
                return;

            if (string.IsNullOrEmpty(data.CropId) || resolvedCrop == null ||
                !string.Equals(data.CropId, resolvedCrop.CropId, StringComparison.Ordinal))
            {
                crop = null;
                plantedAtUnixSeconds = 0;
            }
            else
            {
                crop = resolvedCrop;
                plantedAtUnixSeconds = Math.Max(1L, data.PlantedAtUnixSeconds);
            }

            StateChanged?.Invoke(this);
        }

#if UNITY_EDITOR
        private void OnValidate()
        {
            if (string.IsNullOrWhiteSpace(plotId))
                plotId = gameObject.name;
        }
#endif
    }
}
