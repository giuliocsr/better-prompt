import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "src"))

from calc import median


def test_two():
    assert median([10, 20]) == 15


def test_single():
    assert median([7]) == 7
