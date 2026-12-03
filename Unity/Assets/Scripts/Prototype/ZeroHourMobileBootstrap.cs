using UnityEngine;
using UnityEngine.UI;
using UnityEngine.EventSystems;
using ZeroHour.Progression;
using ZeroHour.Updates;

namespace ZeroHour.Prototype
{
    /// <summary>
    /// Creates a simple 3D training yard at runtime so the prototype can be tested
    /// without manually assembling a scene. Replace primitive art with production assets later.
    /// </summary>
    public class ZeroHourMobileBootstrap : MonoBehaviour
    {
        private CharacterController controller;
        private Transform cameraPivot;
        private float verticalVelocity;
        private float yaw;
        private float pitch;
        private int ammo = 30;
        private Text statusText;
        private Transform hudRoot;
        private Vector2 moveTouch;
        private Vector2 moveStart;
        private int moveFinger = -1;

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        private static void Boot()
        {
            if (FindObjectOfType<ZeroHourMobileBootstrap>() == null)
                new GameObject("ZERO HOUR Prototype").AddComponent<ZeroHourMobileBootstrap>();
        }

        private void Start()
        {
            if (FindObjectOfType<PlayerProgression>() == null)
                new GameObject("Player Progression").AddComponent<PlayerProgression>();

            BuildArena();
            BuildPlayer();
            BuildHud();
            var updater = gameObject.AddComponent<UpdateChecker>();
            updater.UpdateAvailable += ShowUpdateNotice;
            Cursor.lockState = CursorLockMode.Locked;
            Cursor.visible = false;
        }

        private void Update()
        {
            if (controller == null) return;
            float x = Input.GetAxisRaw("Horizontal");
            float z = Input.GetAxisRaw("Vertical");

            if (Input.touchCount > 0)
            {
                Touch t = Input.GetTouch(0);
                if (t.position.x < Screen.width * 0.48f)
                {
                    if (t.phase == TouchPhase.Began) { moveFinger = t.fingerId; moveStart = t.position; }
                    if (t.fingerId == moveFinger)
                    {
                        moveTouch = Vector2.ClampMagnitude((t.position - moveStart) / 100f, 1f);
                        x = moveTouch.x;
                        z = moveTouch.y;
                        if (t.phase == TouchPhase.Ended || t.phase == TouchPhase.Canceled)
                        { moveFinger = -1; moveTouch = Vector2.zero; }
                    }
                }
                else
                {
                    yaw += t.deltaPosition.x * 0.12f;
                    pitch = Mathf.Clamp(pitch - t.deltaPosition.y * 0.12f, -65f, 65f);
                }
            }

            if (Input.GetMouseButton(1))
            {
                yaw += Input.GetAxis("Mouse X") * 3f;
                pitch = Mathf.Clamp(pitch - Input.GetAxis("Mouse Y") * 3f, -65f, 65f);
            }

            transform.rotation = Quaternion.Euler(0, yaw, 0);
            cameraPivot.localRotation = Quaternion.Euler(pitch, 0, 0);
            Vector3 move = transform.right * x + transform.forward * z;
            float speed = Input.GetKey(KeyCode.LeftShift) ? 7f : 4f;
            if (controller.isGrounded && verticalVelocity < 0) verticalVelocity = -2f;
            verticalVelocity += Physics.gravity.y * Time.deltaTime;
            controller.Move((move * speed + Vector3.up * verticalVelocity) * Time.deltaTime);

            if (Input.GetKeyDown(KeyCode.Space) && controller.isGrounded) verticalVelocity = 6f;
            if (Input.GetMouseButtonDown(0)) Fire();
        }

        private void BuildArena()
        {
            RenderSettings.ambientLight = new Color(0.48f, 0.49f, 0.52f);
            CreatePrimitive(PrimitiveType.Plane, "Training Ground", new Vector3(0, -0.1f, 0),
                new Vector3(8, 1, 8), new Color(0.20f, 0.23f, 0.22f));
            for (int i = 0; i < 12; i++)
            {
                float a = i * Mathf.PI * 2 / 12f;
                Vector3 p = new Vector3(Mathf.Cos(a) * 17f, 1.5f, Mathf.Sin(a) * 17f);
                CreatePrimitive(PrimitiveType.Cube, "Concrete Cover", p,
                    new Vector3(2.5f, 3f, 1f), new Color(0.28f, 0.30f, 0.31f));
            }
            for (int i = 0; i < 5; i++)
            {
                Vector3 p = new Vector3(-10 + i * 5, 0.8f, 9 + (i % 2) * 3);
                GameObject target = CreatePrimitive(PrimitiveType.Capsule, "Training Target", p,
                    new Vector3(0.7f, 1.5f, 0.7f), new Color(0.72f, 0.12f, 0.10f));
                target.AddComponent<TrainingTarget>();
            }
            var lightObject = new GameObject("Sun");
            var sun = lightObject.AddComponent<Light>();
            sun.type = LightType.Directional;
            sun.intensity = 1.15f;
            lightObject.transform.rotation = Quaternion.Euler(50, -30, 0);
        }

