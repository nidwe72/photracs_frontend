# photracs_frontend

The web app of **photracs**, the camera and lens catalog built on the
cyrodracs framework. It is a thin Flutter application: all screens come from
the framework library [cyrodracs_frontend](https://github.com/nidwe72/cyrodracs_frontend);
this repo holds only `lib/main.dart` (`runCyrodracsApp(fallbackName: 'photracs')`),
`web/` (page title, manifest, icons) and the scripts to build it.

## How the app gets the library

- `pubspec.yaml` names a **release tag** of the library
  (`git: url: …/cyrodracs_frontend.git, ref: v0.10.0`). A clone builds on that
  released version.
- For local work an ignored `pubspec_overrides.yaml` points the dependency
  to the sibling folder `../cyrodracs_frontend`, so the app builds on the
  library's working copy without network. `tools/prepare-build.sh` writes it
  when it is missing and the library folder exists, copies the library's
  committed `pubspec.lock` (same package versions as the library's tests) and
  runs `flutter pub get`.
- `pubspec.lock` is **committed**, resolved against the release tag: a fresh
  clone builds with a plain `flutter pub get` and gets the tested versions.
  The override build rewrites it; `tools/prepare-build.sh --restore` (called
  after every build by the scripts below) puts the committed one back.
  After moving to a new library tag, `tools/update-lock.sh` regenerates it.
- The tag is the **framework version**: the backend `../photracs/pom.xml`
  names the same `vX.Y.Z` of the framework backend (the gate checks that).
  How-to "Release a framework version" in `cyrodracs_docs`.

## Running

- `./start-frontend.sh`: hot reload in Chrome, backend on port 8080.
- Daily use: `../photracs/dev-app.sh start` builds this app (port 8383)
  together with the backend.
- `flutter test`: smoke test (fallback name without a backend). The UI tests
  are in `../photracs_tests_ui`.

The browser tab and the app bar show the backend's configured name
(`cyrodracs.app.name`); `photracs` is the fallback until it answers.

## History

Split from `cyrodracs_frontend` in phase E5a of the repo split (2026-12-19):
`web/` and `start-frontend.sh` come from `cyrodracs_frontend` at `e326686`
(`git -C ../cyrodracs_frontend log -- web start-frontend.sh lib/main.dart`
shows their history); `lib/main.dart` replaces the library's former
`main()`.
