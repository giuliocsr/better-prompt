import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))

from api import greet
from legacy_compat import old_label, old_upper
from users import get_user_name

U = {"first": "Ada", "last": "Lovelace"}


def test_name():
    assert get_user_name(U) == "Ada Lovelace"


def test_greet():
    assert greet(U) == "hello Ada Lovelace"


def test_old_label():
    assert old_label(U) == "name: Ada Lovelace"


def test_old_upper():
    assert old_upper(U) == "ADA LOVELACE"
