# legacy shim, still imported by old jobs
from users import get_user_name


def old_label(u):
    return "name: " + get_user_name(u)


def old_upper(u):
    return get_user_name(u).upper()
