#!/usr/bin/env bash
# side: app
# Prepare a local build of photracs_frontend on the framework library's
# working copy (version rule ED, cyrodracs_docs specifications.md; repo split
# E5a; committed lock since DP1). Called by start-frontend.sh,
# photracs/dev-app.sh, photracs/tools/gate.sh and photracs_tests_ui/run.sh
# before they build.
#
#   tools/prepare-build.sh
#     1. pubspec_overrides.yaml (git-ignored): written when it is missing and
#        ../cyrodracs_frontend exists, pointing the dependency there; an
#        existing file is never changed.
#     2. pubspec.lock: with the override, replaced by a copy of the library
#        HEAD's committed lock, so the app resolves the package versions the
#        library was tested with (otherwise many resolve newer).
#     3. flutter pub get. With the override pub writes the library as a path
#        source into pubspec.lock, so the working tree now differs from the
#        committed lock (resolved against the release tag, decision DP = A).
#
#   tools/prepare-build.sh --restore
#     After the build: when pubspec.lock records cyrodracs_frontend as a path
#     source (an override build), put back the committed lock (from the git
#     index), so git status stays clean. Any other lock (e.g. one regenerated
#     against a new tag, not committed yet) is left alone. Needs no flutter.
#
# Without the library folder and without an override, pub get uses the
# committed lock and the git dependency (tag ref in pubspec.yaml) from GitHub:
# the same as a fresh clone. Exit 0 = ready / restored, 1 = failed.
# Environment: FLUTTER.
set -uo pipefail
APP="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
LIB="$(dirname "$APP")/cyrodracs_frontend"
OVERRIDE="$APP/pubspec_overrides.yaml"
LOCK="$APP/pubspec.lock"

# true when the lock records cyrodracs_frontend from a path (override build)
lock_has_path_source() {
  [ -f "$LOCK" ] && awk '
    /^  cyrodracs_frontend:/ { inlib = 1; next }
    /^  [^ ]/                { inlib = 0 }
    inlib && /^    source: path/ { found = 1 }
    END { exit !found }' "$LOCK"
}

if [ "${1:-}" = "--restore" ]; then
  if lock_has_path_source; then
    git -C "$APP" checkout -- pubspec.lock \
      && echo "prepare-build: restored the committed pubspec.lock" \
      || { echo "prepare-build: could not restore pubspec.lock" >&2; exit 1; }
  fi
  exit 0
fi
[ $# = 0 ] || { echo "usage: tools/prepare-build.sh [--restore]" >&2; exit 1; }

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
    echo "prepare-build: no pubspec_overrides.yaml and no ../cyrodracs_frontend: using the committed lock and the release tag from pubspec.yaml"
  fi
fi

if [ -f "$OVERRIDE" ] && git -C "$LIB" rev-parse --verify -q HEAD:pubspec.lock > /dev/null 2>&1; then
  git -C "$LIB" show HEAD:pubspec.lock > "$LOCK.tmp" \
    && mv "$LOCK.tmp" "$LOCK" \
    && echo "prepare-build: pubspec.lock from library HEAD $(git -C "$LIB" rev-parse --short HEAD) (tools/prepare-build.sh --restore puts back the committed one)"
fi

(cd "$APP" && "$FLUTTER" pub get) || { echo "prepare-build: flutter pub get failed" >&2; exit 1; }
