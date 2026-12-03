using UnityEngine;

namespace ZeroHour.Combat
{
    public sealed class WeaponController : MonoBehaviour
    {
        [Header("Weapon")]
        [SerializeField] private Camera aimCamera;
        [SerializeField] private float damage = 25f;
        [SerializeField] private float range = 120f;
        [SerializeField] private float shotsPerSecond = 6f;
        [SerializeField] private int magazineSize = 30;
        [SerializeField] private LayerMask hitMask = ~0;

        private int ammo;
        private float nextShotTime;

        public int Ammo => ammo;

        private void Awake()
        {
            ammo = magazineSize;
            if (aimCamera == null)
                aimCamera = Camera.main;
        }

        private void Update()
        {
            if (Input.GetKeyDown(KeyCode.R))
                Reload();

            if (Input.GetMouseButton(0))
                TryFire();
        }

        private void TryFire()
        {
            if (Time.time < nextShotTime || ammo <= 0 || aimCamera == null)
                return;

            nextShotTime = Time.time + 1f / Mathf.Max(0.1f, shotsPerSecond);
            ammo--;

            Ray ray = new Ray(aimCamera.transform.position, aimCamera.transform.forward);
            if (Physics.Raycast(ray, out RaycastHit hit, range, hitMask, QueryTriggerInteraction.Ignore))
            {
                // Prototype target contract: add a component with TakeDamage(float) to receive hits.
                hit.collider.SendMessage("TakeDamage", damage, SendMessageOptions.DontRequireReceiver);
                Debug.DrawLine(ray.origin, hit.point, Color.red, 0.5f);
            }
        }

        private void Reload()
        {
            ammo = magazineSize;
        }
    }
}