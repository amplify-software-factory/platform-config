# feature-flags

Flag definitions shared across clients.

**Status:** not yet populated.

**Adopt when:** a flag service exists (AWS AppConfig, or similar). A flag file with no evaluator is
just a constant in an awkward place.

## What goes here

- Flag definitions — name, type, default, and a one-line description of what it gates
- Per-environment defaults, main against prod
- Key type definitions, so a typo is a compile error rather than a silently-false flag

## What does not go here

- Evaluation logic. That is each client's service layer.
- A/B test configuration or analytics. Different concern, different tooling.
- **A flag standing in for a decision nobody made.** A permanent flag is a fork in the product with
  no owner; give each one an expected removal condition when you add it.
