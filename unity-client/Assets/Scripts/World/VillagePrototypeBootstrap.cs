using UnityEngine;
using DehkadehSabz.Client.Camera;
using DehkadehSabz.Client.Animals;

namespace DehkadehSabz.Client.World
{
    /// <summary>
    /// Builds a stylized-realistic Gilani village scene with layered foliage, detailed farm props and warm lighting.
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

            // Real interactive plots are created by VillageGameplayBootstrap.

            BuildHouse(new Vector3(1.0f, 0, 1.5f), plaster, wood, roof);
            BuildBarn(new Vector3(6.0f, 0, -1.8f), wood, roof);
            BuildTree(new Vector3(-7.0f, 0, 1.8f), wood, leaf);
            BuildTree(new Vector3(-8.2f, 0, -2.0f), wood, leaf);
            BuildTree(new Vector3(8.0f, 0, 2.6f), wood, leaf);
            BuildTree(new Vector3(5.8f, 0, 4.0f), wood, leaf);
            BuildTree(new Vector3(-5.4f, 0, 5.2f), wood, leaf);
            BuildFence(new Vector3(-5.9f, 0, -0.5f), 5, wood);
            BuildFence(new Vector3(7.0f, 0, -3.2f), 4, wood);
            BuildBush(new Vector3(-6.0f, 0, 3.1f), leaf);
            BuildBush(new Vector3(4.0f, 0, 3.8f), leaf);
            BuildBush(new Vector3(7.4f, 0, 3.5f), leaf);

            // Stone edging and a simple wooden footbridge.
            for (int i = 0; i < 10; i++)
            {
                float x = -7.5f + i * 1.65f;
                Make(PrimitiveType.Cube, "River bank stone", new Vector3(x, 0.08f, 5.05f), new Vector3(0.7f, 0.22f, 0.35f), stone);
            }
            Make(PrimitiveType.Cube, "Footbridge deck", new Vector3(0, 0.22f, 6.3f), new Vector3(2.6f, 0.18f, 2.7f), wood);
            for (int side = -1; side <= 1; side += 2)
            {
                Make(PrimitiveType.Cube, "Bridge handrail", new Vector3(side * 1.15f, 0.78f, 6.3f), new Vector3(0.12f, 0.12f, 2.45f), wood);
                for (int post = 0; post < 5; post++)
                    Make(PrimitiveType.Cylinder, "Bridge railing post", new Vector3(side * 1.15f, 0.48f, 5.25f + post * 0.52f), new Vector3(0.07f, 0.35f, 0.07f), wood);
            }

            BuildAnimal(new Vector3(7.0f, 0.55f, 0.4f), new Color(0.88f, 0.84f, 0.72f), FarmAnimalMotion.Species.Cow);
            BuildAnimal(new Vector3(8.0f, 0.48f, -0.1f), new Color(0.72f, 0.34f, 0.22f), FarmAnimalMotion.Species.Chicken);

