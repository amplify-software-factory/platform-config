# design-tokens

Colours, spacing, typography, radii and shadows shared by every client.

**Status:** not yet populated.

**Adopt when:** a second client renders UI. `app` owns its tokens locally today and that is correct
— one consumer does not need a shared package (universal §7, promote on the second use).

## What goes here

- Colour primitives, and the semantic aliases over them
- Spacing and sizing scales
- Typography — families, sizes, weights
- Shadow and radius scales
- Emitted so both React Native and the web can consume it (JSON, or TS that compiles for both)

## What does not go here

- Component styles. Those stay in the component, in each client.
- Platform-specific shadow handling — iOS shadow versus Android elevation is the client's problem.
- **Single-use semantic names.** Tokens use scale keys (`shadows.md`), never `shadows.card`; the consumer decides the context (frontend §9).
