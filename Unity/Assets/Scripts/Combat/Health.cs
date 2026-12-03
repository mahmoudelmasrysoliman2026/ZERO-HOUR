using UnityEngine;
using UnityEngine.Events;

namespace ZeroHour.Combat
{
    public sealed class Health : MonoBehaviour
    {
        [SerializeField] private float maxHealth = 100f;
        [SerializeField] private UnityEvent onDied;

        public float CurrentHealth { get; private set; }

        private void Awake()
        {
            CurrentHealth = maxHealth;
        }

        public void TakeDamage(float amount)
        {
            if (CurrentHealth <= 0f || amount <= 0f)
                return;

            CurrentHealth = Mathf.Max(0f, CurrentHealth - amount);
            if (CurrentHealth <= 0f)
            {
                onDied?.Invoke();
                gameObject.SetActive(false);
            }
        }

        public void RestoreFullHealth()
        {
            CurrentHealth = maxHealth;
            gameObject.SetActive(true);
        }
    }
}