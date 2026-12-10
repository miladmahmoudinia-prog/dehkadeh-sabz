using UnityEngine;
using UnityEngine.EventSystems;

namespace DehkadehSabz.Client.Farming
{
    /// <summary>
    /// Tap an empty plot to plant the selected crop; tap a mature plot to harvest.
    /// Place on a scene manager and assign the camera, crop and local inventory.
    /// Plot GameObjects must have a Collider.
    /// </summary>
    public sealed class CropPlotInteractionController : MonoBehaviour
    {
        [SerializeField] private UnityEngine.Camera inputCamera;
        [SerializeField] private CropDefinition selectedCrop;
        [SerializeField] private LocalInventory inventory;
        [SerializeField] private LayerMask plotLayerMask = ~0;
        [SerializeField, Min(1f)] private float tapMovementThreshold = 24f;
        [SerializeField, Min(1f)] private float rayDistance = 250f;

        private Vector2 pointerDownPosition;

        private void Awake()
        {
            if (inputCamera == null)
                inputCamera = UnityEngine.Camera.main;
        }

        private void Update()
        {
            if (inputCamera == null) inputCamera = UnityEngine.Camera.main;

            if (Input.touchCount > 0)
            {
                Touch touch = Input.GetTouch(0);
                if (touch.phase == TouchPhase.Began)
                    pointerDownPosition = touch.position;
                else if (touch.phase == TouchPhase.Ended &&
                         Vector2.Distance(pointerDownPosition, touch.position) <= tapMovementThreshold)
                    TryInteract(touch.position);
                return;
            }

            if (Input.GetMouseButtonDown(0))
                pointerDownPosition = Input.mousePosition;

            if (Input.GetMouseButtonUp(0) &&
                Vector2.Distance(pointerDownPosition, Input.mousePosition) <= tapMovementThreshold)
                TryInteract(Input.mousePosition);
        }

        public void Configure(UnityEngine.Camera camera, CropDefinition crop, LocalInventory localInventory, LayerMask layers)
        {
            inputCamera = camera;
            selectedCrop = crop;
            inventory = localInventory;
            plotLayerMask = layers;
        }

        public void SelectCrop(CropDefinition crop)
        {
            selectedCrop = crop;
        }

        private void TryInteract(Vector2 screenPosition)
        {
            if (EventSystem.current != null)
            {
                int pointerId = Input.touchCount > 0 ? Input.GetTouch(0).fingerId : -1;
                if (EventSystem.current.IsPointerOverGameObject(pointerId)) return;
            }

            if (inputCamera == null || inventory == null)
                return;

            Ray ray = inputCamera.ScreenPointToRay(screenPosition);
            if (!Physics.Raycast(ray, out RaycastHit hit, rayDistance, plotLayerMask))
                return;

            CropPlot plot = hit.collider.GetComponentInParent<CropPlot>();
            if (plot == null)
                return;

            if (!plot.IsPlanted)
            {
                if (selectedCrop == null)
                    return;

                if (!plot.TryPlant(selectedCrop))
                    return;

                Debug.Log("کاشت انجام شد: " + selectedCrop.DisplayName, plot);
                return;
            }

            if (!plot.IsReadyToHarvest)
                return;

            if (plot.TryHarvest(out int amount))
            {
                inventory.Add(plot.LastHarvestCropId, amount);
                Debug.Log("برداشت انجام شد: " + amount, plot);
            }
        }

    }
}
