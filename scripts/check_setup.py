"""Validate the local Day 1 scaffold; no network or data access."""
import json
from datetime import date
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
REQUIRED = (
    'README.md', 'docs/project_spec.md', 'docs/data_model.md',
    'docs/metric_dictionary.md', 'config/sources.json',
    'sql/bigquery/01_source_probe.sql', '.gitignore',
    'data/raw', 'data/processed', 'src/product_growth_lab',
)


def check(root: Path = ROOT) -> list[str]:
    errors = [f'Missing: {p}' for p in REQUIRED if not (root / p).exists()]
    try:
        sources = json.loads((root / 'config/sources.json').read_text())
        ga4 = sources['ga4']
        if date.fromisoformat(ga4['start_date']) > date.fromisoformat(ga4['end_date']):
            errors.append('Invalid GA4 date range')
        if not ga4['table'].endswith('.events_*'):
            errors.append('Invalid GA4 table pattern')
        h = sources['hillstrom']
        if h['expected_rows'] != 64000 or len(set(h['expected_arms'])) != 3:
            errors.append('Invalid Hillstrom source contract')
    except (OSError, ValueError, KeyError, TypeError) as exc:
        errors.append(f'Invalid source configuration: {exc}')
    return errors


if __name__ == '__main__':
    if sys.version_info < (3, 11):
        sys.exit('Python 3.11+ required')
    errors = check()
    if errors:
        sys.exit('\n'.join(errors))
    print('Day 1 scaffold: OK (local files and config only)')
    print('Live data access: not checked')
