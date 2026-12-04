import subprocess
import sys


def test_normal():
    r = subprocess.run([sys.executable, "read_config.py"],
                       capture_output=True, text=True)
    assert r.returncode == 0
    assert r.stdout.strip() == "hello"
