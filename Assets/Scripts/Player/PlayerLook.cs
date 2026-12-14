using UnityEngine;

public class PlayerLook : MonoBehaviour
{
    [SerializeField] private Transform cameraRoot;
    [SerializeField] private float sensitivity = 2.2f;
    [SerializeField] private float minPitch = -75f;
    [SerializeField] private float maxPitch = 75f;
    private float pitch;

    // Подключи к мобильной зоне обзора. delta — смещение пальца.
    public void Look(Vector2 delta)
    {
        pitch = Mathf.Clamp(pitch - delta.y * sensitivity * Time.deltaTime, minPitch, maxPitch);
        if (cameraRoot != null)
            cameraRoot.localRotation = Quaternion.Euler(pitch, 0f, 0f);
        transform.Rotate(Vector3.up, delta.x * sensitivity * Time.deltaTime);
    }
}