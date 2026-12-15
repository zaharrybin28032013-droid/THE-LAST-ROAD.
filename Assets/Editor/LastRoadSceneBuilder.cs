using UnityEngine;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

public static class LastRoadSceneBuilder
{
    [MenuItem("THE LAST ROAD/Build First Desert Scene")]
    public static void Build()
    {
        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);

        RenderSettings.ambientLight = new Color(0.48f, 0.43f, 0.34f);
        RenderSettings.fog = true;
        RenderSettings.fogColor = new Color(0.72f, 0.60f, 0.43f);
        RenderSettings.fogMode = FogMode.Exponential;
        RenderSettings.fogDensity = 0.006f;

        var sun = new GameObject("Sun");
        var light = sun.AddComponent<Light>();
        light.type = LightType.Directional;
        light.intensity = 1.15f;
        sun.transform.rotation = Quaternion.Euler(38f, -28f, 0f);

        CreateCube("Endless Steppe", new Vector3(0, -0.6f, 90), new Vector3(260, 1, 320), new Color(0.48f, 0.39f, 0.25f));
        CreateCube("Broken Asphalt Road", new Vector3(0, -0.02f, 90), new Vector3(8, 0.08f, 320), new Color(0.16f, 0.16f, 0.15f));
        CreateCube("Road Edge Left", new Vector3(-4.3f, 0.02f, 90), new Vector3(0.35f, 0.12f, 320), new Color(0.57f, 0.48f, 0.33f));
        CreateCube("Road Edge Right", new Vector3(4.3f, 0.02f, 90), new Vector3(0.35f, 0.12f, 320), new Color(0.57f, 0.48f, 0.33f));

        // Старые предупреждающие ворота поперёк дороги.
        CreateCube("Gate Left Post", new Vector3(-5.2f, 2.2f, 18), new Vector3(0.45f, 4.4f, 0.45f), new Color(0.22f, 0.19f, 0.15f));
        CreateCube("Gate Right Post", new Vector3(5.2f, 2.2f, 18), new Vector3(0.45f, 4.4f, 0.45f), new Color(0.22f, 0.19f, 0.15f));
        CreateCube("Gate Top Beam", new Vector3(0, 4.25f, 18), new Vector3(10.8f, 0.45f, 0.55f), new Color(0.20f, 0.17f, 0.13f));
        CreateCube("Gate Warning Board", new Vector3(0, 3.25f, 17.65f), new Vector3(4.8f, 1.0f, 0.16f), new Color(0.55f, 0.08f, 0.04f));
        CreateText("DANGER  -  KEEP OUT", new Vector3(0, 3.15f, 17.52f), 0.34f, Color.white);

        // Заправка справа от дороги.
        CreateCube("Abandoned Gas Station", new Vector3(13, 1.5f, 54), new Vector3(12, 3, 10), new Color(0.40f, 0.35f, 0.27f));
        CreateCube("Gas Station Roof", new Vector3(13, 3.3f, 54), new Vector3(14, 0.35f, 11), new Color(0.22f, 0.20f, 0.17f));
        CreateCube("Fuel Pump 01", new Vector3(9, 1, 47), new Vector3(0.8f, 2, 0.8f), new Color(0.65f, 0.12f, 0.06f));
        CreateCube("Fuel Pump 02", new Vector3(15, 1, 47), new Vector3(0.8f, 2, 0.8f), new Color(0.65f, 0.12f, 0.06f));

        // Настоящий дом из Dead Rails (.glb), импортируемый пакетом Unity glTFast.
        var housePrefab = AssetDatabase.LoadAssetAtPath<GameObject>("Assets/DeadRailsHouse.glb");
        if (housePrefab != null)
        {
            var house = (GameObject)PrefabUtility.InstantiatePrefab(housePrefab);
            house.name = "Dead Rails Abandoned House";
            FitModelToScene(house, new Vector3(-14f, 0f, 76f), 5.5f);
        }
        else
        {
            Debug.LogError("DeadRailsHouse.glb не импортирован. Проверьте установку пакета glTFast и дождитесь импорта Assets.");
            CreateCube("House Import Placeholder", new Vector3(-14, 1.6f, 76), new Vector3(9, 3.2f, 8), new Color(0.36f, 0.31f, 0.24f));
        }

        // Настоящий пикап из Dead Rails (.glb).
        var pickupPrefab = AssetDatabase.LoadAssetAtPath<GameObject>("Assets/DeadRailsPickup.glb");
        if (pickupPrefab != null)
        {
            var pickup = (GameObject)PrefabUtility.InstantiatePrefab(pickupPrefab);
            pickup.name = "Dead Rails Player Pickup";
            FitModelToScene(pickup, new Vector3(3f, 0f, 4f), 2.1f);
            pickup.AddComponent<VehicleCondition>();
        }
        else
        {
            Debug.LogError("DeadRailsPickup.glb не импортирован. Проверьте установку пакета glTFast и дождитесь импорта Assets.");
            var pickupPlaceholder = new GameObject("Pickup Import Placeholder");
            pickupPlaceholder.transform.position = new Vector3(3f, 0.65f, 4f);
            CreateChildCube(pickupPlaceholder.transform, "Pickup Body", Vector3.zero, new Vector3(2.0f, 0.75f, 3.6f), new Color(0.25f, 0.29f, 0.25f));
            pickupPlaceholder.AddComponent<VehicleCondition>();
        }

