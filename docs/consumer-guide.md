# Consumer guide

For someone wiring a client — `app`, `web` or `admin-console` — to this repo.

## What you pull, and where it lands

| From here | Lands in your repo as | Gitignored there? |
|---|---|---|
| `backend-config/{env}/amplify_outputs.json` | `amplify_outputs.json` at the repo root | yes |
| `backend-config/{env}/api-errors.json` | `api-errors.json` at the repo root | yes |
| `backend-config/{env}/schema-types/` | `src/schema-types/` | yes |

All three are gitignored in every client on purpose (frontend §6.5). They are generated, this repo is their
home, and a committed copy in a client is a second source of truth that goes stale without warning.

## Setup

```bash
# .env in your client repo
GITHUB_TOKEN=<a PAT with read access to platform-config>
GITHUB_ORG=<your GitHub organization>
PLATFORM_REPO=platform-config
```

Then:

```bash
pnpm config:pull         # the checked-out branch when it is main or prod, else main
pnpm config:pull prod    # explicit
```

Your `pnpm config:pull` script is a bootstrap — it downloads the canonical script from
`platform-config/scripts/pull-config.sh` and runs it. **Don't add logic to the bootstrap.** Fix or
extend the canonical script here, or three clients drift.

## Using the schema types

```typescript
import { generateClient } from 'aws-amplify/data'
import type { Schema } from 'schema-types/client-schema'

const client = generateClient<Schema>()

type User = Schema['User']['type']
type CreateUserInput = Schema['User']['createType']
```

Derive every model and enum type from `Schema`. Never hand-declare a union mirroring a backend enum —
the backend owns them, and a hand-written mirror drifts with no compiler warning (universal §3.4, §3.5).
Handle unknown enum values gracefully so a new backend value cannot crash an older client.

## When config looks wrong

| Symptom | Cause |
|---|---|
| `pnpm config:pull` 404s | the bootstrap points at the wrong org or repo, or `scripts/pull-config.sh` is missing here |
| Config file empty or invalid JSON | the backend deploy that publishes it failed; check its CI log |
| `schema-types/` missing a file | the publish step ran partially; re-run the backend deploy |
| 401 from the API | `GITHUB_TOKEN` lacks read access to this repo, or has expired |
| Types compile but runtime 401s | you pulled `main` config and are pointing at `prod`, or the reverse |

## Watch this repo

Set **Watch → Custom → Releases**, or watch commits to `backend-config/`. A config change here is a
change to your app's runtime that produces no commit in your repo, so nothing else tells you.
