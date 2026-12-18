#!/usr/bin/env bash
# Double-click this file in Finder to start VoxWeaver and open the UI.
# Always opens http://localhost:5173 (not :3001).
cd "$(dirname "$0")"
export VOXWEAVER_KEEP_OPEN=1
exec bash "./scripts/activate.sh"
