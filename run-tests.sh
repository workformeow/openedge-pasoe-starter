#!/usr/bin/env bash
# ---------------------------------------------------------------
#  Run ABLUnit tests (no database / PASOE needed).
#  Run inside a PROENV shell. Results: results/results.xml
# ---------------------------------------------------------------
set -uo pipefail
cd "$(dirname "$0")"

export PROPATH="$PWD/src,$PWD/tests,$DLC/tty/ablunit.pl,$DLC/tty/OpenEdge.Core.pl,${PROPATH:-}"

_progres -b -p ABLUnitCore.p -param "CFG=tests/ablunit.json"
echo "Exit code: $?  (see results/results.xml)"
