#!/usr/bin/env bash
# side: app
# Prepare a local build of photracs_frontend on the framework library's
# working copy (version rule ED, cyrodracs_docs specifications.md; repo split
# E5a). Called by start-frontend.sh, photracs/dev-app.sh and
# photracs_tests_ui/run.sh before they build.
#
#   1. pubspec_overrides.yaml (git-ignored): written when it is missing and
#      ../cyrodracs_frontend exists, pointing the dependency there; an
#      existing file is never changed.
#   2. pubspec.lock (git-ignored): with the override, a copy of the library
#      HEAD's committed lock, so the app resolves the package versions the
#      library was tested with (otherwise many resolve newer).
#   3. flutter pub get.
#
# Without the library folder and without an override the committed git
# dependency (tag ref in pubspec.yaml) is used, which needs the tag on GitHub.
# Exit 0 = ready, 1 = pub get failed. Environment: FLUTTER.
set -uo pipefail
APP="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
LIB="$(dirname "$APP")/cyrodracs_frontend"
OVERRIDE="$APP/pubspec_overrides.yaml"
FLUTTER="${FLUTTER:-$(dirname "$APP")/../flutter/bin/flutter}"
[ -x "$FLUTTER" ] || FLUTTER="$(command -v flutter || true)"
[ -n "$FLUTTER" ] || { echo "prepare-build: flutter not found (set FLUTTER)" >&2; exit 1; }

if [ ! -f "$OVERRIDE" ]; then
  if [ -f "$LIB/pubspec.yaml" ]; then
    cat > "$OVERRIDE" <<'YAML'
# Local work only, never committed (version rule ED): build on the library's
# working copy instead of the release tag named in pubspec.yaml.
dependency_overrides:
  cyrodracs_frontend:
    path: ../cyrodracs_frontend
YAML
    echo "prepare-build: created pubspec_overrides.yaml (library ../cyrodracs_frontend)"
  else
    echo "prepare-build: no pubspec_overrides.yaml and no ../cyrodracs_frontend: using the release tag from pubspec.yaml"
  fi
fi

if [ -f "$OVERRIDE" ] && git -C "$LIB" rev-parse --verify -q HEAD:pubspec.lock > /dev/null 2>&1; then
  git -C "$LIB" show HEAD:pubspec.lock > "$APP/pubspec.lock.tmp" \
    && mv "$APP/pubspec.lock.tmp" "$APP/pubspec.lock" \
    && echo "prepare-build: pubspec.lock from library HEAD $(git -C "$LIB" rev-parse --short HEAD)"
fi

(cd "$APP" && "$FLUTTER" pub get) || { echo "prepare-build: flutter pub get failed" >&2; exit 1; }
