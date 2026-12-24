#!/bin/bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
# Use the same installer for source and release installations.
exec bash "$DIR/install-user.sh" "$DIR/build/MouseInvert.app"
