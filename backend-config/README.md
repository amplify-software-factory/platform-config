# backend-config

Everything a client needs to reach the backend, published by backend CI after every deploy.

Empty in the template. `main/` and `prod/` appear on their own in your copy, each on the first deploy of that
backend branch.

**WARNING: never hand-edit anything under this folder.** CI rewrites it on the next deploy, so an
edit here is work that disappears without an error. Fix the source in the backend repo instead.

## Shape, once CI has run

```
backend-config/
├── main/
│   ├── amplify_outputs.json     Cognito ids, the AppSync endpoint, the S3 bucket, the API key
│   ├── api-errors.json          the backend's API error catalog
│   └── schema-types/
│       ├── client-schema.ts     entry point — re-exports Schema
│       ├── resource.ts          the frontend-safe schema definition
│       ├── enums.ts, enum-values.ts
│       ├── custom-types.ts
│       ├── staff-audiences.ts
│       ├── models/              one file per model group
│       └── operations/          one file per operation group
└── prod/                        same shape, written by the backend's prod branch
```

One folder per backend branch. The backend has exactly two, so this has exactly two.

## How a client uses it

```typescript
import { generateClient } from 'aws-amplify/data'
import type { Schema } from 'schema-types/client-schema'

const client = generateClient<Schema>()

// Derive model types from the schema — never hand-declare them (universal §3.4, §3.5)
type User = Schema['User']['type']
```

The backend owns every shared enum, so a client that redeclares one has built a mirror that drifts
silently. Derive, always.

## What does not go here

- Anything a human wrote. Legal text is in `legal/`, shared values are in the sibling folders.
- Secrets. This file is readable by every client; secrets stay in the backend's secret store.