        private void BuildPlayer()
        {
            gameObject.name = "ZERO HOUR Operator";
            transform.position = new Vector3(0, 1, -5);
            controller = gameObject.AddComponent<CharacterController>();
            controller.height = 1.8f;
            controller.radius = 0.38f;
            var body = CreatePrimitive(PrimitiveType.Capsule, "Starter Outfit", transform.position,
                new Vector3(0.65f, 0.9f, 0.65f), new Color(0.22f, 0.24f, 0.25f));
            body.transform.SetParent(transform);
            body.transform.localPosition = new Vector3(0, -0.05f, 0);
            Destroy(body.GetComponent<Collider>());

            var cameraObject = new GameObject("Mobile Camera");
            cameraObject.transform.SetParent(transform);
            cameraObject.transform.localPosition = new Vector3(0, 0.65f, 0);
            cameraPivot = cameraObject.transform;
            var cam = cameraObject.AddComponent<Camera>();
            cam.fieldOfView = 75;
            cameraObject.AddComponent<AudioListener>();
        }

        private void BuildHud()
        {
            var canvasObject = new GameObject("ZERO HOUR HUD");
            var canvas = canvasObject.AddComponent<Canvas>();
            hudRoot = canvasObject.transform;
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            canvasObject.AddComponent<CanvasScaler>().uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            canvasObject.AddComponent<GraphicRaycaster>();
            var eventSystemObject = new GameObject("EventSystem");
            eventSystemObject.AddComponent<EventSystem>();
            eventSystemObject.AddComponent<StandaloneInputModule>();
            statusText = MakeText(canvas.transform, "ZERO HOUR  |  تدريب  |  ذخيرة: 30", 22,
                new Vector2(0.5f, 1), new Vector2(0.5f, 1), new Vector2(0, -35), new Vector2(700, 60));
            MakeText(canvas.transform, "اسحب يسار الشاشة للحركة • اسحب يمينًا للتصويب • اضغط لإطلاق النار",
                18, new Vector2(0.5f, 0), new Vector2(0.5f, 0), new Vector2(0, 35), new Vector2(900, 70));
            Button fire = MakeButton(canvas.transform, "إطلاق", new Vector2(0.88f, 0.18f));
            fire.onClick.AddListener(Fire);
            Button reload = MakeButton(canvas.transform, "تلقيم", new Vector2(0.73f, 0.18f));
            reload.onClick.AddListener(() => { ammo = 30; RefreshHud(); });
            Button jump = MakeButton(canvas.transform, "قفز", new Vector2(0.88f, 0.34f));
            jump.onClick.AddListener(() => { if (controller.isGrounded) verticalVelocity = 6f; });
        }

        private Text MakeText(Transform parent, string value, int size, Vector2 anchorMin,
            Vector2 anchorMax, Vector2 position, Vector2 dimensions)
        {
            var go = new GameObject("HUD Text");
            go.transform.SetParent(parent, false);
            var rect = go.AddComponent<RectTransform>();
            rect.anchorMin = anchorMin; rect.anchorMax = anchorMax;
            rect.anchoredPosition = position; rect.sizeDelta = dimensions;
            var text = go.AddComponent<Text>();
            text.text = value; text.font = Resources.GetBuiltinResource<Font>("Arial.ttf");
            text.fontSize = size; text.alignment = TextAnchor.MiddleCenter;
            text.color = Color.white;
            return text;
        }

        private Button MakeButton(Transform parent, string label, Vector2 anchor)
        {
            var go = new GameObject(label);
            go.transform.SetParent(parent, false);
            var rect = go.AddComponent<RectTransform>();
            rect.anchorMin = anchor; rect.anchorMax = anchor;
            rect.anchoredPosition = Vector2.zero; rect.sizeDelta = new Vector2(125, 58);
            var image = go.AddComponent<Image>(); image.color = new Color(0.55f, 0.36f, 0.08f, 0.9f);
            var button = go.AddComponent<Button>();
            MakeText(go.transform, label, 22, Vector2.zero, Vector2.one, Vector2.zero, Vector2.zero);
            return button;
        }

        private void Fire()
        {
            if (ammo <= 0) { RefreshHud(); return; }
            ammo--;
            Ray ray = new Ray(cameraPivot.position, cameraPivot.forward);
            if (Physics.Raycast(ray, out RaycastHit hit, 100f))
            {
                TrainingTarget target = hit.collider.GetComponent<TrainingTarget>();
                if (target != null) target.Hit();
            }
            RefreshHud();
        }

        private void ShowUpdateNotice(GameUpdateManifest manifest)
        {
            if (statusText != null)
                statusText.text = "تحديث جديد: " + manifest.version + " — افتح صفحة الإصدار للتحديث";
            if (hudRoot != null)
            {
                Button update = MakeButton(hudRoot, "تحديث الآن", new Vector2(0.5f, 0.18f));
                update.onClick.AddListener(() => UpdateChecker.OpenStoreOrDownload(manifest));
            }
        }

        private void RefreshHud()
        {
            if (statusText != null) statusText.text = "ZERO HOUR  |  تدريب  |  ذخيرة: " + ammo;
        }

        private GameObject CreatePrimitive(PrimitiveType type, string label, Vector3 position,
            Vector3 scale, Color color)
        {
            GameObject go = GameObject.CreatePrimitive(type);
            go.name = label; go.transform.position = position; go.transform.localScale = scale;
            var renderer = go.GetComponent<Renderer>();
            if (renderer != null) renderer.material.color = color;
            return go;
        }

    }
}
