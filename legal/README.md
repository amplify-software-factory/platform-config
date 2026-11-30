# legal
The versioned text every client renders and every acceptance points at.

An acceptance is a `LegalAcceptance` row carrying the document type, the **version**, a SHA-256 of the
exact rendered text, and the locale the user actually read. So the text here is evidence, not content.

**Status:** no documents authored yet. `manifest.json` lists both types with `current: null`.

## Versions are dates
A version is an ISO date, not `v1`:

```
legal/
├── manifest.json                     which version is live, per document
├── terms-of-use/
│   ├── 2026-09-01.md                 immutable once shipped
│   ├── 2026-09-01.zh.md              locale variants alongside, suffixed
│   └── 2026-11-14.md                 a later version; the earlier file is never touched
└── privacy-policy/
    └── 2026-09-01.md
```

A folder per document type, and **the folder names are not ours to invent**: each maps 1:1 to a
`LegalDocumentType` value in the backend repo, UPPER_SNAKE_CASE to kebab-case:

| Enum value | Folder |
|---|---|
| `TERMS_OF_USE` | `terms-of-use/` |
| `PRIVACY_POLICY` | `privacy-policy/` |

**A folder appears when it holds a document.** `manifest.json` carries the full list instead.

## Rules
1. **Immutable once shipped.** Never edit a dated file after a build has consumed it. The user's acceptance stores a hash of what they saw, and editing the text makes that hash a lie. A material change is a new dated file.
2. **`manifest.json` decides what is current.** Clients read it to know which version to prompt for. Bumping `current` re-prompts every consumer on their next config pull.
3. **English first, locales follow.** Ship `YYYY-MM-DD.md`, then `YYYY-MM-DD.{locale}.md` beside it. The acceptance record stores the locale actually shown, so a translation is a legal artifact and not a convenience.
4. **The backend owns the type list.** A new document type is an enum value in `amplify/data/enums.ts`, deployed first, then a folder here. Never the other way round.
5. **One value per distinct purpose.** An acceptance bundling several purposes is not consent to any of them.
