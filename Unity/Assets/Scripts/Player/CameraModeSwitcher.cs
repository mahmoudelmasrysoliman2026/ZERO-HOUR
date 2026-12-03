using UnityEngine;

namespace ZeroHour.Player
{
    public sealed class CameraModeSwitcher : MonoBehaviour
    {
        [SerializeField] private Camera firstPersonCamera;
        [SerializeField] private Camera thirdPersonCamera;
        [SerializeField] private KeyCode toggleKey = KeyCode.V;
        [SerializeField] private bool startInFirstPerson = true;

        public bool IsFirstPerson { get; private set; }

        private void Start()
        {
            SetMode(startInFirstPerson);
        }

        private void Update()
        {
            if (Input.GetKeyDown(toggleKey))
                SetMode(!IsFirstPerson);
        }

        public void SetMode(bool firstPerson)
        {
            IsFirstPerson = firstPerson;
            if (firstPersonCamera != null)
                firstPersonCamera.gameObject.SetActive(firstPerson);
            if (thirdPersonCamera != null)
                thirdPersonCamera.gameObject.SetActive(!firstPerson);
        }
    }
}