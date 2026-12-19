# Inkmind Companion

The studio staff app (Flutter, Hebrew, right to left) for the Inkmind server in `../server`.

## Run

Flutter is not on PATH here: `export PATH=$HOME/packages/flutter/bin:$PATH`.

```bash
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
flutter test
flutter analyze
```

`API_BASE_URL` defaults to `http://localhost:3000`.

## Run in a browser against a local server

The web build uses real paths (`/invite?token=...`, not `#/...`), so the host must answer every path with `index.html` (a single-page fallback) and the server must know the web origin:

```bash
# server: an empty throwaway database, so the first-owner setup shows; mail goes to the log, links included
#   WEB_ORIGIN=http://localhost:8081 APP_URL=http://localhost:8081, on port 3100
# app:
flutter build web --release --no-web-resources-cdn --dart-define=API_BASE_URL=http://localhost:3100
# serve build/web on port 8081 with the fallback (python's http.server has none; any real static host does)
```

`WEB_ORIGIN` turns on CORS with credentials and the `httpOnly` refresh cookie for web (BC-013); `APP_URL` is what the mailed invite and reset links point at. A browser with no session logs one 401 on the first load: the app asks the server whether the cookie still holds a session.

## API client

`packages/inkmind_api` is generated from the server's `openapi.json`; never edit it. After the server's API changes, from `../server` (needs Docker):

```bash
DART_OUT=../companion/packages/inkmind_api pnpm client:dart
```

That copies the package in and runs `dart pub get` and build_runner when `dart` is on PATH.

Screens never use the generated classes directly: a feature's `data/` repository wraps them, and everything goes through `lib/core/api/`:

- `api_client.dart` builds the HTTP stack (Dio, auth interceptor, `X-Client: web` and cookies on web).
- `auth_interceptor.dart` adds the bearer token and, on a 401 from a protected route, refreshes once and replays the request.
- `problem_mapper.dart` turns the server's `application/problem+json` into an `AppError(code, message)`; `guard` is the wrapper repositories use.

## Test against a real server

`test/core/live_server_test.dart` is skipped unless a server is named. Use the server's throwaway-database harness, not your dev database:

```bash
# in ../server
pnpm dev:flow --until studio-setup --keep      # API on http://localhost:3100, fake WhatsApp
# in this folder
flutter test test/core/live_server_test.dart --dart-define=LIVE_API=http://localhost:3100 \
  --dart-define=LIVE_EMAIL=owner@flow.test --dart-define=LIVE_REFRESH_TOKEN=<a refresh token of that member>
```

Without the email and refresh token the session test is skipped; the rest need only `LIVE_API`.

## Session and routing

- `lib/core/auth/session_controller.dart` owns who is signed in: restores the session at startup, signs in and out, and refreshes the access token (one refresh at a time). The refresh token is kept in secure storage on mobile and in the server's httpOnly cookie on web. A refresh the server rejects ends the session; a network failure keeps it.
- `lib/core/routing/route_guard.dart` is the one place that decides where the user may be (pure function, table-tested). `lib/app/app_router.dart` wires it to go_router.
- Startup: splash, then setup (fresh server), login, onboarding (unfinished) or home. A link opened while signed out is remembered and reopened after login.
- `/playground` exists in debug builds only.

## Auth screens

`lib/features/auth/` holds first-owner setup, login, forgot and reset password, and invite acceptance, from the Penpot "Screens / Auth" and "Admin Setup" pages. Each screen has a form notifier in `state/` (validate, send, sort a failure into a field message or a banner) and shares `widgets/auth_scaffold.dart` (phone layout, or form beside a brand panel from 1024 px wide). Validation mirrors the server's in `core/forms/field_rules.dart`; the server stays the authority.

## Onboarding wizard

`lib/features/onboarding/` is first-run setup, shown at `/onboarding` until the server says it is complete: welcome, [studio name, only if missing], phone, portfolio link, working hours, Google Calendar (optional), invite a team member (optional), then finish.

- `state/wizard_controller.dart` loads what the server knows (`/onboarding/gaps`, the member's own details), keeps the drafts, and saves each step when it is finished, so leaving halfway loses nothing already saved. It opens at the welcome page, or at the calendar step when nothing required is missing.
- Finishing calls `/onboarding/complete`. If the server refuses (`onboarding_incomplete`) the "incomplete" page names what is missing and leads to that step.
- Google Calendar: the app opens Google's consent page (`core/platform/url_opener.dart`) and, when the app comes back to the foreground, asks the server whether access was granted. One working window per day; the server accepts several.
- The invite link is shown once (the server stores only its hash).

## App shell and deep links

`lib/features/shell/destinations.dart` is the one list of pages (path, Hebrew label, icon) behind the bottom bar (four tabs and "More"), the side navigation (from 1024 px wide, every page), the More sheet and the router. Each page is a placeholder until its feature is built.

A page's path is its web URL, its in-app route and its deep link, all the same string (`/chats`, `/customers`, `/settings`, ...). A path the app does not know opens home. A link opened while signed out leads to login and returns to the page afterwards.

Native links:

- **Android:** `https://<host>/invite` and `/reset-password` open the app (App Links, the paths the server lists in `/.well-known/assetlinks.json`), and `inkmind://app/<path>` opens any page, for example `adb shell am start -a android.intent.action.VIEW -d inkmind://app/chats`. The host is the server's `APP_URL`; set it with `-PappLinkHost=app.example.com` (default `app.inkmind.studio`, unconfirmed). The server also needs `ANDROID_PACKAGE` and `ANDROID_CERT_SHA256` for verification to pass.
- **iOS:** the `inkmind://` scheme works. Universal links are prepared in `ios/Runner/Runner.entitlements` but not attached to the target, because Associated Domains needs a paid developer team and the host: add the capability in Xcode and the server's `APPLE_TEAM_ID` and `IOS_BUNDLE_ID` (`com.inkmind.companion.companion`).

## Layout

`lib/theme` (tokens from Penpot), `lib/ui` (design-system components), `lib/core` (API, auth session, routing guard, errors, config), `lib/app` (the app, router and splash; may import features), `lib/playground` (component catalog, dev only). Features go in `lib/features/<name>/` with `data/`, `state/`, `screens/`, `widgets/`.

## Known gaps

- **Pages:** the 12 destinations are placeholders (home, chats, calendar, customers, projects, payments, assistant, notifications, team, closures, FAQ, settings). Sign-out lives on the settings placeholder.
- **Not run on a device:** nothing here ran on a phone. iOS cannot be built on Linux, and the Android toolchain here lacks `cmdline-tools`. The secure token storage, native deep links and the Google Calendar round trip are unverified outside unit tests and the web build.
- **Link host:** `app.inkmind.studio` in `android/app/build.gradle.kts` and `ios/Runner/Runner.entitlements` is a guess; set the server's real `APP_URL`. iOS universal links are not attached to the Xcode target (needs a paid team).
- **Used invite links** show "invitation not found": the server clears an accepted invite's token, so it never answers "already accepted" for them.
- **Hours:** one working window per day (the server accepts several).
- **Not in the app yet:** push notification registration, the dashboard setup-checklist card, the Penpot Admin Setup screens still lack the studio-name field the setup form has.
