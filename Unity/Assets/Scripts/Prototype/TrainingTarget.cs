using UnityEngine;
using ZeroHour.Progression;

namespace ZeroHour.Prototype
{
    public class TrainingTarget : MonoBehaviour
    {
        public void Hit()
        {
            if (PlayerProgression.Instance != null)
                PlayerProgression.Instance.AddExperience(10);
            transform.position = new Vector3(Random.Range(-12f, 12f), 0.8f, Random.Range(5f, 15f));
        }
    }
}