            SetupCamera();
            SetupLighting();
        }

        private void BuildHouse(Vector3 p, Material wall, Material timber, Material roof)
        {
            GameObject preparedFarmhouse = Resources.Load<GameObject>("Environment/Generated/gilani_farmhouse");
            if (preparedFarmhouse != null)
            {
                GameObject detailedHouse = Instantiate(preparedFarmhouse, p, Quaternion.identity, worldRoot);
                detailedHouse.name = "Gilani Farmhouse - Prepared Model";
                detailedHouse.transform.localScale = Vector3.one * 0.48f;
                ApplyFarmhouseMaterials(detailedHouse);
                return;
            }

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
            Material trim = Mat("Barn trim", new Color(0.22f, 0.14f, 0.09f));
            Make(PrimitiveType.Cube, "Barn stone base", p + new Vector3(0, 0.16f, 0), new Vector3(3.35f, 0.32f, 2.95f), Mat("Barn stone", new Color(0.42f, 0.39f, 0.32f)));
            Make(PrimitiveType.Cube, "Barn body", p + new Vector3(0, 1.05f, 0), new Vector3(3.0f, 1.8f, 2.7f), timber);
            Make(PrimitiveType.Cube, "Barn roof left", p + new Vector3(-0.82f, 2.12f, 0), new Vector3(1.9f, 0.18f, 3.1f), roof).transform.rotation = Quaternion.Euler(0, 0, -28);
            Make(PrimitiveType.Cube, "Barn roof right", p + new Vector3(0.82f, 2.12f, 0), new Vector3(1.9f, 0.18f, 3.1f), roof).transform.rotation = Quaternion.Euler(0, 0, 28);
            Make(PrimitiveType.Cube, "Barn door frame", p + new Vector3(0, 0.78f, -1.39f), new Vector3(1.42f, 1.52f, 0.12f), trim);
            Make(PrimitiveType.Cube, "Barn double door", p + new Vector3(0, 0.76f, -1.47f), new Vector3(1.25f, 1.40f, 0.08f), roof);
            for (int side = -1; side <= 1; side += 2)
                Make(PrimitiveType.Cube, "Barn door brace", p + new Vector3(side * 0.30f, 0.78f, -1.53f), new Vector3(0.07f, 1.22f, 0.05f), trim);
            Make(PrimitiveType.Cube, "Barn loft window", p + new Vector3(0, 1.85f, -1.39f), new Vector3(0.45f, 0.35f, 0.08f), trim);
        }

        private void BuildTree(Vector3 p, Material trunk, Material foliage)
        {
            Material leafLight = Mat("Leaf light", new Color(0.32f, 0.55f, 0.23f));
            Material leafDark = Mat("Leaf shadow", new Color(0.15f, 0.34f, 0.16f));
            Material fruit = Mat("Citrus fruit", new Color(0.95f, 0.48f, 0.10f));
            Make(PrimitiveType.Cylinder, "Tree trunk", p + new Vector3(0, 1.05f, 0), new Vector3(0.25f, 1.05f, 0.25f), trunk);
            Make(PrimitiveType.Cylinder, "Tree branch left", p + new Vector3(-0.38f, 1.65f, 0), new Vector3(0.12f, 0.72f, 0.12f), trunk).transform.rotation = Quaternion.Euler(0, 0, -35);
            Make(PrimitiveType.Cylinder, "Tree branch right", p + new Vector3(0.38f, 1.72f, 0.08f), new Vector3(0.12f, 0.68f, 0.12f), trunk).transform.rotation = Quaternion.Euler(0, 0, 32);
            BuildFoliageCluster("Tree crown center", p + new Vector3(0, 2.55f, 0), new Vector3(1.05f, 0.88f, 0.95f), foliage, 2);
            BuildFoliageCluster("Tree crown left", p + new Vector3(-0.62f, 2.28f, -0.12f), new Vector3(0.72f, 0.66f, 0.72f), leafDark, 5);
            BuildFoliageCluster("Tree crown right", p + new Vector3(0.64f, 2.34f, 0.10f), new Vector3(0.78f, 0.70f, 0.76f), leafLight, 8);
            BuildFoliageCluster("Tree crown top", p + new Vector3(-0.10f, 3.12f, 0.02f), new Vector3(0.68f, 0.62f, 0.68f), foliage, 11);
            if (Mathf.Abs(p.x) < 6.5f)
            {
                Make(PrimitiveType.Sphere, "Orange fruit", p + new Vector3(-0.48f, 2.18f, -0.58f), Vector3.one * 0.16f, fruit);
                Make(PrimitiveType.Sphere, "Orange fruit", p + new Vector3(0.48f, 2.50f, 0.48f), Vector3.one * 0.14f, fruit);
                Make(PrimitiveType.Sphere, "Orange fruit", p + new Vector3(0.12f, 1.98f, 0.62f), Vector3.one * 0.13f, fruit);
            }
        }

        private void ApplyFarmhouseMaterials(GameObject root)
        {
            Material plaster = Mat("Farmhouse warm plaster", new Color(0.82f, 0.72f, 0.56f));
            Material timber = Mat("Farmhouse dark timber", new Color(0.25f, 0.14f, 0.09f));
            Material roof = Mat("Farmhouse terracotta", new Color(0.48f, 0.16f, 0.11f));
            Material roofLight = Mat("Farmhouse roof tiles", new Color(0.66f, 0.27f, 0.18f));
            Material stone = Mat("Farmhouse stone", new Color(0.38f, 0.37f, 0.31f));
            Material glass = Mat("Farmhouse window glass", new Color(0.18f, 0.38f, 0.43f));
            Material green = Mat("Farmhouse shutters", new Color(0.20f, 0.34f, 0.20f));
            foreach (Renderer renderer in root.GetComponentsInChildren<Renderer>(true))
            {
                string n = renderer.gameObject.name.ToLowerInvariant();
                Material chosen = plaster;
                if (n.Contains("roof_tile") || n.Contains("ridge_cap")) chosen = roofLight;
                else if (n.Contains("roof")) chosen = roof;
                else if (n.Contains("glass") || n.Contains("window")) chosen = glass;
                else if (n.Contains("stone") || n.Contains("foundation") || n.Contains("step")) chosen = stone;
                else if (n.Contains("green") || n.Contains("shutter")) chosen = green;
                else if (n.Contains("timber") || n.Contains("post") || n.Contains("beam") ||
                         n.Contains("door") || n.Contains("porch") || n.Contains("rafter") ||
                         n.Contains("railing") || n.Contains("baluster") || n.Contains("barrel") ||
                         n.Contains("flower_box")) chosen = timber;
                renderer.sharedMaterial = chosen;
            }
        }

        private void BuildFoliageCluster(string objectName, Vector3 position, Vector3 scale, Material material, int seed)
        {
            const int rings = 5;
            const int segments = 9;
            Vector3[] vertices = new Vector3[(rings + 1) * segments];
            int[] triangles = new int[rings * segments * 6];
            for (int ring = 0; ring <= rings; ring++)
            {
                float latitude = Mathf.PI * ring / rings;
                for (int segment = 0; segment < segments; segment++)
                {
                    float longitude = 2f * Mathf.PI * segment / segments;
                    float wobble = 1f + 0.075f * Mathf.Sin((segment + seed) * 2.1f + ring);
                    float x = Mathf.Sin(latitude) * Mathf.Cos(longitude) * wobble;
                    float y = Mathf.Cos(latitude) * (1f + 0.04f * Mathf.Sin(seed + segment));
                    float z = Mathf.Sin(latitude) * Mathf.Sin(longitude) * wobble;
                    vertices[ring * segments + segment] = new Vector3(x, y, z);
                }
            }
            int t = 0;
            for (int ring = 0; ring < rings; ring++)
            for (int segment = 0; segment < segments; segment++)
            {
                int a = ring * segments + segment;
                int b = ring * segments + (segment + 1) % segments;
                int d = (ring + 1) * segments + segment;
                int e = (ring + 1) * segments + (segment + 1) % segments;
                triangles[t++] = a; triangles[t++] = d; triangles[t++] = b;
                triangles[t++] = b; triangles[t++] = d; triangles[t++] = e;
            }
            Mesh mesh = new Mesh();
            mesh.name = objectName + " Mesh";
            mesh.vertices = vertices;
            mesh.triangles = triangles;
            mesh.RecalculateNormals();
            GameObject cluster = new GameObject(objectName);
            cluster.transform.SetParent(worldRoot, false);
            cluster.transform.position = position;
            cluster.transform.localScale = scale;
            cluster.AddComponent<MeshFilter>().sharedMesh = mesh;
            cluster.AddComponent<MeshRenderer>().sharedMaterial = material;
        }

        private void BuildBush(Vector3 p, Material foliage)
        {
            Material light = Mat("Bush highlight", new Color(0.34f, 0.55f, 0.25f));
            Make(PrimitiveType.Sphere, "Bush center", p + new Vector3(0, 0.48f, 0), new Vector3(1.05f, 0.72f, 0.82f), foliage);
            Make(PrimitiveType.Sphere, "Bush left", p + new Vector3(-0.42f, 0.38f, 0.08f), new Vector3(0.72f, 0.58f, 0.68f), light);
            Make(PrimitiveType.Sphere, "Bush right", p + new Vector3(0.42f, 0.40f, -0.08f), new Vector3(0.68f, 0.60f, 0.70f), foliage);
        }

        private void BuildFence(Vector3 p, int sections, Material wood)
        {
            for (int i = 0; i <= sections; i++)
            {
                float x = p.x + i * 0.72f;
                Make(PrimitiveType.Cylinder, "Fence post", new Vector3(x, 0.52f, p.z), new Vector3(0.11f, 0.52f, 0.11f), wood);
                Make(PrimitiveType.Cube, "Fence cap", new Vector3(x, 1.06f, p.z), new Vector3(0.24f, 0.10f, 0.24f), wood);
                if (i < sections)
                {
                    Make(PrimitiveType.Cube, "Fence upper rail", new Vector3(x + 0.36f, 0.82f, p.z), new Vector3(0.76f, 0.10f, 0.12f), wood);
                    Make(PrimitiveType.Cube, "Fence lower rail", new Vector3(x + 0.36f, 0.42f, p.z), new Vector3(0.76f, 0.09f, 0.12f), wood);
                }
            }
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
            float aspect = (float)Screen.width / Mathf.Max(1, Screen.height);
            camera.orthographicSize = aspect >= 1.6f ? 7.0f : 9.2f;
            camera.transform.position = new Vector3(0, 17, -19);
            camera.transform.rotation = Quaternion.Euler(46, 0, 0);
            camera.nearClipPlane = 0.1f;
            camera.farClipPlane = 150f;
            IsometricCameraController controller = camera.GetComponent<IsometricCameraController>();
            if (controller == null) controller = camera.gameObject.AddComponent<IsometricCameraController>();
        }

        private static void SetupLighting()
        {
            if (FindFirstObjectByType<Light>() != null) return;
            GameObject sun = new GameObject("Village Sun");
            Light light = sun.AddComponent<Light>();
            light.type = LightType.Directional;
            light.intensity = 1.28f;
            sun.transform.rotation = Quaternion.Euler(48, -32, 0);
            RenderSettings.ambientLight = new Color(0.70f, 0.73f, 0.65f);
            RenderSettings.fog = true;
            RenderSettings.fogColor = new Color(0.70f, 0.79f, 0.72f);
            RenderSettings.fogMode = FogMode.ExponentialSquared;
            RenderSettings.fogDensity = 0.006f;
        }
    }
}
