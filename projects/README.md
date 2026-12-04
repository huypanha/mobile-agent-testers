# Project flows

Each app keeps its own tester flow. A flow is a folder with:

| File | Required | Purpose |
|---|---|---|
| `flow.md` | yes | What to test. The agent reads this instead of the generic mission. It should tell the agent to follow `AGENT_BRIEF.md` for tools and the report format. |
| `personas.json` | yes | Personas for this app. Same shape as the repo root `personas.json`. `id` values are what `android_personas` and `ios_personas` select. |
| `project.json` | no | App id, display name, and the default persona lists. Leave `test_account.password` empty in git. |

Put the folder in the app repository as `agent-test/`. The mobile AI test workflow packs that folder and the agents use it. You can also commit a copy here as `projects/<name>/` and run with `-f project=<name>` when the app repo is not checked out.

`flow.md` from the app wins over `projects/<name>/` when both are provided. A `flow_url` zip wins over both.

Do not put real passwords in these files.
