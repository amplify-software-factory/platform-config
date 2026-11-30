# contracts

Formal interface definitions for callers outside this organisation.

**Status:** not yet populated.

**Adopt when:** something outside the org calls the product, or the product exposes a webhook. There is no public
API today, so there is nothing to hold stable.

## What goes here

- OpenAPI specifications
- Webhook payload schemas
- Interface types a partner compiles against
- API version manifests

## What does not go here

- **The backend's own schema types.** Those are generated into `backend-config/{env}/schema-types/` and
  are for our clients, not for third parties. Publishing them as a contract would freeze our internal
  model into somebody else's build.
- Anything between our own repos. That is the schema types too — a contract is a promise to a stranger,
  and a promise is expensive.
