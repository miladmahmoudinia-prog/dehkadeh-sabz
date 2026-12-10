using System.Collections.Generic;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;
using DehkadehSabz.Client.Farming;

namespace DehkadehSabz.Client.World
{
    /// <summary>
    /// Builds the first real gameplay loop on top of the village scene:
    /// choose a crop, tap a plot, wait for growth, harvest, and see inventory.
    /// The local economy is intentionally a prototype until server RPCs exist.
    /// </summary>
    public sealed class VillageGameplayBootstrap : MonoBehaviour
    {
        [SerializeField] private float testGrowthSeconds = 120f;
        private CropPlotInteractionController interaction;
        private LocalInventory inventory;
        private Text inventoryText;
        private Text selectedText;
        private CropDefinition selectedCrop;
        private readonly List<CropDefinition> crops = new List<CropDefinition>();

        private void Start()
        {
            BuildCropCatalog();
            BuildPlots();
            BuildInputAndInventory();
            BuildHud();
        }

        private void BuildCropCatalog()
        {
            crops.Add(CreateCrop("rice", "RICE", new Color(0.35f, 0.70f, 0.25f), 1, 4));
            crops.Add(CreateCrop("tea", "TEA", new Color(0.18f, 0.48f, 0.20f), 2, 5));
            crops.Add(CreateCrop("orange", "ORANGE", new Color(0.95f, 0.48f, 0.08f), 1, 3));
            selectedCrop = crops[0];
        }

        private CropDefinition CreateCrop(string id, string label, Color color, int minYield, int maxYield)
        {
            GameObject[] stages = new GameObject[4];
            for (int i = 0; i < stages.Length; i++)
            {
                GameObject template = new GameObject(id + "_Stage_" + i);
                float growth = 0.55f + i * 0.24f;
                Material leaf = new Material(Shader.Find("Universal Render Pipeline/Lit") ?? Shader.Find("Standard"));
                leaf.color = Color.Lerp(color * 0.72f, color, 0.35f + i * 0.18f);
                Material stem = new Material(Shader.Find("Universal Render Pipeline/Lit") ?? Shader.Find("Standard"));
                stem.color = new Color(0.20f, 0.38f, 0.13f);

                int leafCount = id == "tea" ? 7 : (id == "orange" ? 5 : 6);
                for (int n = 0; n < leafCount; n++)
                {
                    float angle = n * (360f / leafCount);
                    float radians = angle * Mathf.Deg2Rad;
                    float height = 0.18f + (n % 3) * 0.12f;
                    GameObject blade = GameObject.CreatePrimitive(PrimitiveType.Capsule);
                    blade.name = id + "_Leaf";
                    blade.transform.SetParent(template.transform, false);
                    blade.transform.localPosition = new Vector3(Mathf.Cos(radians) * 0.13f, height * growth, Mathf.Sin(radians) * 0.13f);
                    blade.transform.localScale = new Vector3(0.075f * growth, (id == "rice" ? 0.48f : 0.34f) * growth, 0.045f * growth);
                    blade.transform.localRotation = Quaternion.Euler(0, angle, id == "rice" ? -28f : -12f);
                    blade.GetComponent<Renderer>().sharedMaterial = leaf;
                    Collider bladeCollider = blade.GetComponent<Collider>();
                    if (bladeCollider != null) Destroy(bladeCollider);
                }

                GameObject center = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
                center.name = id + "_Stem";
                center.transform.SetParent(template.transform, false);
                center.transform.localPosition = new Vector3(0, 0.22f * growth, 0);
                center.transform.localScale = new Vector3(0.045f, 0.25f * growth, 0.045f);
                center.GetComponent<Renderer>().sharedMaterial = stem;
                Collider centerCollider = center.GetComponent<Collider>();
                if (centerCollider != null) Destroy(centerCollider);

                if (id == "orange" && i >= 2)
                {
                    GameObject fruit = GameObject.CreatePrimitive(PrimitiveType.Sphere);
                    fruit.name = "Orange";
                    fruit.transform.SetParent(template.transform, false);
                    fruit.transform.localPosition = new Vector3(0.13f, 0.43f * growth, 0.03f);
                    fruit.transform.localScale = Vector3.one * 0.16f * growth;
                    Material orange = new Material(Shader.Find("Universal Render Pipeline/Lit") ?? Shader.Find("Standard"));
                    orange.color = new Color(1f, 0.48f, 0.08f);
                    fruit.GetComponent<Renderer>().sharedMaterial = orange;
                    Collider fruitCollider = fruit.GetComponent<Collider>();
                    if (fruitCollider != null) Destroy(fruitCollider);
                }

                template.SetActive(false);
                stages[i] = template;
            }

            CropDefinition definition = ScriptableObject.CreateInstance<CropDefinition>();
            definition.ConfigureRuntime(id, label, testGrowthSeconds, stages, minYield, maxYield);
            return definition;
        }

