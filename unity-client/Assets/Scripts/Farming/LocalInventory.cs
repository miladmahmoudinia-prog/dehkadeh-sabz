using System;
using System.Collections.Generic;
using UnityEngine;

namespace DehkadehSabz.Client.Farming
{
    /// <summary>
    /// Temporary in-memory inventory for the vertical slice.
    /// Replace with server-synchronized inventory before online release.
    /// </summary>
    public sealed class LocalInventory : MonoBehaviour
    {
        private readonly Dictionary<string, int> quantities = new Dictionary<string, int>();

        public event Action<string, int> QuantityChanged;

        public int GetQuantity(string itemId)
        {
            if (string.IsNullOrWhiteSpace(itemId))
                return 0;

            return quantities.TryGetValue(itemId, out int amount) ? amount : 0;
        }

        public void Add(string itemId, int amount)
        {
            if (string.IsNullOrWhiteSpace(itemId) || amount <= 0)
                return;

            int updated = GetQuantity(itemId) + amount;
            quantities[itemId] = updated;
            QuantityChanged?.Invoke(itemId, updated);
        }
    }
}
