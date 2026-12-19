#!/bin/bash
# side: app
# photracs web app with hot reload in Chrome; talks to the backend on 8080
# (BACKEND_URL default). Builds on ../cyrodracs_frontend (tools/prepare-build.sh).
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"
tools/prepare-build.sh || exit 1
flutter run -d chrome --web-browser-flag "--no-sandbox"
