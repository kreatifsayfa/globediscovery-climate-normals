#!/usr/bin/env bash
# Usage: ./scripts/update.sh (curl and Python 3)
set -euo pipefail
BASE="${GD_BASE:-https://globediscovery.com/api/v1}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FILES=(climate.csv destinations.json seasonality.json)
for file in "${FILES[@]}"; do
  mkdir "$TMP/$file.d"
  curl -fsSL --retry 3 -A 'climate-dataset-updater' -o "$TMP/$file.d/$file" "$BASE/$file"
done

# Reject incomplete downloads and mixed API versions before replacing a snapshot.
python3 -I - "$TMP" <<'PY'
import csv, json, sys
from pathlib import Path

def path(name):
    return Path(sys.argv[1]) / (name + '.d') / name

def require(ok, message):
    if not ok:
        raise SystemExit(message)

places = json.loads(path('destinations.json').read_bytes())
series = json.loads(path('seasonality.json').read_bytes())
by_slug = {d['slug']: d for d in places['destinations']}
areas = {a['code']: a for a in series['areas']}
links = {d['slug']: d['area_code'] for d in series['destinations']}
require(len(by_slug) == places['count'] == len(places['destinations']) > 0, 'Invalid destinations')
require(len(areas) == len(series['areas']) > 0 and set(links.values()) == set(areas), 'Invalid areas')
require(len(links) == len(series['destinations']) and links.keys() <= by_slug.keys(), 'Invalid mappings')
with path('climate.csv').open(newline='', encoding='utf-8') as f:
    reader = csv.DictReader(f)
    require(reader.fieldnames[:8] == 'slug name country region lat lng month weather_score'.split(), 'CSV header mismatch')
    rows = list(reader)
index = {(r['slug'], int(r['month'])): r for r in rows}
require(len(rows) == len(index) == 12 * len(by_slug), 'Missing or duplicate CSV rows')
for slug, d in by_slug.items():
    area = areas.get(links.get(slug))
    require(d['visitor_demand'] == area and len(d['months']) == 12, f'{slug}: inconsistent files')
    if area:
        require([m['month'] for m in area['months']] == [m['month'] for m in d['months']], f'{slug}: month mismatch')
    for i, m in enumerate(d['months'], 1):
        require(int(index[slug, i]['weather_score']) == m['weather_score'], f'{slug}: weather score mismatch')
print(f'Checked {len(by_slug)} destinations, {len(rows)} monthly rows, {len(links)} demand mappings and {len(areas)} distinct areas.')
PY
for file in "${FILES[@]}"; do
  mv "$TMP/$file.d/$file" "$ROOT/$file"
done
printf '%s\n' 'Review the diff and update package metadata and citations before release.'
