# monthra-app

The Monthra app: personal finance for **web, Android and iOS** from a single **Flutter** codebase, built on `shadcn_ui` and Lucide icons.

> Status: design system, languages and preferences, API client. The screens arrive one pull request at a time (roadmap in [CLAUDE.md](CLAUDE.md)). Until the first screens, local and staging builds open on the design system catalog; production shows the brand page.

## Requirements

- Flutter **3.47.8** (stable; pinned in `pubspec.yaml`, CI installs the same version)
- Chrome for the web, Xcode for iOS, Android Studio or the Android SDK (JDK 17) for Android
- Docker, for the nginx image and the compose files
- [`gitleaks`](https://github.com/gitleaks/gitleaks) for `make lint`
- The API from [monthra-server](https://github.com/NickeAlves/monthra-server) running locally (`make up` there) on `localhost:8080`

```bash
make deps      # flutter pub get, exactly as locked
make help      # every target
```

## Environments and flavors

Each build reads one file of `env/` through `--dart-define-from-file` (no secrets, so they are committed):

| `APP_ENV` | File | Mobile flavor | Bundle / application id |
|---|---|---|---|
| `local` | `env/local.json` | `dev` | `com.nickealves.monthra.dev` ("Monthra Dev") |
| `staging` | `env/staging.json` | `staging` | `com.nickealves.monthra.staging` ("Monthra Staging") |
| `production` | `env/production.json` | `prod` | `com.nickealves.monthra` ("Monthra") |

Besides `APP_ENV`, `API_BASE_URL` and `SENTRY_DSN`, each file holds `APP_PUBLIC_URL` (the web app's origin, which serves the captcha page devices load) and `TURNSTILE_SITE_KEY` (Cloudflare Turnstile, public). Locally they are `http://localhost:3000` and Cloudflare's testing key `1x00000000000000000000AA`; staging and production stay empty until the Cloudflare account and the domains exist, and without them a captcha request reads as "try again later".

The app refuses to start on a mismatch (unknown `APP_ENV`, a flavor of another environment, a mobile build without `API_BASE_URL`, an address that is not an origin, a malformed site key, or http outside local).

- **Web** always calls the API on its own origin (`/api/v1`), so the auth cookies (`SameSite=Strict`) work and the CSP keeps `connect-src 'self'`. Something in front routes `/api` and what the AI assistants call (`/mcp`, `/oauth/`, `/.well-known/oauth-*`): `web_dev_config.yaml` under `flutter run`, nginx in Docker, the monthra-infra proxy on a deployment. `API_BASE_URL` is ignored on the web.
- **Mobile** uses `API_BASE_URL`. The staging and production values stay empty until the domains exist (step 5, infra).

## Running locally

**Web with hot reload** (port 3000, the origin the server's local `.env` allows; `/api` goes to `localhost:8080`):

```bash
make run-web
```

**Mobile** (iOS simulator or Android emulator):

```bash
make run                       # dev flavor, env/local.json
make run FLAVOR=staging        # other flavors
```

The Android emulator reaches the host as `10.0.2.2`: `flutter run --flavor dev --dart-define-from-file=env/local.json --dart-define=API_BASE_URL=http://10.0.2.2:8080 --dart-define=APP_PUBLIC_URL=http://10.0.2.2:3000`. Only the `dev` flavor allows cleartext http (to `localhost`, `127.0.0.1` and `10.0.2.2`).

**Docker** (the nginx image, as deployed):

```bash
make network    # once: docker network create monthra-net
make up         # http://localhost:3000, /api proxied to monthra-api:8080 on monthra-net
make smoke      # routes, CSP nonce, security headers
make logs
make down
```

## Staging

```bash
make staging-up     # the staging build (env/staging.json) on http://localhost:3000
make staging-down
```

**Railway:** the image proxies `/api` (and the assistants' addresses) to `API_UPSTREAM` (`host:port`, default `monthra-api:8080` for the compose network). On the app service set `API_UPSTREAM=<server service name>.railway.internal:8080` (private networking) and, for a staging service, the build variable `FLUTTER_ENV=staging` (the Dockerfile builds `production` when the argument is missing; `docker compose` and `make build` pass `local`); the public domain targets port 8080. The resolver comes from the container's `/etc/resolv.conf`, so the same image works in both places.

**`PUBLIC_ORIGIN`** (runtime, `https://host` with no path) is the site's public address. Without it every page answers `X-Robots-Tag: noindex` and there is no sitemap: leave it unset on staging. Set it in production to let search engines in; the container refuses to start while the privacy policy has fields to fill in (see [Public page](#public-page)).

Production uses `https://monthra-app-production.up.railway.app` since 2026-12-31. When a custom domain replaces it, change the variable to the new address, redirect the old address to it and submit the new `/sitemap.xml` to the search engines. A staging environment duplicated from production copies the variable: remove it there.

A real staging deployment sits behind the monthra-infra proxy (TLS, routing of `/api`, `/mcp`, `/oauth/` and `/.well-known/oauth-*`). The server's `HTTP_TRUSTED_PROXIES` must then name that proxy, so rate limits see the client's address.

## Public page

`/` (pt-BR), `/es` and `/en` are plain HTML, built from `landing/` into `web/landing/`, and so is the privacy policy (`/privacidade`, `/es/privacidad`, `/en/privacy`). Someone signed in on the browser goes on to `/dashboard`; `/?ver=1` shows the page anyway.

```bash
make landing         # rebuild after editing landing/ (commit the result)
make landing-check   # fails on a stale page or a text missing from a language
```

- **Texts:** `landing/strings/{pt,es,en}.json`, the same keys in each.
- **Privacy policy:** fill in `landing/controller.json` (`name`, `email`, `database.*` with the country of the database in each language, `updated` as `YYYY-MM-DD`), review the text (it is a technical draft, not legal advice) and run `make landing`. Until then the pages carry a draft notice.
- **Share images:** `web/landing/og-{pt,es,en}.png`, 1200 × 630.
- With `make run-web` the app answers `/`; the page is at `/landing/pt.html`.

## Builds

```bash
make build-web                   # build/web for production
make build-apk FLAVOR=prod       # obfuscated release APK (symbols in build/symbols)
make build-ios FLAVOR=prod       # obfuscated release, unsigned
make build                       # nginx image (FLUTTER_ENV=local|staging|production)
```

Release builds are obfuscated (`--obfuscate --split-debug-info=build/symbols`); keep the symbols of a release to read its crash stacks. Android release builds are signed with the debug key until the store keys exist.

## The web image

`Dockerfile` builds the web app with Flutter 3.47.8 from its git tag (checked against the release commit, since no maintained image ships 3.47) and serves it with `nginxinc/nginx-unprivileged` (non-root, port 8080, read-only filesystem). `nginx/nginx.conf`:

- **CSP without `unsafe-inline`:** nginx writes a fresh nonce (the request id) on the script tags of every `index.html` (`boot.js` and the bootstrap); `web/flutter_bootstrap.js` hands it to the engine, which tags the styles and scripts it creates. CanvasKit and the fallback fonts are bundled (`--no-web-resources-cdn`), so nothing loads from another origin; `--csp` keeps the JavaScript free of `eval`; Trusted Types are enforced.
- HSTS, `nosniff`, `frame-ancestors 'none'` / `X-Frame-Options: DENY`, `Referrer-Policy`, a restrictive `Permissions-Policy`, COOP/CORP, no nginx version.
- SPA routing: paths without an extension serve the app (`/verify-email`, `/budgets`), a missing file is a 404.
- **Browser cache:** `tool/version_web_build.dart` moves the build's files to `/static/<group>-<hash>/` (`engine`: CanvasKit, `assets`, `app`: the compiled code, `shell`: boot script and splash, `landing`: the public pages' CSS and JavaScript), served as `max-age=31536000, immutable`. The hash follows the content of the group, so a deploy that only changes the code leaves the engine and the fonts cached. The pages, `flutter_bootstrap.js`, the icons and the captcha page keep their addresses and answer `no-cache` (ETag). A page caught by a deploy halfway through its start reloads once.
- `/api` goes to `API_UPSTREAM`, written at start by `nginx/entrypoint.d/40-api-upstream.sh` (it refuses anything but `host:port`).
- Precompressed `.br` and `.gz` files (`brotli_static`, `gzip_static`); a JSON access log without query strings.

**First load.** `scripts/first-load-size.sh [url]` adds up what a first visit downloads before the first frame, for Chromium (WebAssembly build) and for Safari and Firefox (JavaScript build), and fails over the budget (2700 and 3600 KB); CI runs it on the image. `web/index.html` preloads the fonts, and the public page downloads the engine and the code while idle (`web/landing/app-prefetch.js`), except with data saver on or on a 2G/3G network, where the browser says so. To time it in headless Chromium, turn WebGL on (`--use-angle=swiftshader --enable-unsafe-swiftshader`): without it `flutter.js` falls back to the JavaScript build, which Chrome on a phone does not use.

## Design system

`lib/core/design_system/` (import `design_system.dart`) holds everything a screen draws with. Screens never write a color, size, radius or duration by hand.

- **Tokens** (`tokens/`): the brand palette and the color roles of both themes (`MonthraColorSchemes`, plus `income`, `expense`, `warning`, `accentText` and `skeleton` through the `MonthraColors` extension on `ShadColorScheme`), spacing on a 4 px grid (`MonthraSpacing`), radii 7 to 12 (`MonthraRadii`), no shadows, motion (150 to 250 ms, `easeOutCubic`, zero when the platform asks for less motion), breakpoints (mobile < 640 <= tablet <= 1024 < desktop) and the type scale (`MonthraTypography`: Inter 400/500, Inter's dynamic tracking, tabular figures for amounts).
- **Look** ("Silêncio"): neutrals and one accent. The primary button is ink (off-white in dark); the brand green marks only the brand, focus, "on" states, money in and the charts; money out reads in ink with its minus; red is for errors, and a destructive button is its red label in a hairline. Icons are Lucide at a 1.5 px stroke (the `300` weight, `LucideIcons.house300`).
- **Theme** (`theme.dart`): `monthraTheme(brightness, density:)` builds the light and dark `ShadThemeData`. Buttons are drawn at 34 px on every layout (`sm` 30, `lg` 38), each inside a `MonthraTapTarget` that gives it a 44 px touch target on phones and tablets; fields are 44 px for touch and 34 px on a desktop (`MonthraDensity`).
- **Components** (`components/`): `MonthraSection` (a hairline and a title, no box: lists, figures and charts), `MonthraCard` (forms and what must stand apart; tappable cards get keyboard focus, hover and a focus ring), `MonthraTapTarget` (a 44 px touch target around a smaller control), `ButtonIcon` / `ButtonLabel(busy:)` (a spinner on the button whose request runs, the width unchanged; every button also deepens while pressed), `AmountText` (minor units in the locale's format, colored and signed by kind, counting to new values), `CategoryIcon`/`CategoryDot`/`CategoryBadge` (a category's Lucide icon on a neutral tile, its color as a dot), `IconTile` (any glyph on that tile), `TransactionTile` (a transaction's row: icon, title, details, badges and the signed amount), `SegmentedChoice` (one of a few options as a row of buttons), `showMonthraConfirm` / `showMonthraChoice` (a question with two answers, or with a stack of them), `EmptyState`, `ErrorState`, `Skeleton`/`SkeletonText` (pulsing in step, still under reduced motion) and `ButtonLabel` (a button label that shortens instead of overflowing at large text sizes).
- **Money** (`lib/core/money/`): `Currency` (BRL, USD, EUR) and `MoneyFormat.format(minor, currency, locale)`: `R$ 1.234,56` / `US$ 1.234,56` in pt-BR, `1.234,56 €` in es-ES, `$1,234.56` in en-US, the typographic minus (U+2212), exact up to the API's 10^13 cents. `MoneyFormat.compact` rounds for tight spots such as chart axes (`8,5 mil`, `8.5K`; with a currency, `R$ 8,5 mil`).
- **Charts** (`charts/`, on [fl_chart](https://pub.dev/packages/fl_chart)): `MonthraDonutChart` (parts of a whole on a thin ring), `MonthraBarChart` (side-by-side bars per group, one group highlighted) and `MonthraLineChart` (a line over a soft fill; a null value leaves a gap). They are styled from the theme: thin horizontal grid lines only, round ticks (`ChartScale`), as many month labels as fit (the selected one always), quiet tooltips on hover or touch, colors moved to 3:1 on the card. They hold still under reduced motion. Each chart reads as one image with a sentence (`semanticLabel`), and the screen shows the same values as text. Their height is fixed and they use no `LayoutBuilder`, so cards holding them can share an `IntrinsicHeight` row.
- **Accessibility**: text roles read at 4.5:1 or more on every surface of both themes (`contrast_test.dart`); the catalog passes Flutter's tap target (44 px) and label guidelines, a color-based check of every text (4.5:1) and icon (3:1) against what is painted behind it (`test/helpers/contrast.dart`), and lays out at twice the text size. An icon-only button carries a label on its `Icon` (`semanticLabel`).
- **Catalog**: `/design-system` (outside production only), with the real theme and language pickers in its header.

### Fonts

Inter 4.1, subset to Latin (latin + latin-ext, the minus sign, the currency block) with every OpenType feature kept: about 135 KB per weight instead of 410 KB. `make fonts` downloads the release, checks its hash and regenerates `assets/fonts/inter/` (needs `python3`; fonttools goes into a throwaway venv). The OFL license ships next to the fonts and in the app's license list. Nothing is fetched at runtime (CSP `font-src 'self'`).

### Golden tests

Every component has golden images in both themes (`test/core/design_system/goldens/`, `test/features/**/goldens/`). Font rasterization differs between macOS and Linux, so goldens are compared on Linux only: on a Mac, `make test` still lays every subject out (an overflow fails) and reports the comparison as skipped; CI is the reference. When a change moves pixels:

1. Push. The CI `test` job fails on the goldens, renders them again and uploads them as the `goldens` artifact (with the diff images of the failures).
2. `make goldens-pull` (or `make goldens-pull RUN=<run id>`) copies them into `test/`.
3. Look at every changed image, then commit them.

The comparison tolerates 0.1% of differing pixels (antialiasing noise between runners).

## Languages and preferences

The UI speaks pt-BR (default), es-ES and en-US (§7.6 of CLAUDE.md). No screen writes a UI string by hand.

- **Strings:** `lib/l10n/app_pt.arb`, `app_es.arb` and `app_en.arb`, one file per language. `app_en.arb` is the template: each message has an `@key` entry with a `description` (and its `placeholders`). Keys are camelCase with an area prefix (`preferencesTheme`, `themeDark`). Read them with `context.l10n.themeDark` (`lib/l10n/l10n.dart`).
- **Adding a string:** add it to the three files (description in `app_en.arb` only), run `make gen` and commit the generated `lib/l10n/generated/`. `make l10n-check` (also in `make lint` and CI) fails on a key missing from a language, a key only one language has, a missing description, a dropped placeholder or an empty message; CI also fails when the generated code is stale.
- **Language names** are written in themselves ("Português (Brasil)", "Español (España)", "English (US)") in every UI language, so they live in `AppLocale`, not in the ARB files.
- **Which language:** the one the person picked, else the first device language that is Portuguese, Spanish or English whatever the region (pt-PT -> pt-BR, es-MX -> es-ES, en-GB -> en-US, the same rule as the API's `Accept-Language` matcher), else pt-BR. A change applies at once, without a restart. Numbers, money and dates take the locale from the context (`Localizations.localeOf`), never from `Intl.defaultLocale`. On the web Flutter writes `<html lang>` itself.
- **Preferences** (`lib/features/settings/preferences/`): `preferencesProvider` (Riverpod, generated with `riverpod_generator`) holds the language (null = follow the device) and the theme (System, Light, Dark); `appLocaleProvider` is the language in effect, the one source for the UI and the API client's `Accept-Language` (read on every call). They are kept in `shared_preferences` (nothing sensitive), read in `main` before the first frame, so the app opens in the saved theme and language. Signed in, a change also goes to the profile (`PATCH /me/preferences`, see App shell and settings), so it follows the person to their other devices; whenever the profile loads (sign-in, start-up) its values replace the local ones.
- **Pickers:** `LanguagePicker` and `ThemePreferencePicker`, in Settings and the catalog header (and the public landing page later). The sign-in pages show none: before signing in the app follows the device, after it the profile.
- **No flash on the web:** the app also saves a small hint (`localStorage` `monthra.boot`, its own key); `web/boot.js` runs before the page paints and applies the saved theme and language, so a dark choice on a light system (or the other way round) never flashes the other theme. Without a hint the splash follows `prefers-color-scheme`. The native splash screens follow the system: they cannot read the app's preferences.
- **Generated code** (`make gen`): the localizations, the Riverpod providers and the models (`*.g.dart`, `*.freezed.dart`) are committed; CI regenerates them and fails on a difference.

## API client

`lib/core/network/` talks to the API under `/api/v1` (`Env.apiRoot`). Features read `apiClientProvider` and call `get`/`post`/`patch`/`delete` with the OpenAPI paths (`/accounts`), or `postBytes` for a download (the data export: the bytes as a `Uint8List`, with its own `Accept` and a longer timeout); every failure is an `ApiException`, never a dio type, a download's refusals included:

| Exception | When |
|---|---|
| `ApiProblemException` | the API answered with a problem (`application/problem+json`): branch on `code` (`ProblemCode`), map `problem.errors` to the form fields (`codesOf('name')`, `FieldCode`); `retryAfter` on a `429` |
| `NetworkException` / `ApiTimeoutException` | no connection / too slow |
| `CancelledException` | the call's `CancelToken` was cancelled |
| `UnexpectedApiException` | an error without a problem body (a proxy page), an unreadable body, a client bug |

Each one carries the `requestId` (`X-Request-ID`) to match the server's logs. Screens turn them into text with `ApiErrorText` (`l10n.apiError(e)`, `l10n.fieldError(code)`): the app's own sentence per known code, and the request id as a reference only when the failure is unexpected; never the server's `detail` as it came.

**How the session travels.** The server tells a browser from a device by the `Origin` header:

- **Web:** cookies (`HttpOnly`, `SameSite=Strict`) the app never sees. Every POST/PATCH/PUT/DELETE, sign-in and refresh included, carries `X-CSRF-Token`, read from the CSRF cookie. Without the cookie it comes from `GET /auth/csrf` (`web/boot.js` asks for it while the engine loads), and it is fetched again after a `403 csrf_invalid` (the call is then sent once more). The app also keeps when the access token expires (`localStorage['monthra.session.expires']`, no secret), so it renews an expired session before the first request instead of after a `401`.
- **Android and iOS:** `Authorization: Bearer`, with the token pair in `flutter_secure_storage` (one entry; Keychain "after first unlock, this device only"). The client never sends `Origin`.

**Renewal.** A `401` on a route that needs a session runs `POST /auth/refresh` once for every call waiting on it (single flight: the refresh token rotates, and the server revokes the session when an old one comes back), then sends those calls again. On the web a `409 refresh_conflict` means another tab renewed first: the call just goes again. When the session cannot be renewed the tokens are cleared and `sessionEventsProvider` emits `SessionEvent.expired` (the sign-in flow listens). The public routes (`ApiRoutes.public`: login, register, password reset...) take no token, and their `401` is the answer.

**Retries.** Only GET and HEAD go again by themselves (the server takes no `Idempotency-Key`): after a connection error or timeout, a `502`/`503`/`504`, or a `429`/`503` with a `Retry-After` of 10 s or less; waits of 300 ms and 1.2 s with jitter.

**Logs.** Debug builds print one line per call (`[api] GET /api/v1/me -> 200 12 ms (<request id>)`); never headers, query strings or bodies, and nothing in release builds.

**Against the real API:** `make test-live` runs `test/live/` (sign-in, renewal, sign-out as a device) with the server up and seeded (`make up && make seed` in monthra-server; pass the printed password as `MONTHRA_DEMO_PASSWORD`). `flutter test` skips it.

**Models** use `freezed` + `json_serializable` (`build.yaml`: `checked`, `explicit_to_json`); their generated `*.freezed.dart`/`*.g.dart` are committed like the rest (`make gen`).

## App shell and settings

Every signed-in page lives in the app shell (`lib/app/shell/`), one navigation branch per destination, so each keeps its own history and scroll position while the person moves between them:

- **Desktop** (wider than 1024 px): a sidebar with the logo, the destinations, the design system link (outside production), the account and sign-out.
- **Tablet** (640 to 1024 px): the same sidebar with icons only; each shows its name on hover, long press or keyboard focus.
- **Phone:** a bottom bar with the main destinations, the **(+)** new-transaction button in the middle, and **More**, a sheet with the account, the other destinations, the catalog link and sign-out.

On a tablet or a desktop the sidebar has "New transaction" under the logo (an icon on the tablet's rail). The menu lists only the pages that exist: today the dashboard, Transactions, Recurring, Budgets, Accounts, Categories and Settings. On a phone the bar reads Painel, Transações, (+), Orçamentos, Mais (which lists Recorrências, Contas, Categorias and Configurações); Accounts held the Budgets entry until budgets came. A feature adds its page to `ShellDestination` (`lib/app/shell/shell_destinations.dart`), choosing the bar or More for phones.

**Settings** (`/settings`, `lib/features/settings/`) holds the profile (the display name; the email is read-only, the server has no email change yet) and the preferences: language, theme, default currency (suggested when adding an account; amounts are never converted) and the budget alert emails. Language and theme apply at once; every change is saved to the profile (`PATCH /me/preferences`), one request at a time, so quick changes cost two requests at most and the last one wins. A change the server refuses goes back to the saved value and a message says so, wherever the person is in the app.

**Security and sessions** (Settings, sub-pages under `/settings`, so Settings stays selected in the menu):

- **Password** (`/settings/password`): the current password, then the new one (10 characters at least, refused when it appears in known breaches). The other sessions are signed out; this one stays.
- **Two-step verification** (`/settings/mfa/enable`): the password, then a QR code for the authenticator app (or the key to type, or, on a phone or tablet with an authenticator app, "Open in the authenticator app"), then a first code. The 10 recovery codes show **once**: copy them or download them as `monthra-recovery-codes.txt`, and tick "I saved these codes" before leaving; leaving earlier asks first. Turning it off (`/settings/mfa/disable`) and creating new recovery codes (`/settings/mfa/recovery-codes`, the old ones stop working) take the password and a code from the app or a recovery code. Wrong passwords and codes count toward the sign-in lockout of the address.
- **Sessions:** the signed-in devices (named from their user agent; the phone apps send `Monthra (iOS)` / `Monthra (Android)`), this one first, with the address and last use; sign out one, or every other one (asked first).

The QR code is drawn by `QrCodeView` (`qr` package, our own painter, ink on white in both themes). The secret and the recovery codes stay in the page's memory only.

**Your data** (LGPD, the last card of Settings):

- **Export my data** (`/settings/export`): the password and, with two-step verification on, a code; then the server's ZIP (`POST /me/export`: one JSON file per kind of record, never the password, the two-step key or the recovery codes) is saved as `monthra-data-YYYY-MM-DD.zip`. Each export emails the owner and the server allows a few per hour (`RATE_LIMIT_DATA_EXPORT_USER`, 5/h by default), so the archive stays on the page until it is left: a cancelled or failed save goes again without a new export.
- **Delete account** (`/settings/delete-account`): what is erased, kept (the security log, without addresses) and emailed, a shortcut to the export, then the password (and a code) and one last question. The server ends every session and erases the data; the app goes to the sign-in page, which says the account was deleted.

Files are saved through `FileSaver` (`lib/core/files/file_saver.dart`, on `file_picker`): the system's "Save as" on Android (no storage permission) and iOS ("Save to Files"), a download in a browser.

**Try it locally:** sign in as the seeded demo account, open Settings, rename yourself and switch the theme or the language; reload or sign in on another browser and the choices are there. Turn two-step verification on with any authenticator app (or `oathtool --totp -b <key>`), sign out and back in, then look at the sessions of both browsers. Export your data and open the ZIP; the emails land in Mailpit (http://localhost:8025). Deleting the demo account is fine locally: `make seed` in monthra-server creates it again.

## Dashboard

The first page (`/`, `lib/features/dashboard/`) sums up a month from `GET /dashboard/summary?month=YYYY-MM&asOf=YYYY-MM-DD` (`asOf` is the device's today). It joins the account and category ids with `GET /accounts?includeArchived=true` and `GET /categories`. The three reads go out together.

- **Month:** the device's current month, or the one in the address (`/dashboard?month=2026-10`; a value the API does not take, outside 1900-01 to 2100-12, shows the current month). The arrows move a month and "This month" comes back. Each step is a new address, so the browser's back and links work. While the next month loads, the last one stays on screen, dimmed.
- **By currency, never converted:** the profile's default currency (Settings) gets the full dashboard, or the first currency when the person holds none in it. Each other currency follows in a compact block under its name, with its figures and accounts and no charts.
- **Figures:** the balance (the net worth on `asOf`: the month's last day, or today; a card's debt counts against it), the month's income and expenses (the whole month, the days still to come included, with what recurrences still add) and the result (income minus expenses).
- **Coming up** (the current month only, right under the figures): the first five entries of the **next 30 days**, every currency, under their days: what the recurrences will record (`GET /recurrences/upcoming?from&to&asOf`, marked "Projected", opens the recurrence) and the transactions already saved for a later day (`GET /transactions?from&to&limit=100&asOf`, every page, marked "Scheduled", opens the form). "See all" opens Transactions. It loads, fails and retries on its own, never holding up the rest of the dashboard.
- **Budgets at risk** (any month, after "Coming up" or under the figures): the month's budgets near or past their limits (`GET /budgets?month&asOf`), every currency, the highest usage first, five at most, as on the budgets page. A row and "See all" open the budgets page of that month. It shows nothing while it loads, when its read fails or when no budget is at risk.
- **Cards:** the split by category (a donut and the list, expenses or income; past six categories the smallest fold into "Others"), 12 months of income and expenses (bars, the month shown highlighted), 12 months of net worth (a line; months still to come have none) and each account's balance (an archived account only while it holds money). From 880 px the figures go four in a row and the cards two by two, each pair as tall as its taller card.
- **States:** a skeleton while it loads, an error with "Try again", and, with no account yet, a message and "Create account" (the account form opens over the dashboard).
- **Links:** each account of the accounts card opens its page; each row of the category card opens that month's transactions of the category (`Others` opens the month's expenses or income).
- **Refresh:** the refresh button reads the three again (and what comes up, and the budgets). The server caches summaries for 5 minutes and drops them on every write; a page that writes says what it changed (`dataRevisionProvider`, `lib/core/data/data_revision.dart`), so the dashboard reads again by itself when its figures can have moved. `test/features/data_effects_test.dart` lists what each write reads again.

**Try it locally:** sign in as the seeded demo account (`make seed` in monthra-server: reais and dollars, recurrences, a card, budgets) and walk the months back and forth; switch the default currency in Settings to see the dollars lead.

## Accounts

`/accounts` (`lib/features/accounts/`) lists the accounts from `GET /accounts?includeArchived=true&asOf=YYYY-MM-DD` (balances on the device's today):

- **By currency, never converted:** one card per currency (the profile's default first, then alphabetical) with its total; a card's debt counts below zero. A credit card's row adds its due day and the limit left. Archived accounts wait behind "Show archived".
- **New and edit:** the account form opens over the page, as a dialog (a bottom sheet on a phone). Name, type and currency (both fixed once created; the currency starts at the profile's default), the balance before any transaction: a card asks its **debt today** (sent negative) with a switch for a card in credit; other types ask the **initial balance** with a switch for an overdraft. A card also takes the closing and due days (in a shorter month, its last day), an optional limit, and shows when the next invoice closes and falls due. Editing sends only what changed (the card's cycle whole). Changes ask before being thrown away (close, Esc, the barrier, back).
- **Amounts are typed cents-first** (`MoneyField`, `lib/core/forms/money_field.dart`): digits fill from the right (`1`, `2`, `3` -> `1,23`), the number keypad only, a pasted `1.234,56` keeps its digits, up to the API's 10^13. The sign is a separate switch.
- **An account's page** (`/accounts/:id`): the balance today and with the future transactions (installments, scheduled ones). A card adds its limit (used, left or past it; the installments to come count, as banks block them) and its **invoices**: the one in focus in full (status, closing and due dates, previous balance, charges, credits, total, paid, what is left or the credit for the next one) and the months around it (five before, six after) from `GET /accounts/{id}/invoices?from&to&asOf`. The open invoice (from the card's cycle on the device's today, the server's rule in `CardCycle`) is the default; `?invoice=YYYY-MM` picks another, so the arrows and the list change the address.
- **Statement:** an account that is not a card lists a month of its transactions (`GET /transactions?accountId&from&to`, both legs of a transfer), `?month=YYYY-MM` (this month by default) with the same arrows. Each amount is signed from the account's side (a transfer out `−`, in `+`, in the account's currency). It also lists what the recurrences will record on the account (marked "Projected"; see Transactions). The month shows its **opening and closing balances** (`GET /accounts/{id}?asOf=` the day before it starts and its last day, scheduled transactions included, plus what the active recurrences will still move on the account up to that day, counted on the device with the server's rule, up to a year ahead) and each day's heading its **balance at the end of the day** (the closing balance less what the later days moved, projected ones included, so it is right while more pages are still to come). 50 a page, more near the end; a row opens the transaction's form; an empty month offers a transaction from the account. "See in Transactions" opens the month there, filtered by the account.
- **A card's invoice entries:** under the invoice in focus, its purchases, credits and payments (`GET /transactions?accountId&invoice=YYYY-MM`, whatever their day), with the recurrences' charges still to come on it marked "Projected", then the months around it. The invoice's total stays the server's (what is recorded); when charges are still projected on it, a note under the total says "+ R$ X projected". **Pay invoice** (an open, closed or overdue invoice with something left, of a card in use) opens a transfer to the card of what is left, paying that invoice, from the last account used when it is not a card, else the first open one in the card's currency; the invoice stays when the day changes. "See in Transactions" opens `/transactions?account=&invoice=`.
- **Archive and delete:** archiving keeps the history and takes the account out of the lists (one a recurrence uses is refused, and the page says why); "Unarchive" brings it back. Deleting asks first and only works for an account without transactions: for one with history the app offers to archive it instead.
- After a write, only what it can change reads again: a new name the accounts alone, a new starting balance the statements, the invoices and the dashboard too.

**Try it locally:** with the seeded demo account, open the credit card and walk its invoices (the payments of past months leave credits), then pay the open one and watch what is left and the limit move; open the checking account and check each day's balance against the next; create an account, give it an overdraft, then delete it; try to delete one with transactions and archive it instead.

## Categories

`/categories` (`lib/features/categories/`, in More on a phone) lists the categories from `GET /categories`: the expenses, then the income (side by side on a wide screen), each in the server's order (the 22 defaults first, then the person's own), with how many are held of the 200 the server allows.

- **Default names follow the language:** the server names the defaults in the `Accept-Language`, so a language change reads them again. Renaming one fixes that name in every language.
- **New and edit:** the category form opens over the page (a dialog; a bottom sheet on a phone) with a preview of the row: name (up to 50 characters), kind (expense or income, fixed once created), icon and color. The icon comes from a picker of about 70 Lucide icons in titled groups (home, food, transport, health, leisure, shopping, work, money, other); the color from a palette of the defaults' 22 colors (a color another client stored outside it shows first, selected). Editing sends only what changed. At the cap, "New category" is off and the page says why.
- **Delete:** from the form, after a confirmation (its budgets go with it, in every month). A category with transactions, recurrences or investment income cannot just go: the app asks which category of the same kind takes them, then deletes it (`DELETE /categories/{id}?reassignTo=`); with no other category of that kind, it says to create one first.
- After a write, only the list reads again; a deletion reads the budgets too, and one that moves records everything that names a category.

**Try it locally:** with the seeded demo account, switch the language in Settings and watch the default names follow; rename one, switch again, and it keeps your name; delete a category the seed used and move its transactions to another, then compare the dashboard's category breakdown.

## Transactions

`/transactions` (`lib/features/transactions/`) lists a month's transactions from `GET /transactions?from&to&asOf` (the month's first and last day; `asOf`, the device's today, makes the server create the recurrences due), grouped by day, newest first ("Hoje", "Ontem", then the weekday and the day). A row shows the description (else the category, or "Transfer"), the category, the account (or "from → to" for a transfer), the installment (`2/10`), "Repeats" for a recurrence, what a transfer between currencies added, the tags, and badges for a scheduled day (after today) and an imported one.

- **Month and filters in the address:** `/transactions?month=YYYY-MM&account=&category=&kind=expense|income|transfer&tag=&q=` (the current month is left out). The arrows move a month; the search (debounced, on the description) and the filters sheet (type, account, category of that type, tag) change the address, so back and links work. Active filters show as chips that remove themselves, with "Clear filters". A value the API would refuse is dropped.
- **A card's invoice:** `&account=<card>&invoice=YYYY-MM` (from a card's page) lists that invoice's entries in place of a month (`GET /transactions?accountId&invoice`): its "Invoice Dec 2026" chip replaces the arrows, and removing it (or the card) goes back to the invoice's month.
- **Projected entries:** from tomorrow to the end of the month (up to a year ahead), what the recurrences will record shows among the transactions, marked "Projected" (`GET /recurrences/upcoming?from&to&asOf`), by day, after the recorded ones of the same day; a row opens its recurrence. They follow the filters and the search on the device (the search folds accents as the server does), so a filter asks the server nothing more; a month already over asks for none. On a card's invoice they are the charges that will fall on it. While more pages are still to come, none older than the last row loaded shows.
- **Pages:** 50 a page; the next loads near the end of the list (and again after a page that leaves the screen unfilled), with "Load more" as the footer for keyboards and screen readers, which turns into a retry when a page fails. Only the rows near the screen are built, however many were read (`MonthraPage.slivers`, `TransactionDayList`; the account statement, a card's invoice and a recurrence's page too). While another month or filter loads, the last list stays, dimmed.
- **New transaction:** the (+) on a phone, the sidebar's button and the page's header. The form (a dialog; a bottom sheet on a phone): type (expense, income, transfer), amount, description, category of the type (a link to Categories when there is none), account (the last used in this session, else the first open one), day, tags (Enter or a comma adds one; the person's tags in use are suggested from `GET /transactions/tags`). An expense can be split in 2 to 48 installments, with a preview of the amounts (the first takes the leftover cents) and the last day. A card asks the invoice (the cycle's by default; another one can be picked). A transfer asks where it goes, what arrived when the currencies differ, and, to a card, which invoice it pays.
- **Edit and delete:** a row opens the same form, with the type fixed and "Installment 2 of 10" or "Repeats" on top. Saving sends only what changed. In a series the app asks how far the change goes ("Only this one", "This and the next ones", "All"), except when the server allows one answer: moving an installment to another account takes the whole purchase, and a recurrence's single occurrence keeps its own day and invoice. Deleting asks too (how far, for a series). An imported transaction keeps the bank's amount and day.
- After a write, the list, the accounts, the invoices, the budgets and the dashboard read again; a new description or new tags read the lists alone.

**Try it locally:** the tag suggestions come from monthra-server's `GET /transactions/tags` (PR #27). With the seeded demo account, buy something in 3 installments on the card and compare the three invoices on the card's page; change the second installment "and the next ones"; move it to another account (only "All" is offered); filter by a tag, then share the address.

## Recurring transactions

`/recurrences` (`lib/features/recurrences/`) lists every recurrence from `GET /recurrences?asOf` (at most 200, ended ones included; `asOf`, the device's today, makes the server create the occurrences due first):

- **On top:** what the active recurring expenses and income come to in an average month, per currency (a weekly one counts about 4.35 times, a yearly one a twelfth; transfers are left out), then the occurrences of the **next 30 days** (`GET /recurrences/upcoming?to&asOf`), by day, marked "Projected": the first ten, then "Show all". The same projected occurrences show in Transactions, an account's statement (its balances count them), a card's invoice and the dashboard's "Coming up".
- **The list:** the active ones by type (Expenses, Income, Transfers), each sorted by its next day, with the rule in words ("Every month · day 10", "Every 2 weeks · Friday"), the account (or "from → to") and the next day; the ended ones last. At the cap (200, ended ones included) "New recurring" is off and a notice says why.
- **A recurrence's page** (`/recurrences/:id`): the amount, the account(s), the category, the rule, the start, the end and the next day; its next five occurrences within a year (a card leg names its invoice); then the transactions it already recorded (`GET /transactions?recurrenceId=`, 50 a page). **Edit** opens its form; **End** (while it runs and has started) sets its last day to today, so it stays listed as ended and comes back when its end is edited; **Delete** removes it, and the transactions it recorded stay.
- **Creating one:** "Repeat" in the new transaction form (or "New recurring", which opens it on): the day becomes the first one, the installments and the invoice leave (the server picks each occurrence's invoice by its day), and the rule follows: frequency (daily, weekly, monthly, yearly), every how many (1 to 99) and the end (never, on a day, or after 1 to 1000 times), with a preview of the next days, the last one, and how a day past the 28th falls in shorter months. A start in the past records its history at once. `POST /recurrences?asOf`.
- **Editing one:** the same fields with the type fixed, the end as never or a day, and the **next occurrence**, which follows the rule until a day is picked: a picked day re-anchors the series there (sent as `startDate`, after the last one recorded). Only what changed goes out (`PATCH /recurrences/{id}`; an end removed is `endDate: ""`); the transactions already recorded stay as they are. An ended one has no next day: a later end, or none, brings it back (on open accounts only).
- An occurrence's form ("Repeats" on top) links to its recurrence with "See recurring". After a write, the transactions, the accounts, the invoices, the budgets and the dashboard read again (it may have recorded occurrences).

**Try it locally:** with the seeded demo account (Salary, Rent, Streaming on the card, Savings and Card payment, monthly from six months ago), compare the totals and the next 30 days with `GET /recurrences/upcoming`; add a weekly expense that started three weeks ago and ends after six times, and watch its first occurrences land in Transactions; move the rent to another day; end one and bring it back.

## Budgets

`/budgets` (`lib/features/budgets/`) shows a month's budgets from `GET /budgets?month=YYYY-MM&asOf` (`asOf`, the device's today): one limit per expense category, in one currency (only expenses in it count). The alert emails link to `/budgets?month=YYYY-MM`, which opens that month; the arrows and "This month" change the address, as on the dashboard.

- **Per currency** (the default currency first, then by code): what the month's expenses took of the limits, a bar and what is left, then each budget, the ones past and near their limits first: the category, spent of the limit, "Near the limit" (amber) or "Over the limit" (red) with an icon, a bar with a tick at the warning share, and what is left or how far past it went. Spent counts the month's expenses by day, scheduled ones included (a card purchase by its day, not its invoice). What the recurrences will still record in the month shows as a lighter stretch after it on the bar and as "+ R$ X projected"; the status stays the server's, from what was spent.
- **Which months take changes** (the server's rules): the current month's budgets carry on to the next months, so a change there reaches them ("Changes apply to this month and the next ones"); a past month can be changed and take new budgets, for that month only; a later month is a projection of the current one's budgets ("copied when this month starts"), and only reads.
- **New budget** (the header, or the empty month): an expense category without a budget in the month (one per category whatever the currency), the currency (the profile's by default), the limit and "Warn at" (50% to 100% in steps of 5, 80% by default: the share from which it reads "Near the limit" and, with the budget alerts on in Settings, an email goes out). `POST /budgets?asOf` with the month.
- **A budget** (a row): its category, currency and usage; the limit and "Warn at" (`PATCH /budgets/{id}?asOf`, only what changed); "See transactions", the month's transactions of the category; and Delete, after a confirmation that says whether it leaves this and the next months or only that past month. A category that took a budget meanwhile (`409 budget_exists`) says so and offers the others; a budget deleted elsewhere closes the form. Deleting a category deletes its budgets.
- Budgets read again after every write in the app (an expense recorded in Transactions moves them) and with the dashboard's refresh.

**Try it locally:** the seeded demo account has budgets this month (one fine, one near its limit, one past it, one in dollars). Compare them with `GET /budgets`; raise a limit until the warning goes; add an expense in Transactions and come back; open next month's projection; change October's and check November did not move.

## AI assistants

`lib/features/assistants/` lets a person connect an AI assistant (Claude, ChatGPT) that reads their finances, and take the access back. The server has the feature off until `MCP_ENABLED=true`; while it is off, nothing of it shows in the settings.

- **Connecting** starts on the assistant's side, with the address in Settings > Assistants (`{origin}/mcp`). The assistant opens `/oauth/authorize`, which nginx proxies to the server, and the server sends the browser to `/connect-assistant#request={id}`. Signed out, the person signs in and comes back to the same request.
- **The page** shows the name the assistant gives itself beside its verified domain, the account, each permission and that the data goes to another company. The password (and a code with two-step verification) connects it; "Don't connect" refuses. Either way the browser goes back to the assistant.
- **Settings > Assistants** lists the connected ones, each with Pause or Resume and Disconnect.

To try it locally, run monthra-server with `MCP_ENABLED=true` and this app on port 3000 (`make up`), then `claude mcp add --transport http monthra http://localhost:3000/mcp` and `/mcp` in Claude Code.

Before turning `MCP_ENABLED` on for a deployment, connect the real Claude and ChatGPT to a staging one over HTTPS. If a connection stops after the approval, look first at `Cross-Origin-Opener-Policy: same-origin`, on the app's page and on the server's redirect: it cuts the tie to the window that opened the sign-in.

## Routes and sign-in

`lib/app/router.dart` (go_router; the paths in `lib/app/routes.dart`). Paths are clean on the web and keep the fragment (`PathUrlStrategy` with `includeHash`), because the email links carry their token there:

| Path | Who | Page |
|---|---|---|
| `/dashboard`, `/dashboard?month=YYYY-MM` (`/` leads there) | signed in | the dashboard of the current month, or of the month given |
| `/transactions?month=YYYY-MM&account=&category=&kind=&tag=&q=`, `&invoice=YYYY-MM` with `account` | signed in | a month's transactions, filtered; or a card's invoice |
| `/accounts` | signed in | the accounts by currency |
| `/accounts/:id`, `/accounts/:id?month=YYYY-MM`, `/accounts/:id?invoice=YYYY-MM` | signed in | an account's page and its statement (this month by default); for a card, the invoice given (the open one by default) and its entries |
| `/categories` | signed in | the expense and income categories |
| `/settings` | signed in | Settings: profile, preferences, security, sessions, your data |
| `/settings/password`, `/settings/mfa/enable`, `/settings/mfa/disable`, `/settings/mfa/recovery-codes` | signed in | change the password, turn two-step verification on or off, new recovery codes |
| `/settings/export`, `/settings/delete-account` | signed in | export my data, delete the account |
| `/login`, `/login/mfa`, `/register`, `/forgot-password` | signed out | sign-in, the two-step code, sign-up, the reset request |
| `/verify-email#token=…`, `/reset-password#token=…` | anyone | the links of the account emails |
| `/design-system` | anyone, outside production | the design system catalog (the route does not exist in production) |

- **Guards** (`authRedirect`, a pure function): signed out, a page that needs a session goes to `/login?from=<path>` (just `/login` after the account was deleted, so the next sign-in does not land on the deletion page); signed in, the signed-out pages go on to `from` or `/`. `from` is only followed when it is a path of the app (`safeReturnPath`: no scheme, host, `//`, `\`, control characters or fragment), so a crafted link cannot send anyone elsewhere after signing in.
- **Start-up:** while the app checks an earlier session (`GET /me`) only the boot screen shows, and no page is built. A device checks when it holds tokens; the web when `localStorage['monthra.session']` says it signed in here (a mark with no secret: the session stays in the `HttpOnly` cookies), so an anonymous visit costs no request. An unreachable API shows "try again".
- **Session state** (`authControllerProvider`): booting, signed in (the profile, `Me`), signed out (with a notice: session ended, password changed, two-step expired, account deleted), awaiting the two-step code (the challenge lives only in memory and expires with it), unavailable. Each time the profile loads, its language and theme replace the local ones (the server wins, §7.6).
- **Email links:** `/verify-email` sends its token once when it opens; `/reset-password` asks for the new password. Both take the token out of the address bar and the browser history right after reading it (`Router.neglect`: the history entry is replaced). A dead link offers a new one.
- **Signing out:** a device always forgets its tokens, even when the server cannot be told; a browser stays signed in and says so when the call fails, because its cookies only go away through the server.
- **Captcha** (`lib/features/auth/captcha/`): after repeated failed sign-ins (3 per address, 10 per IP) or sign-ups (3 per IP and hour), a server with `TURNSTILE_SECRET` answers `captcha_required`. The sign-in and sign-up pages then show Cloudflare Turnstile above the button and send the form again by themselves once it passes (`captchaToken`). A token works once, so every later attempt takes a fresh check; after a refused token (`captcha_invalid`) the person sends again, so a server refusing every token never loops. The widget lives in a page of its own, `web/turnstile.html` (+ `turnstile.js`, `turnstile.css`), with its own CSP: Cloudflare's script and frame only, no inline code, framed by the app's origin only. The web app shows it in an iframe (the app's CSP adds `frame-src 'self'` and nothing of Cloudflare's); devices load the same page from `APP_PUBLIC_URL` in `webview_flutter`, which may only show that page and Cloudflare's frames. The page reads its settings from the query string (site key, `action` `login`/`register`, theme, language, size, background) and only posts messages to the app, never reads any. A build without a site key (staging and production for now) keeps "too many attempts, try again later".
- **Deep links on devices:** the routes already handle `/verify-email#token=…`, but App Links (Android) and Universal Links (iOS) need the domain (pending with the cloud provider). Until then an email link opens the web app in the browser.

**Try it locally:** with the server up (`make up && make seed` in monthra-server) and `make run-web` (or `flutter run -d web-server --web-port 3000 --dart-define-from-file=env/local.json`), sign up at `http://localhost:3000/register`; the confirmation and reset emails land in Mailpit (`http://localhost:8025`), and their links open the app on port 3000.

**Try the captcha:** set `TURNSTILE_SECRET=1x0000000000000000000000000000000AA` (Cloudflare's testing secret, always passes) in monthra-server's `.env` and restart it, then sign in with a wrong password three times. The check appears and, with the testing key, passes by itself. `--dart-define=TURNSTILE_SITE_KEY=3x00000000000000000000FF` forces the interactive challenge, `2x00000000000000000000AB` makes it fail, and the secret `2x0000000000000000000000000000000AA` makes the server refuse every token. `make run-web` serves `turnstile.html` without the CSP; `make up` (nginx) shows the real headers. On a device the page comes from the web app, so keep `make run-web` or `make up` running.

## Icons and splash screens

`make icons` regenerates them from `assets/brand/` (the brand pack) and `assets/icon/` (layers the pack lacks, drawn from the logo's bars: the Android adaptive foreground and monochrome, the iOS 18 dark and tinted icons, the Android 12 splash logos). The web icons in `web/icons/` and the web splash (`web/index.html`, `web/splash.css`, `web/boot.js`) are kept by hand. Every splash follows the system theme (`#FCFCFB` light, `#141414` dark), so a dark device never flashes white; the web splash follows the theme the person chose, when there is one.

## Related repositories

| Repository | Purpose |
|---|---|
| [monthra-server](https://github.com/NickeAlves/monthra-server) | Go API, MongoDB, Redis, auth, business rules, metrics and traces |
| [monthra-app](https://github.com/NickeAlves/monthra-app) | Flutter app (web, Android, iOS) |
| [monthra-infra](https://github.com/NickeAlves/monthra-infra) | Terraform, observability stack, integrated compose, CI/CD |

## Branches

- `main`: production. `staging`: homologation. `develop`: development. All three accept changes only through pull requests.
- Work on `feature/<name>` or `fix/<name>` branched from `develop`, then open a PR to `develop`.
- Promotion: PR `develop` -> `staging` -> `main`. Releases are `vX.Y.Z` tags on `main`.
- Commits follow [Conventional Commits](https://www.conventionalcommits.org/).

## Contributing

Read [CLAUDE.md](CLAUDE.md) first: it holds the product overview, the design direction and the security rules every change must follow. Before a commit: `make lint` and `make test`.
