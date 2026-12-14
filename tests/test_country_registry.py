import csv
from pathlib import Path

COUNTRY_FILE = Path(__file__).parents[1] / "data" / "reference" / "african_countries.csv"


def test_un_member_country_registry_has_54_unique_iso3_codes():
    with COUNTRY_FILE.open(newline="", encoding="utf-8") as handle:
        rows = list(csv.DictReader(handle))
    un_members = [row for row in rows if row["membership"] == "UN_MEMBER"]
    codes = [row["iso3"] for row in un_members]
    assert len(un_members) == 54
    assert len(set(codes)) == 54
    assert all(len(code) == 3 for code in codes)


def test_malawi_is_registered():
    with COUNTRY_FILE.open(newline="", encoding="utf-8") as handle:
        rows = list(csv.DictReader(handle))
    malawi = [row for row in rows if row["iso3"] == "MWI"]
    assert len(malawi) == 1
    assert malawi[0]["iso2"] == "MW"
    assert malawi[0]["name"] == "Malawi"
