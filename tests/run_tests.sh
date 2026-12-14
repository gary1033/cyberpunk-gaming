#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# A Windows Store alias can exist on PATH without a working Python installation.
for python in python3 python; do
    if "$python" -c 'import sys; sys.exit(sys.version_info.major != 3)' >/dev/null 2>&1; then
        exec "$python" -B "$script_dir/test_data_integrity.py"
    fi
done

echo "Python 3 is required to run the tests." >&2
exit 1