        // Игрок и камера от первого лица.
        var player = new GameObject("Player");
        player.transform.position = new Vector3(0, 1.1f, 0);
        var controller = player.AddComponent<CharacterController>();
        controller.height = 1.8f;
        controller.radius = 0.32f;
        var cameraObject = new GameObject("Player Camera");
        cameraObject.transform.SetParent(player.transform);
        cameraObject.transform.localPosition = new Vector3(0, 0.65f, 0);
        cameraObject.tag = "MainCamera";
        cameraObject.AddComponent<Camera>();
        cameraObject.AddComponent<AudioListener>();
        var look = player.AddComponent<PlayerLook>();
        var motor = player.AddComponent<PlayerMotor>();
        player.AddComponent<SurvivalStats>();
        SetPrivateField(look, "cameraRoot", cameraObject.transform);
        SetPrivateField(motor, "view", cameraObject.transform);

        CreateCube("Distant Ruined Structure", new Vector3(25, 2, 125), new Vector3(12, 4, 9), new Color(0.30f, 0.27f, 0.22f));

        if (!AssetDatabase.IsValidFolder("Assets/Scenes"))
            AssetDatabase.CreateFolder("Assets", "Scenes");
        EditorSceneManager.SaveScene(scene, "Assets/Scenes/Desert_Prototype.unity");
        Selection.activeGameObject = player;
        Debug.Log("THE LAST ROAD: Desert_Prototype scene created.");
    }


    private static void FitModelToScene(GameObject house, Vector3 targetCenter, float targetHeight)
    {
        house.transform.position = Vector3.zero;
        house.transform.rotation = Quaternion.identity;
        house.transform.localScale = Vector3.one;

        var renderers = house.GetComponentsInChildren<Renderer>(true);
        if (renderers.Length == 0)
        {
            house.transform.position = targetCenter;
            Debug.LogWarning("Dead Rails house has no renderers; placed without automatic scaling.");
            return;
        }

        Bounds bounds = renderers[0].bounds;
        for (int i = 1; i < renderers.Length; i++)
            bounds.Encapsulate(renderers[i].bounds);

        if (bounds.size.y > 0.001f)
            house.transform.localScale = Vector3.one * (targetHeight / bounds.size.y);

        renderers = house.GetComponentsInChildren<Renderer>(true);
        bounds = renderers[0].bounds;
        for (int i = 1; i < renderers.Length; i++)
            bounds.Encapsulate(renderers[i].bounds);

        house.transform.position += new Vector3(
            targetCenter.x - bounds.center.x,
            targetCenter.y - bounds.min.y,
            targetCenter.z - bounds.center.z
        );
    }

    private static GameObject CreateCube(string name, Vector3 position, Vector3 scale, Color color)
    {
        var obj = GameObject.CreatePrimitive(PrimitiveType.Cube);
        obj.name = name;
        obj.transform.position = position;
        obj.transform.localScale = scale;
        ApplyColor(obj, color);
        return obj;
    }

    private static void CreateChildCube(Transform parent, string name, Vector3 localPosition, Vector3 scale, Color color)
    {
        var obj = GameObject.CreatePrimitive(PrimitiveType.Cube);
        obj.name = name;
        obj.transform.SetParent(parent);
        obj.transform.localPosition = localPosition;
        obj.transform.localScale = scale;
        ApplyColor(obj, color);
    }

    private static void ApplyColor(GameObject obj, Color color)
    {
        var renderer = obj.GetComponent<Renderer>();
        var material = new Material(Shader.Find("Standard"));
        material.color = color;
        renderer.sharedMaterial = material;
    }

    private static void CreateText(string value, Vector3 position, float size, Color color)
    {
        var obj = new GameObject("Warning Sign Text");
        obj.transform.position = position;
        obj.transform.rotation = Quaternion.Euler(0, 0, 0);
        var text = obj.AddComponent<TextMesh>();
        text.text = value;
        text.characterSize = size;
        text.fontSize = 64;
        text.anchor = TextAnchor.MiddleCenter;
        text.alignment = TextAlignment.Center;
        text.color = color;
    }

    private static void SetPrivateField<T>(T target, string field, object value)
    {
        var info = typeof(T).GetField(field, System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.NonPublic);
        if (info != null) info.SetValue(target, value);
    }
}
