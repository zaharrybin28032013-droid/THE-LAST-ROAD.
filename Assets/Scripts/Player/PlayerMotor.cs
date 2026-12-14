using UnityEngine;

[RequireComponent(typeof(CharacterController))]
public class PlayerMotor : MonoBehaviour
{
    [SerializeField] private float walkSpeed = 3.2f;
    [SerializeField] private float gravity = -18f;
    [SerializeField] private Transform view;
    private CharacterController controller;
    private Vector3 verticalVelocity;
    private Vector2 moveInput;

    private void Awake() => controller = GetComponent<CharacterController>();

    // Подключить к виртуальному джойстику через UnityEvent.
    public void SetMoveInput(Vector2 value) => moveInput = Vector2.ClampMagnitude(value, 1f);

    private void Update()
    {
        Vector3 forward = view ? view.forward : transform.forward;
        Vector3 right = view ? view.right : transform.right;
        forward.y = 0f;
        right.y = 0f;
        Vector3 move = (forward.normalized * moveInput.y + right.normalized * moveInput.x) * walkSpeed;

        if (controller.isGrounded && verticalVelocity.y < 0f) verticalVelocity.y = -2f;
        verticalVelocity.y += gravity * Time.deltaTime;
        controller.Move((move + verticalVelocity) * Time.deltaTime);
    }
}