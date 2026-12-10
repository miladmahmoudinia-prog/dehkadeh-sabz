using UnityEngine;
using DehkadehSabz.Client.Camera;
using DehkadehSabz.Client.Animals;

namespace DehkadehSabz.Client.World
{
    /// <summary>
    /// Creates a lightweight first playable-looking village block from Unity primitives.
    /// These are greybox/prototype meshes; production art will replace them with authored assets.
    /// </summary>
    public sealed class VillagePrototypeBootstrap : MonoBehaviour
    {
        [SerializeField] private bool buildOnStart = true;
        private Transform worldRoot;

        private void Start()
        {
            if (buildOnStart) BuildVillage();
        }

        [ContextMenu("Build Prototype Village")]
        public void BuildVillage()
        {
            if (worldRoot != null) Destroy(worldRoot.gameObject);
            worldRoot = new GameObject("Generated Village").transform;
            worldRoot.SetParent(transform, false);

            Material grass = Mat("Grass", new Color(0.30f, 0.53f, 0.27f));
            Material path = Mat("Warm earth path", new Color(0.58f, 0.43f, 0.29f));
            Material soil = Mat("Rich soil", new Color(0.30f, 0.19f, 0.12f));
            Material crop = Mat("Young crops", new Color(0.35f, 0.66f, 0.25f));
            Material wood = Mat("Wood", new Color(0.34f, 0.20f, 0.11f));
            Material plaster = Mat("Warm plaster", new Color(0.86f, 0.78f, 0.62f));
            Material roof = Mat("Terracotta roof", new Color(0.55f, 0.20f, 0.12f));
            Material water = Mat("River water", new Color(0.16f, 0.48f, 0.57f));
            Material leaf = Mat("Tree leaves", new Color(0.20f, 0.43f, 0.18f));
            Material stone = Mat("Stone", new Color(0.42f, 0.43f, 0.39f));

            Make(PrimitiveType.Plane, "Village meadow", new Vector3(0, -0.12f, 0), new Vector3(4, 1, 4), grass);
            Make(PrimitiveType.Cube, "Village lane", new Vector3(0, 0.015f, -1.0f), new Vector3(18, 0.06f, 1.4f), path);
            Make(PrimitiveType.Cube, "Caspian stream", new Vector3(0, -0.005f, 6.3f), new Vector3(18, 0.08f, 2.2f), water);

            // A compact set of crop plots in front of the farmhouse.
            for (int row = 0; row < 3; row++)
            for (int col = 0; col < 4; col++)
            {
                float x = -5.0f + col * 1.45f;
                float z = -4.7f + row * 1.05f;
                Make(PrimitiveType.Cube, "Crop plot", new Vector3(x, 0.12f, z), new Vector3(1.25f, 0.22f, 0.82f), soil);
                for (int plant = 0; plant < 4; plant++)
                {
                    float px = x - 0.42f + plant * 0.28f;
                    Make(PrimitiveType.Capsule, "Crop sprout", new Vector3(px, 0.38f, z), new Vector3(0.10f, 0.22f, 0.10f), crop);
                }
            }

            BuildHouse(new Vector3(1.0f, 0, 1.5f), plaster, wood, roof);
            BuildBarn(new Vector3(6.0f, 0, -1.8f), wood, roof);
            BuildTree(new Vector3(-7.0f, 0, 1.8f), wood, leaf);
            BuildTree(new Vector3(-8.2f, 0, -2.0f), wood, leaf);
            BuildTree(new Vector3(8.0f, 0, 2.6f), wood, leaf);
            BuildTree(new Vector3(5.8f, 0, 4.0f), wood, leaf);

            // Stone edging and a simple wooden footbridge.
            for (int i = 0; i < 10; i++)
            {
                float x = -7.5f + i * 1.65f;
                Make(PrimitiveType.Cube, "River bank stone", new Vector3(x, 0.08f, 5.05f), new Vector3(0.7f, 0.22f, 0.35f), stone);
            }
            Make(PrimitiveType.Cube, "Footbridge deck", new Vector3(0, 0.22f, 6.3f), new Vector3(2.6f, 0.18f, 2.7f), wood);

            BuildAnimal(new Vector3(7.0f, 0.55f, 0.4f), new Color(0.88f, 0.84f, 0.72f), FarmAnimalMotion.Species.Cow);
            BuildAnimal(new Vector3(8.0f, 0.48f, -0.1f), new Color(0.72f, 0.34f, 0.22f), FarmAnimalMotion.Species.Chicken);

            SetupCamera();
            SetupLighting();
        }

