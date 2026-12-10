using UnityEngine;

namespace DehkadehSabz.Client.Animals
{
    /// <summary>
    /// Lightweight procedural motion for the first village animal placeholders.
    /// This is transform animation, not a production skeletal rig.
    /// </summary>
    public sealed class FarmAnimalMotion : MonoBehaviour
    {
        public enum Species { Cow, Chicken }
        [SerializeField] private Species species = Species.Cow;
        [SerializeField] private Transform body;
        [SerializeField] private Transform head;
        [SerializeField] private Transform tail;
        [SerializeField] private Transform[] legs = new Transform[4];

        private Vector3 bodyRest;
        private Vector3 headRest;
        private Quaternion tailRest;
        private Quaternion[] legRest;
        private float phase;

        public void Configure(Species animalSpecies, Transform bodyPart, Transform headPart,
            Transform tailPart, Transform[] legParts)
        {
            species = animalSpecies;
            body = bodyPart;
            head = headPart;
            tail = tailPart;
            legs = legParts;
            CacheRestPose();
        }

        private void Awake()
        {
            if (body != null) CacheRestPose();
        }

        private void CacheRestPose()
        {
            bodyRest = body != null ? body.localPosition : Vector3.zero;
            headRest = head != null ? head.localPosition : Vector3.zero;
            tailRest = tail != null ? tail.localRotation : Quaternion.identity;
            legRest = new Quaternion[legs != null ? legs.Length : 0];
            for (int i = 0; i < legRest.Length; i++)
                legRest[i] = legs[i] != null ? legs[i].localRotation : Quaternion.identity;
            phase = Random.Range(0f, 6.28f);
        }

        private void Update()
        {
            float t = Time.time + phase;
            float speed = species == Species.Cow ? 1.8f : 3.1f;
            float bob = Mathf.Sin(t * speed) * (species == Species.Cow ? 0.025f : 0.045f);

            if (body != null)
                body.localPosition = bodyRest + Vector3.up * bob;

            if (head != null)
            {
                float nod = Mathf.Sin(t * (species == Species.Cow ? 0.85f : 1.7f));
                head.localPosition = headRest + Vector3.up * (species == Species.Cow ? -0.035f : 0.025f) * Mathf.Max(0f, nod);
                head.localRotation = Quaternion.Euler(species == Species.Cow ? nod * 4f : nod * 7f,
                    Mathf.Sin(t * 0.43f) * 5f, 0f);
            }

            if (tail != null)
            {
                float wag = Mathf.Sin(t * (species == Species.Cow ? 2.4f : 3.8f));
                tail.localRotation = tailRest * Quaternion.Euler(0f, wag * (species == Species.Cow ? 24f : 12f), wag * 5f);
            }

            if (legs == null || legRest == null) return;
            for (int i = 0; i < legs.Length; i++)
            {
                if (legs[i] == null) continue;
                float gait = Mathf.Sin(t * speed + (i % 2 == 0 ? 0f : Mathf.PI));
                float amount = species == Species.Cow ? 3f : 5f;
                legs[i].localRotation = legRest[i] * Quaternion.Euler(gait * amount, 0f, 0f);
            }
        }
    }
}