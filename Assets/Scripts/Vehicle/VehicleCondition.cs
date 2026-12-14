using UnityEngine;
using System;

public class VehicleCondition : MonoBehaviour
{
    [SerializeField] private float tankCapacity = 60f;
    [SerializeField] private float maxDurability = 100f;
    [SerializeField] private float fuelPerSecond = 0.002f;

    public float Fuel { get; private set; }
    public float Durability { get; private set; }
    public bool CanDrive => Fuel > 0f && Durability > 0f;
    public event Action OnVehicleChanged;

    private void Awake()
    {
        Fuel = tankCapacity;
        Durability = maxDurability;
    }

    public void TickEngine(float deltaTime)
    {
        if (CanDrive)
            Fuel = Mathf.Max(0f, Fuel - fuelPerSecond * deltaTime);
        OnVehicleChanged?.Invoke();
    }

    public void Refuel(float amount)
    {
        Fuel = Mathf.Clamp(Fuel + Mathf.Max(0f, amount), 0f, tankCapacity);
        OnVehicleChanged?.Invoke();
    }

    public void Damage(float amount)
    {
        Durability = Mathf.Clamp(Durability - Mathf.Max(0f, amount), 0f, maxDurability);
        OnVehicleChanged?.Invoke();
    }

    public void Repair(float amount)
    {
        Durability = Mathf.Clamp(Durability + Mathf.Max(0f, amount), 0f, maxDurability);
        OnVehicleChanged?.Invoke();
    }
}