        private void BuildHouse(Vector3 p, Material wall, Material timber, Material roof)
        {
            Make(PrimitiveType.Cube, "Farmhouse walls", p + new Vector3(0, 1.05f, 0), new Vector3(3.2f, 2.1f, 2.6f), wall);
            Make(PrimitiveType.Cube, "Farmhouse roof front", p + new Vector3(0, 2.35f, -0.62f), new Vector3(3.65f, 0.18f, 1.55f), roof).transform.rotation = Quaternion.Euler(0, 0, -24);
            Make(PrimitiveType.Cube, "Farmhouse roof back", p + new Vector3(0, 2.35f, 0.62f), new Vector3(3.65f, 0.18f, 1.55f), roof).transform.rotation = Quaternion.Euler(0, 0, 24);
            Make(PrimitiveType.Cube, "Balcony", p + new Vector3(0, 1.0f, -1.48f), new Vector3(3.5f, 0.16f, 0.65f), timber);
            for (int i = 0; i < 7; i++)
                Make(PrimitiveType.Cylinder, "Balcony post", p + new Vector3(-1.5f + i * 0.5f, 1.0f, -1.75f), new Vector3(0.045f, 0.48f, 0.045f), timber);
            Make(PrimitiveType.Cube, "Front door", p + new Vector3(0, 0.65f, -1.34f), new Vector3(0.65f, 1.3f, 0.08f), timber);
            for (int side = -1; side <= 1; side += 2)
                Make(PrimitiveType.Cube, "Window", p + new Vector3(side * 1.0f, 1.35f, -1.34f), new Vector3(0.55f, 0.55f, 0.08f), timber);
        }

        private void BuildBarn(Vector3 p, Material timber, Material roof)
        {
            Make(PrimitiveType.Cube, "Barn", p + new Vector3(0, 0.9f, 0), new Vector3(3.0f, 1.8f, 2.7f), timber);
            Make(PrimitiveType.Cube, "Barn roof", p + new Vector3(0, 2.0f, 0), new Vector3(3.5f, 0.22f, 3.1f), roof);
            Make(PrimitiveType.Cube, "Barn door", p + new Vector3(0, 0.7f, -1.38f), new Vector3(1.25f, 1.35f, 0.08f), roof);
        }

        private void BuildTree(Vector3 p, Material trunk, Material foliage)
        {
            Make(PrimitiveType.Cylinder, "Tree trunk", p + new Vector3(0, 0.9f, 0), new Vector3(0.22f, 0.9f, 0.22f), trunk);
            Make(PrimitiveType.Sphere, "Tree canopy", p + new Vector3(0, 2.0f, 0), new Vector3(1.45f, 1.45f, 1.45f), foliage);
            Make(PrimitiveType.Sphere, "Tree canopy detail", p + new Vector3(0.55f, 2.2f, 0.15f), Vector3.one, foliage);
        }

