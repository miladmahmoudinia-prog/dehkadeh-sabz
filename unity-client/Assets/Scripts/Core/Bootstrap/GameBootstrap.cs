using UnityEngine;

namespace DehkadehSabz.Client.Core.Bootstrap
{
    /// <summary>
    /// Minimal application bootstrap. Gameplay state and economy must be owned
    /// by dedicated services; this component only configures the Unity runtime.
    /// </summary>
    public sealed class GameBootstrap : MonoBehaviour
    {
        [SerializeField, Range(30, 120)]
        private int targetFrameRate = 60;

        private void Awake()
        {
            Application.targetFrameRate = targetFrameRate;
            Application.sleepTimeout = SleepTimeout.NeverSleep;
            QualitySettings.vSyncCount = 0;
        }
    }
}
