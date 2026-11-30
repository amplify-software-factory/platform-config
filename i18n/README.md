# i18n

Translation keys and base strings shared by more than one client.

**Status:** not yet populated.

**Adopt when:** two clients need the same user-facing string. Until then each client owns its own
bundle, and duplicating one label is cheaper than a shared package nobody else consumes yet.

## Launch languages
English and 简体中文, chosen by each user for themselves. Both ship from day one, so `zh` is not an afterthought locale.

## What goes here

- Base translation files per locale (`en.json`, `zh.json`)
- Shared key namespaces — common labels, error text, status words
- Key type definitions, so a consumer gets autocomplete and a missing key is a compile error

## What does not go here

- Copy that appears in one client only — it stays in that client's bundle.
- Legal text. That is `legal/`, versioned and hashed, because an acceptance points at it.
- Anything a translator should not see out of context. Keys carry feature dot-notation
  (`profile.edit.saveButton`) so the context travels with the string.