        private void BuildPlots()
        {
            for (int row = 0; row < 3; row++)
            for (int col = 0; col < 4; col++)
            {
                Vector3 position = new Vector3(-5.0f + col * 1.45f, 0.28f, -4.7f + row * 1.05f);
                GameObject plotObject = GameObject.CreatePrimitive(PrimitiveType.Cube);
                plotObject.name = "Farm Plot " + (row * 4 + col + 1);
                plotObject.transform.position = position;
                plotObject.transform.localScale = new Vector3(1.25f, 0.22f, 0.82f);
                plotObject.layer = LayerMask.NameToLayer("Default");
                Renderer plotRenderer = plotObject.GetComponent<Renderer>();
                Material soil = new Material(Shader.Find("Universal Render Pipeline/Lit") ?? Shader.Find("Standard"));
                soil.color = new Color(0.25f, 0.15f, 0.09f);
                plotRenderer.sharedMaterial = soil;

                CropPlot plot = plotObject.AddComponent<CropPlot>();
                plot.Initialize("plot_" + (row * 4 + col + 1));

                GameObject visual = new GameObject("Crop Visual Root");
                visual.transform.SetParent(plotObject.transform, false);
                visual.transform.localPosition = new Vector3(0f, 0.7f, 0f);
                CropPlotView view = plotObject.AddComponent<CropPlotView>();
                view.Configure(plot, visual.transform);
            }
        }

        private void BuildInputAndInventory()
        {
            GameObject systems = new GameObject("Village Gameplay Systems");
            inventory = systems.AddComponent<LocalInventory>();
            interaction = systems.AddComponent<CropPlotInteractionController>();
            interaction.Configure(UnityEngine.Camera.main, selectedCrop, inventory, LayerMask.GetMask("Default"));
        }

        private void BuildHud()
        {
            if (FindFirstObjectByType<EventSystem>() == null)
            {
                GameObject eventSystem = new GameObject("EventSystem");
                eventSystem.AddComponent<EventSystem>();
                eventSystem.AddComponent<StandaloneInputModule>();
            }

            GameObject canvasObject = new GameObject("Village HUD");
            Canvas canvas = canvasObject.AddComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            canvasObject.AddComponent<CanvasScaler>().uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            canvasObject.GetComponent<CanvasScaler>().referenceResolution = new Vector2(1920, 1080);
            canvasObject.GetComponent<CanvasScaler>().matchWidthOrHeight = 0.5f;
            canvasObject.AddComponent<GraphicRaycaster>();

            CreatePanel(canvas.transform, "Inventory Glass Panel", new Vector2(0.5f, 1f),
                new Vector2(0f, -42f), new Vector2(920f, 92f), new Color(0.10f, 0.19f, 0.13f, 0.88f));
            CreatePanel(canvas.transform, "Crop Selector Panel", new Vector2(1f, 0f),
                new Vector2(-245f, 72f), new Vector2(430f, 94f), new Color(0.10f, 0.19f, 0.13f, 0.82f));
            CreatePanel(canvas.transform, "Selected Crop Panel", new Vector2(0f, 0f),
                new Vector2(265f, 66f), new Vector2(500f, 92f), new Color(0.10f, 0.19f, 0.13f, 0.82f));
            inventoryText = CreateText(canvas.transform, "Inventory", "STORAGE  |  RICE: 0     TEA: 0     ORANGE: 0",
                new Vector2(0.5f, 1f), new Vector2(0f, -42f), new Vector2(850f, 70f), 28, TextAnchor.MiddleCenter);
            selectedText = CreateText(canvas.transform, "Selected Crop", "SELECTED: RICE  |  TAP AN EMPTY PLOT",
                new Vector2(0f, 0f), new Vector2(260f, 65f), new Vector2(460f, 70f), 26, TextAnchor.MiddleLeft);

            CreateButton(canvas.transform, "Rice", "برنج", new Vector2(1f, 0f), new Vector2(-390f, 72f), () => SelectCrop(0));
            CreateButton(canvas.transform, "Tea", "چای", new Vector2(1f, 0f), new Vector2(-250f, 72f), () => SelectCrop(1));
            CreateButton(canvas.transform, "Orange", "پرتقال", new Vector2(1f, 0f), new Vector2(-110f, 72f), () => SelectCrop(2));

            inventory.QuantityChanged += OnInventoryChanged;
        }

