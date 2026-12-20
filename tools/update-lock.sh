#!/usr/bin/env bash
# side: app
# Regenerate the app's committed pubspec.lock against the library release tag
# named in pubspec.yaml (decision DP = A, cyrodracs_docs specifications.md;
# how-to "Release a framework frontend version"). Run it after moving
# pubspec.yaml to a new tag, then commit pubspec.yaml and pubspec.lock.
#
# Works without network and before the tag is pushed: the app's files (no
# override) are copied to a scratch folder, the git URL is pointed at the
# local ../cyrodracs_frontend (file://), the tag's own lock is copied in (so
# the shared packages get exactly the tag's versions), flutter pub get
# --offline runs on a scratch pub cache (hosted packages read from
# ~/.pub-cache, nothing written there), and the URL in the resulting lock is
# set back to the one in pubspec.yaml. Only pubspec.lock in this repo changes.
# Exit 0 = lock written, 1 = failed. Environment: FLUTTER, PUB_CACHE (read).
set -uo pipefail
APP="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
LIB="$(dirname "$APP")/cyrodracs_frontend"
FLUTTER="${FLUTTER:-$(dirname "$APP")/../flutter/bin/flutter}"
[ -x "$FLUTTER" ] || FLUTTER="$(command -v flutter || true)"
die() { echo "update-lock: $*" >&2; exit 1; }
[ -n "$FLUTTER" ] || die "flutter not found (set FLUTTER)"
[ -d "$LIB/.git" ] || die "library repo $LIB not found"

read -r REF URL <<< "$(python3 - "$APP/pubspec.yaml" <<'PY'
import sys, yaml
g = yaml.safe_load(open(sys.argv[1]))["dependencies"]["cyrodracs_frontend"]["git"]
print(g["ref"], g["url"])
PY
)" || die "no git dependency cyrodracs_frontend in pubspec.yaml"
git -C "$LIB" rev-parse -q --verify "refs/tags/$REF" > /dev/null || die "tag $REF not found in $LIB"

W="$(mktemp -d "${TMPDIR:-/tmp}/update-lock.XXXXXX")"
trap 'rm -rf "$W"' EXIT
mkdir -p "$W/app" "$W/pub-cache"
real_cache="${PUB_CACHE:-$HOME/.pub-cache}"
ln -s "$real_cache/hosted" "$W/pub-cache/hosted"
[ -d "$real_cache/hosted-hashes" ] && cp -r "$real_cache/hosted-hashes" "$W/pub-cache/"
(cd "$APP" && git ls-files -co --exclude-standard -z \
  | xargs -0 -r sh -c 'for f; do [ -e "$f" ] && cp --parents -- "$f" "$0"; done' "$W/app")
git -C "$LIB" show "$REF:pubspec.lock" > "$W/app/pubspec.lock" || die "tag $REF has no pubspec.lock"

# url <file> <old> <new>: replace the cyrodracs_frontend git URL once
url() {
  python3 - "$@" <<'PY' || exit 1
import sys
path, old, new = sys.argv[1:]
text = open(path).read()
hits = [l for l in text.splitlines() if l.strip() in (f"url: {old}", f'url: "{old}"')]
if len(hits) != 1:
    sys.exit(f"update-lock: url {old} not found once in {path}")
open(path, "w").write(text.replace(hits[0], hits[0].replace(old, new)))
PY
}
url "$W/app/pubspec.yaml" "$URL" "file://$LIB" || die "could not point pubspec.yaml at the local library"
(cd "$W/app" && PUB_CACHE="$W/pub-cache" "$FLUTTER" pub get --offline) \
  || die "flutter pub get --offline failed (packages missing in the pub cache? run flutter pub get in $LIB first)"
url "$W/app/pubspec.lock" "file://$LIB" "$URL" || die "could not set the URL back in the lock"
cp "$W/app/pubspec.lock" "$APP/pubspec.lock"
echo "update-lock: pubspec.lock resolved against cyrodracs_frontend $REF ($(git -C "$LIB" rev-parse --short "$REF^{commit}")); commit it with pubspec.yaml"
