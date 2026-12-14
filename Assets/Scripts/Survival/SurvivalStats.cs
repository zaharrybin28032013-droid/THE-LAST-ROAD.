using UnityEngine;
using System;

public class SurvivalStats : MonoBehaviour
{
    [SerializeField] private float maxHealth = 100f;
    [SerializeField] private float maxHunger = 100f;
    [SerializeField] private float maxThirst = 100f;
    [SerializeField] private float hungerLossPerMinute = 0.8f;
    [SerializeField] private float thirstLossPerMinute = 1.3f;

    public float Health { get; private set; }
    public float Hunger { get; private set; }
    public float Thirst { get; private set; }
    public event Action OnStatsChanged;

    private void Awake()
    {
        Health = maxHealth;
        Hunger = maxHunger;
        Thirst = maxThirst;
    }

    private void Update()
    {
        Hunger = Mathf.Max(0f, Hunger - hungerLossPerMinute / 60f * Time.deltaTime);
        Thirst = Mathf.Max(0f, Thirst - thirstLossPerMinute / 60f * Time.deltaTime);
        if (Hunger <= 0f || Thirst <= 0f)
            Health = Mathf.Max(0f, Health - 2f / 60f * Time.deltaTime);
        OnStatsChanged?.Invoke();
    }

    public void TakeDamage(float amount)
    {
        Health = Mathf.Clamp(Health - Mathf.Max(0f, amount), 0f, maxHealth);
        OnStatsChanged?.Invoke();
    }

    public void Eat(float amount)
    {
        Hunger = Mathf.Clamp(Hunger + Mathf.Max(0f, amount), 0f, maxHunger);
        OnStatsChanged?.Invoke();
    }

    public void Drink(float amount)
    {
        Thirst = Mathf.Clamp(Thirst + Mathf.Max(0f, amount), 0f, maxThirst);
        OnStatsChanged?.Invoke();
    }

    public void Heal(float amount)
    {
        Health = Mathf.Clamp(Health + Mathf.Max(0f, amount), 0f, maxHealth);
        OnStatsChanged?.Invoke();
    }
}