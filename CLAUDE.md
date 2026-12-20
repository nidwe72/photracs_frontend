# photracs_frontend

Thin Flutter web app of photracs on the framework library
`../cyrodracs_frontend` (repo split E5a). Only `lib/main.dart`, `web/`,
`start-frontend.sh`, `tools/prepare-build.sh` and a smoke test live here;
screens and widgets belong in the library.

- The app depends on a library **tag** (`pubspec.yaml`, `ref: vX.Y.Z`);
  local builds use the git-ignored `pubspec_overrides.yaml`
  (path `../cyrodracs_frontend`). Never commit `pubspec_overrides.yaml`.
  `pubspec.lock` is committed (DP1), resolved against the tag; never commit
  an override build's lock (path source): `tools/prepare-build.sh --restore`
  puts the committed one back. New tag: `tools/update-lock.sh`, commit both.
- Build/run: `tools/prepare-build.sh` first (override, lock from the library
  HEAD, `pub get`), `tools/prepare-build.sh --restore` after the build;
  `../photracs/dev-app.sh`, `../photracs_tests_ui/run.sh` and the gate do
  both themselves. Flutter SDK: `/home/nidwe72/development/flutter`.
- Specs: `../cyrodracs_docs/docs/specs/` (version rule ED in
  `specifications.md`, separation section).

Workspace overview: `../CLAUDE.md`.
