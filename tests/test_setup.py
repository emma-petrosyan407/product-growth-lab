import json
from datetime import date
from scripts.check_setup import ROOT, check


def test_scaffold():
    assert check() == []


def test_missing_scaffold(tmp_path):
    assert check(tmp_path)


def test_source_period():
    cfg = json.loads((ROOT / 'config/sources.json').read_text())['ga4']
    assert (date.fromisoformat(cfg['end_date']) - date.fromisoformat(cfg['start_date'])).days + 1 == 92


def test_experiment_contract():
    cfg = json.loads((ROOT / 'config/sources.json').read_text())['hillstrom']
    assert cfg['expected_rows'] == 64000
    assert set(cfg['expected_arms']) == {'Mens E-Mail', 'Womens E-Mail', 'No E-Mail'}


def test_raw_data_ignored():
    ignore = (ROOT / '.gitignore').read_text()
    assert 'data/raw/**' in ignore and '.env' in ignore
