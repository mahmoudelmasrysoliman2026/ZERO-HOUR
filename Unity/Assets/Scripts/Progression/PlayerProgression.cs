using UnityEngine;

namespace ZeroHour.Progression
{
    public enum OperatorGender { Male, Female }
    public enum CosmeticTier { Starter, Uncommon, Rare, Epic, Legendary }

    public class PlayerProgression : MonoBehaviour
    {
        public static PlayerProgression Instance { get; private set; }

        public OperatorGender Gender { get; private set; }
        public int Level { get; private set; }
        public int Experience { get; private set; }
        public CosmeticTier OutfitTier => TierForLevel(Level);
        public CosmeticTier WeaponTier => TierForLevel(Level);

        private const string GenderKey = "zh_gender";
        private const string LevelKey = "zh_level";
        private const string XPKey = "zh_xp";

        private void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
            DontDestroyOnLoad(gameObject);

            Gender = (OperatorGender)PlayerPrefs.GetInt(GenderKey, 0);
            Level = Mathf.Max(1, PlayerPrefs.GetInt(LevelKey, 1));
            Experience = Mathf.Max(0, PlayerPrefs.GetInt(XPKey, 0));
            Save();
        }

        public void ChooseGender(OperatorGender gender)
        {
            Gender = gender;
            PlayerPrefs.SetInt(GenderKey, (int)gender);
            PlayerPrefs.Save();
        }

        public void AddExperience(int amount)
        {
            if (amount <= 0) return;
            Experience += amount;
            while (Experience >= ExperienceToNextLevel(Level))
            {
                Experience -= ExperienceToNextLevel(Level);
                Level++;
            }
            Save();
        }

        public bool IsTierUnlocked(CosmeticTier tier) => Level >= MinimumLevel(tier);

        public static int MinimumLevel(CosmeticTier tier)
        {
            switch (tier)
            {
                case CosmeticTier.Uncommon: return 3;
                case CosmeticTier.Rare: return 7;
                case CosmeticTier.Epic: return 12;
                case CosmeticTier.Legendary: return 20;
                default: return 1;
            }
        }

        public static CosmeticTier TierForLevel(int level)
        {
            if (level >= 20) return CosmeticTier.Legendary;
            if (level >= 12) return CosmeticTier.Epic;
            if (level >= 7) return CosmeticTier.Rare;
            if (level >= 3) return CosmeticTier.Uncommon;
            return CosmeticTier.Starter;
        }

        private static int ExperienceToNextLevel(int level) => 100 + (level - 1) * 50;

        private void Save()
        {
            PlayerPrefs.SetInt(LevelKey, Level);
            PlayerPrefs.SetInt(XPKey, Experience);
            PlayerPrefs.SetInt(GenderKey, (int)Gender);
            PlayerPrefs.Save();
        }
    }
}