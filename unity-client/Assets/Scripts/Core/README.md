# Core layer

Core contains application lifecycle and cross-feature contracts only.
Feature-specific rules belong in their own modules (Farming, Construction,
Inventory, Production, Orders, Social). UI and scene objects must not own
authoritative economy rules.
