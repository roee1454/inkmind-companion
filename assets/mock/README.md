# Offline (mock) API responses

Served by `MockApiAdapter` when the app runs with `--dart-define=MOCK_API=true`.

- `manifest.json` lists the categories (one folder per app area).
- `<category>/routes.json` maps `METHOD path` (`{param}` allowed) to a response: `file` (JSON in the same folder),
  optional `status` (default 200) and optional `handler` (Dart logic for stateful routes; it receives the file as a template).
- `errors/*.json` are the problem+json bodies the mock can return.
- Seeds (`staff/owner.json`, `settings/studio.json`) are the initial in-memory state.

To mock a new endpoint: add a JSON file, add a line to the category's `routes.json`, done. Use a `handler` only when the response depends on state.

## Presets (which data the mock starts with)

A preset is one file, `presets/<id>.json`, plus a line in `presets/index.json` (that is what the picker lists). It only
says what differs from the base seed in this folder. Everything it does not mention is the base data.

| Key | What it does |
| --- | --- |
| `needsBootstrap` | The server has no owner yet: the app opens first-owner setup. |
| `defaultRole` | `admin` / `staff`: role of any email that is not on the team (default: owner). Team emails always sign in as themselves. |
| `latencyMs` | Answer delay (default 250). |
| `patch` | `{ "staff/owner.json": { "phone": "" } }`: shallow-merge fields over a base file. |
| `files` | `{ "customers/list.json": { "items": [], "nextCursor": null } }`: replace a base file completely. |
| `dataset` | A generated, deterministic studio (team, customers, projects, payments, conversations); keys in `lib/core/api/mock/mock_dataset.dart`. |
| `setup` | State of the studio setup (13 steps in 3 stages) and the settings pages behind it: `whatsappConfigured`, `whatsappTest` (`"fail"`), `whatsappErrors`, `googleConfigured`, `paymentInstructions`, `depositRequired`, `depositAmount`, `faq`, `closures`, `healthForm`, `reviewLink`, `notifications`, `projectPolicy`, `ai`, `dismissed`, `cardDismissed` (full list in `lib/core/api/mock/setup_mock.dart`). Work hours, calendar, portfolio and team come from the dataset's staff; the past chats step is done when `past_chats/list.json` has any. |
| `faults` | Requests that fail on purpose: `{ "path": "<regex>", "kind": "status"\|"connection", "status": 500, "every": 3, "after": 0, "times": null }`. |

**Choosing one.** Manual: the "נתוני דמו" button on the sign-in and first-setup pages, or `?preset=<id>` on the address
(web), or `--dart-define=MOCK_PRESET=<id>`. Switching starts the app over, signed out. Tests:
`MockApiAdapter(presetId: 'empty_studio', latency: Duration.zero)`, see `test/core/mock_presets_test.dart`.

**Adding data for a new screen** (projects, calendar, ...): add its JSON and routes as usual. Every preset serves it
right away. To vary it per preset, use `files` / `patch` with that file's path, or read the generated
`customers/overviews.json` (every project and payment of the dataset is in it) from your handler.

Every preset is parsed through the generated DTOs by `test/core/mock_presets_test.dart`; add the new endpoint to that
test so the presets cannot drift from the server.
