using UnityEngine;

namespace DehkadehSabz.Client.Animals
{
    /// <summary>
    /// Small runtime facade for the imported animal Animator Controller.
    /// Call Walk(), Eat(), or Idle() from gameplay/interaction code.
    /// </summary>
    [RequireComponent(typeof(Animator))]
    public sealed class FarmAnimalController : MonoBehaviour
    {
        private static readonly int WalkTrigger = Animator.StringToHash("Walk");
        private static readonly int EatTrigger = Animator.StringToHash("Eat");
        private static readonly int IdleTrigger = Animator.StringToHash("Idle");

        private Animator animator;

        private void Awake()
        {
            animator = GetComponent<Animator>();
            animator.applyRootMotion = false;
        }

        public void Walk()
        {
            if (animator != null) animator.SetTrigger(WalkTrigger);
        }

        public void Eat()
        {
            if (animator != null) animator.SetTrigger(EatTrigger);
        }

        public void Idle()
        {
            if (animator != null) animator.SetTrigger(IdleTrigger);
        }
    }
}