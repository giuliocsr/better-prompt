import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))

from utils.format import money


def test_positive():
    assert money(1234) == "$12.34"


def test_negative():
    assert money(-5) == "-$0.05"


def test_zero_cents():
    assert money(100) == "$1.00"
