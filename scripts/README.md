# scripts
The canonical config-pull implementation. **Every client depends on this path.**

`pull-config.sh` is the real script. Each client ships a thin bootstrap, run by `pnpm config:pull`, that
fetches it from here through the GitHub contents API and runs it:

```
https://api.github.com/repos/${GITHUB_ORG}/${PLATFORM_REPO}/contents/scripts/pull-config.sh
```

So this file is a **contract with a hardcoded path**. One implementation here rather than one copy per
client, because copies of fetch-and-unpack logic drift and the failure is a client silently running against
the wrong environment's config.

## What it does
1. Takes an environment (`main` | `prod`); else the checked-out branch when it is one of those; else `main`.
2. Fetches `backend-config/{env}/amplify_outputs.json`, `api-errors.json` and `schema-types/` from this repo.
3. Writes them where the client expects, all gitignored in the client.
4. Fails loudly on a missing token, an unknown environment, or a fetch that returns anything but the file.

`backend-config/<env>/` is a contract with the backend's `scripts/ci/publish-platform-config.sh`; change both together.

## Conventions
Shell scripts: kebab-case `.sh`, `#!/bin/bash`, `set -e`, `UPPER_SNAKE_CASE` globals, `lower_snake_case`
locals, a header comment stating purpose and usage, and emoji-prefixed exit messages.
