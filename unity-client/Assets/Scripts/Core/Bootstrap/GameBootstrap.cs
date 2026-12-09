using UnityEngine;

namespace DehkadehSabz.Client.Core.Bootstrap
{
    /// <summary>
    /// Minimal application bootstrap. Runtime frame rate is owned by
    /// DeviceQualityController so scene component execution order cannot
    /// override the selected Low/Medium/High profile.
    /// </summary>
    public sealed class GameBootstrap : MonoBehaviour
    {
        private void Awake()
        {
            Application.sleepTimeout = SleepTimeout.NeverSleep;
            QualitySettings.vSyncCount = 0;
        }
    }
}