        private void BuildAnimal(Vector3 position, Color color, FarmAnimalMotion.Species species)
        {
            string resourcePath = species == FarmAnimalMotion.Species.Cow
                ? "Animals/Cow_Animated" : "Animals/Chicken_Animated";
            GameObject importedPrefab = Resources.Load<GameObject>(resourcePath);
            if (importedPrefab != null)
            {
                GameObject imported = Instantiate(importedPrefab, position, Quaternion.identity, worldRoot);
                imported.name = species == FarmAnimalMotion.Species.Cow ? "Cow - Rigged" : "Chicken - Rigged";
                imported.transform.localScale = species == FarmAnimalMotion.Species.Cow ? Vector3.one : Vector3.one * 0.62f;
                return;
            }

            // Keep the primitive prototype as a visible fallback when generated FBX assets are absent.
            GameObject animal = new GameObject(species == FarmAnimalMotion.Species.Cow ? "Cow Prototype" : "Chicken Prototype");
            animal.transform.SetParent(worldRoot, false);
            animal.transform.localPosition = position;
            animal.transform.localScale = species == FarmAnimalMotion.Species.Cow ? Vector3.one : Vector3.one * 0.62f;

            Material coat = Mat(species == FarmAnimalMotion.Species.Cow ? "Cow coat" : "Hen feathers", color);
            Material dark = Mat("Animal details", new Color(0.18f, 0.15f, 0.12f));
            Transform body = MakePart(PrimitiveType.Capsule, "Body", animal.transform,
                new Vector3(0, 0, 0), species == FarmAnimalMotion.Species.Cow ? new Vector3(0.58f, 0.48f, 0.95f) : new Vector3(0.48f, 0.42f, 0.62f), coat).transform;
            Transform head = MakePart(PrimitiveType.Sphere, "Head", animal.transform,
                new Vector3(0, 0.38f, -0.62f), species == FarmAnimalMotion.Species.Cow ? new Vector3(0.42f, 0.42f, 0.42f) : new Vector3(0.32f, 0.32f, 0.32f), coat).transform;
            Transform tail = MakePart(PrimitiveType.Cylinder, "Tail", animal.transform,
                new Vector3(0, 0.12f, 0.72f), new Vector3(0.045f, 0.24f, 0.045f), dark).transform;

            Transform[] legs = new Transform[4];
            for (int i = 0; i < legs.Length; i++)
            {
                float x = i % 2 == 0 ? -0.23f : 0.23f;
                float z = i < 2 ? -0.30f : 0.30f;
                GameObject pivot = new GameObject("Leg Pivot " + i);
                pivot.transform.SetParent(animal.transform, false);
                pivot.transform.localPosition = new Vector3(x, -0.22f, z);
                MakePart(PrimitiveType.Cylinder, "Leg", pivot.transform,
                    new Vector3(0, -0.22f, 0), new Vector3(0.075f, 0.30f, 0.075f), coat);
                legs[i] = pivot.transform;
            }

            FarmAnimalMotion motion = animal.AddComponent<FarmAnimalMotion>();
            motion.Configure(species, body, head, tail, legs);
        }

        private GameObject MakePart(PrimitiveType type, string objectName, Transform parent,
            Vector3 localPosition, Vector3 localScale, Material material)
        {
            GameObject go = GameObject.CreatePrimitive(type);
            go.name = objectName;
            go.transform.SetParent(parent, false);
            go.transform.localPosition = localPosition;
            go.transform.localScale = localScale;
            Renderer renderer = go.GetComponent<Renderer>();
            if (renderer != null) renderer.sharedMaterial = material;
            return go;
        }

        private GameObject Make(PrimitiveType type, string objectName, Vector3 position, Vector3 scale, Material material)
        {
            GameObject go = GameObject.CreatePrimitive(type);
            go.name = objectName;
            go.transform.SetParent(worldRoot, false);
            go.transform.localPosition = position;
            go.transform.localScale = scale;
            Renderer renderer = go.GetComponent<Renderer>();
            if (renderer != null) renderer.sharedMaterial = material;
            return go;
        }

        private static Material Mat(string materialName, Color color)
        {
            Shader shader = Shader.Find("Universal Render Pipeline/Lit");
            if (shader == null) shader = Shader.Find("Standard");
            Material material = new Material(shader) { name = materialName, color = color };
            return material;
        }

        private void SetupCamera()
        {
            UnityEngine.Camera camera = UnityEngine.Camera.main;
            if (camera == null)
            {
                GameObject cameraObject = new GameObject("Main Camera");
                cameraObject.tag = "MainCamera";
                camera = cameraObject.AddComponent<UnityEngine.Camera>();
                cameraObject.AddComponent<AudioListener>();
            }
            camera.orthographic = true;
            camera.orthographicSize = 10.5f;
            camera.transform.position = new Vector3(0, 15, -17);
            camera.transform.rotation = Quaternion.Euler(42, 0, 0);
            IsometricCameraController controller = camera.GetComponent<IsometricCameraController>();
            if (controller == null) controller = camera.gameObject.AddComponent<IsometricCameraController>();
        }

        private static void SetupLighting()
        {
            if (FindFirstObjectByType<Light>() != null) return;
            GameObject sun = new GameObject("Village Sun");
            Light light = sun.AddComponent<Light>();
            light.type = LightType.Directional;
            light.intensity = 1.15f;
            sun.transform.rotation = Quaternion.Euler(48, -32, 0);
            RenderSettings.ambientLight = new Color(0.62f, 0.66f, 0.60f);
        }
    }
}
