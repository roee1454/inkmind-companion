# Offline (mock) API responses

Served by `MockApiAdapter` when the app runs with `--dart-define=MOCK_API=true`.

- `manifest.json` lists the categories (one folder per app area).
- `<category>/routes.json` maps `METHOD path` (`{param}` allowed) to a response: `file` (JSON in the same folder),
  optional `status` (default 200) and optional `handler` (Dart logic for stateful routes; it receives the file as a template).
- `errors/*.json` are the problem+json bodies the mock can return.
- Seeds (`staff/owner.json`, `settings/studio.json`) are the initial in-memory state.

To mock a new endpoint: add a JSON file, add a line to the category's `routes.json`, done. Use a `handler` only when the response depends on state.
