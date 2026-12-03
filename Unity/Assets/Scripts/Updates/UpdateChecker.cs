using System;
using System.Collections;
using UnityEngine;
using UnityEngine.Networking;

namespace ZeroHour.Updates
{
    [Serializable]
    public class GameUpdateManifest
    {
        public string version;
        public string notes;
        public string storeUrl;
        public bool forceUpdate;
    }

    public class UpdateChecker : MonoBehaviour
    {
        [SerializeField] private string manifestUrl = "https://mahmoudelmasrysoliman2026.github.io/ZERO-HOUR/Unity/updates/android.json";
        [SerializeField] private string currentVersion = "0.1.0";

        public event Action<GameUpdateManifest> UpdateAvailable;
        public event Action<string> CheckFailed;

        private void Start() => StartCoroutine(CheckForUpdate());

        public IEnumerator CheckForUpdate()
        {
            using (UnityWebRequest request = UnityWebRequest.Get(manifestUrl))
            {
                request.timeout = 10;
                yield return request.SendWebRequest();

                if (request.result != UnityWebRequest.Result.Success)
                {
                    CheckFailed?.Invoke(request.error);
                    yield break;
                }

                GameUpdateManifest manifest;
                try { manifest = JsonUtility.FromJson<GameUpdateManifest>(request.downloadHandler.text); }
                catch (Exception ex) { CheckFailed?.Invoke(ex.Message); yield break; }

                if (manifest != null && IsNewer(manifest.version, currentVersion))
                    UpdateAvailable?.Invoke(manifest);
            }
        }

        public static bool IsNewer(string remote, string local)
        {
            if (!Version.TryParse(remote, out Version remoteVersion)) return false;
            if (!Version.TryParse(local, out Version localVersion)) return false;
            return remoteVersion > localVersion;
        }

        public static void OpenStoreOrDownload(GameUpdateManifest manifest)
        {
            if (manifest != null && !string.IsNullOrWhiteSpace(manifest.storeUrl))
                Application.OpenURL(manifest.storeUrl);
        }
    }
}