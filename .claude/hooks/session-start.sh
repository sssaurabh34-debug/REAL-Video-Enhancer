#!/bin/bash
set -euo pipefail

cd "${CLAUDE_PROJECT_DIR:-.}"

# Only run in remote cloud sessions
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

# Install system packages if missing
if ! dpkg -s libegl1 >/dev/null 2>&1; then
  apt-get update -qq
  apt-get install -y libegl1
fi

# Install pytest if missing
if ! python3 -c "import pytest" 2>/dev/null; then
  python3 -m pip install pytest --quiet
fi

# Install pip requirements only if requirements.txt has changed since last install
pyhashes="$(python3 -I -c 'import sysconfig; print(sysconfig.get_path("purelib"))')/.session-start.sha256"
if ! sha256sum --check --status "$pyhashes" 2>/dev/null; then
  rm -f "$pyhashes"

  python3 -m pip install -r requirements.txt --quiet

  sha256sum .claude/hooks/session-start.sh requirements.txt > "$pyhashes" || rm -f "$pyhashes"
fi

# Qt requires a platform plugin; use offscreen for headless environments
echo 'export QT_QPA_PLATFORM=offscreen' >> "${CLAUDE_ENV_FILE:-/dev/null}"
