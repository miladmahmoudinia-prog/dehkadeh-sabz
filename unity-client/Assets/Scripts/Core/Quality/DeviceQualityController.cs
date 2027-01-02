using UnityEngine;

namespace DehkadehSabz.Client.Core.Quality
{
    public enum DeviceQualityTier
    {
        Low,
        Medium,
        High
    }

    [System.Serializable]
    public sealed class QualityTierSettings
    {
        public DeviceQualityTier tier;
        [Range(30, 60)] public int targetFrameRate = 30;
        [Min(0f)] public float shadowDistance = 12f;
        [Range(0.5f, 2f)] public float lodBias = 0.8f;
        [Range(0, 8)] public int antiAliasing = 0;
    }

    /// <summary>
    /// Applies conservative runtime graphics settings. Profiles should be
    /// tuned with real-device profiling, not selected by RAM alone.
    /// </summary>
    public sealed class DeviceQualityController : MonoBehaviour
    {
        [SerializeField] private DeviceQualityTier startupTier = DeviceQualityTier.Low;
        [SerializeField] private QualityTierSettings[] profiles =
        {
            new QualityTierSettings { tier = DeviceQualityTier.Low, targetFrameRate = 30, shadowDistance = 8f, lodBias = 0.65f, antiAliasing = 0 },
            new QualityTierSettings { tier = DeviceQualityTier.Medium, targetFrameRate = 30, shadowDistance = 18f, lodBias = 1f, antiAliasing = 2 },
            new QualityTierSettings { tier = DeviceQualityTier.High, targetFrameRate = 60, shadowDistance = 30f, lodBias = 1.35f, antiAliasing = 4 }
        };

        public DeviceQualityTier CurrentTier { get; private set; }

        private void Awake()
        {
            Apply(startupTier);
        }

        public void Apply(DeviceQualityTier tier)
        {
            QualityTierSettings settings = FindSettings(tier);
            if (settings == null)
            {
                Debug.LogWarning("No graphics profile configured for " + tier, this);
                return;
            }

            CurrentTier = tier;
            Application.targetFrameRate = settings.targetFrameRate;
            QualitySettings.vSyncCount = 0;
            QualitySettings.shadowDistance = settings.shadowDistance;
            QualitySettings.lodBias = settings.lodBias;
            QualitySettings.antiAliasing = settings.antiAliasing;
        }

        private QualityTierSettings FindSettings(DeviceQualityTier tier)
        {
            if (profiles == null) return null;
            for (int i = 0; i < profiles.Length; i++)
            {
                if (profiles[i] != null && profiles[i].tier == tier)
                    return profiles[i];
            }
            return null;
        }
    }
}
