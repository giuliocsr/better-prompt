import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))

from utils.legacy import xx, yy


def test_xx():
    assert xx(2, 3) == 5


def test_yy():
    assert yy(4) == 8
