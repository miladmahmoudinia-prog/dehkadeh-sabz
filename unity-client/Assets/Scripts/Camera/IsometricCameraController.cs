using UnityEngine;

namespace DehkadehSabz.Client.Camera
{
    /// <summary>
    /// Lightweight orthographic camera controls using Unity's built-in input.
    /// Project Settings > Player > Active Input Handling must include Input Manager.
    /// </summary>
    [DisallowMultipleComponent]
    public sealed class IsometricCameraController : MonoBehaviour
    {
        [SerializeField] private UnityEngine.Camera targetCamera;
        [SerializeField, Min(0.1f)] private float minimumZoom = 5f;
        [SerializeField, Min(0.1f)] private float maximumZoom = 12f;
        [SerializeField, Min(0.1f)] private float zoomSensitivity = 0.02f;
        [SerializeField] private float dragSensitivity = 1f;

        private Vector2 previousPointerPosition;
        private float previousPinchDistance;

        private void Awake()
        {
            if (targetCamera == null)
                targetCamera = GetComponent<UnityEngine.Camera>();

            if (targetCamera == null)
                targetCamera = UnityEngine.Camera.main;

            if (targetCamera != null && !targetCamera.orthographic)
                Debug.LogWarning("IsometricCameraController expects an orthographic camera.", this);
        }

        private void Update()
        {
            if (targetCamera == null || !targetCamera.orthographic)
                return;

            if (Input.touchCount > 0)
                HandleTouchInput();
            else
                HandleMouseInput();
        }

        private void HandleTouchInput()
        {
            if (Input.touchCount == 1)
            {
                Touch touch = Input.GetTouch(0);
                if (touch.phase == TouchPhase.Began)
                    previousPointerPosition = touch.position;
                else if (touch.phase == TouchPhase.Moved)
                {
                    Pan(touch.position - previousPointerPosition);
                    previousPointerPosition = touch.position;
                }
                previousPinchDistance = 0f;
                return;
            }

            if (Input.touchCount < 2)
                return;

            Touch first = Input.GetTouch(0);
            Touch second = Input.GetTouch(1);
            float currentDistance = Vector2.Distance(first.position, second.position);

            if (previousPinchDistance > 0f)
                Zoom((previousPinchDistance - currentDistance) * zoomSensitivity);

            previousPinchDistance = currentDistance;
        }

        private void HandleMouseInput()
        {
            if (Input.GetMouseButtonDown(0))
                previousPointerPosition = Input.mousePosition;

            if (Input.GetMouseButton(0))
            {
                Vector2 current = Input.mousePosition;
                if (previousPointerPosition != Vector2.zero)
                    Pan(current - previousPointerPosition);
                previousPointerPosition = current;
            }

            if (Input.GetMouseButtonUp(0))
                previousPointerPosition = Vector2.zero;

            float scroll = Input.mouseScrollDelta.y;
            if (Mathf.Abs(scroll) > 0.001f)
                Zoom(-scroll * 0.5f);
        }

        private void Pan(Vector2 screenDelta)
        {
            float worldUnitsPerPixel = (targetCamera.orthographicSize * 2f) / Mathf.Max(1, Screen.height);
            Vector3 right = targetCamera.transform.right;
            Vector3 forward = targetCamera.transform.forward;
            right.y = 0f;
            forward.y = 0f;
            right.Normalize();
            forward.Normalize();

            Vector3 movement = (-right * screenDelta.x - forward * screenDelta.y)
                               * worldUnitsPerPixel * dragSensitivity;
            transform.position += movement;
        }

        private void Zoom(float delta)
        {
            targetCamera.orthographicSize = Mathf.Clamp(
                targetCamera.orthographicSize + delta,
                minimumZoom,
                maximumZoom);
        }
    }
}
