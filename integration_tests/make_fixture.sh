#!/usr/bin/env bash
# Writes fita_export/ with the dbt export of the fita demo, after one accepted
# decision that joins two golden records, so master_redirect has a row.
#
#   ./make_fixture.sh [path/to/fita]
#
# Run it again when the export format of fita changes, and commit the result.
set -euo pipefail

fita=${1:-fita}
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

cd "$work"
"$fita" --quiet init demo --demo
cd demo
"$fita" --quiet run customers
"$fita" --quiet review accept customers --left billing/1013 --right crm/CRM-019 \
    --note "Same group of companies, for the tests of fita-dbt"
"$fita" --quiet run customers
rm -rf "$here/fita_export"
"$fita" --quiet export customers --format dbt --out "$here/fita_export"
rm -f "$here/fita_export/README.txt"