        private void SelectCrop(int index)
        {
            if (index < 0 || index >= crops.Count) return;
            selectedCrop = crops[index];
            interaction.SelectCrop(selectedCrop);
            selectedText.text = "SELECTED: " + selectedCrop.DisplayName.ToUpperInvariant() + "  |  TAP AN EMPTY PLOT";
        }

        private void OnInventoryChanged(string itemId, int amount)
        {
            inventoryText.text = "STORAGE  |  RICE: " + inventory.GetQuantity("rice") +
                "     TEA: " + inventory.GetQuantity("tea") +
                "     ORANGE: " + inventory.GetQuantity("orange");
        }

        private static void CreatePanel(Transform parent, string objectName, Vector2 anchor,
            Vector2 anchoredPosition, Vector2 size, Color color)
        {
            GameObject go = new GameObject(objectName);
            go.transform.SetParent(parent, false);
            RectTransform rect = go.AddComponent<RectTransform>();
            rect.anchorMin = anchor;
            rect.anchorMax = anchor;
            rect.anchoredPosition = anchoredPosition;
            rect.sizeDelta = size;
            Image image = go.AddComponent<Image>();
            image.color = color;
            image.raycastTarget = false;
        }

        private static Text CreateText(Transform parent, string objectName, string value,
            Vector2 anchor, Vector2 anchoredPosition, Vector2 size, int fontSize, TextAnchor alignment)
        {
            GameObject go = new GameObject(objectName);
            go.transform.SetParent(parent, false);
            RectTransform rect = go.AddComponent<RectTransform>();
            rect.anchorMin = anchor;
            rect.anchorMax = anchor;
            rect.anchoredPosition = anchoredPosition;
            rect.sizeDelta = size;
            Text text = go.AddComponent<Text>();
            text.font = Resources.GetBuiltinResource<Font>("Arial.ttf");
            text.text = value;
            text.fontSize = fontSize;
            text.alignment = alignment;
            text.color = Color.white;
            text.fontStyle = FontStyle.Bold;
            return text;
        }

        private static void CreateButton(Transform parent, string objectName, string label,
            Vector2 anchor, Vector2 anchoredPosition, UnityEngine.Events.UnityAction onClick)
        {
            GameObject go = new GameObject(objectName);
            go.transform.SetParent(parent, false);
            RectTransform rect = go.AddComponent<RectTransform>();
            rect.anchorMin = anchor;
            rect.anchorMax = anchor;
            rect.anchoredPosition = anchoredPosition;
            rect.sizeDelta = new Vector2(125f, 70f);

            Image image = go.AddComponent<Image>();
            image.color = new Color(0.12f, 0.25f, 0.16f, 0.94f);
            Button button = go.AddComponent<Button>();
            button.targetGraphic = image;
            button.onClick.AddListener(onClick);

            Text text = CreateText(go.transform, "Label", label, new Vector2(0.5f, 0.5f),
                Vector2.zero, new Vector2(115f, 60f), 25, TextAnchor.MiddleCenter);
            text.raycastTarget = false;
        }
    }
}