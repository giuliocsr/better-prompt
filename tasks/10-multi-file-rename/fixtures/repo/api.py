from users import get_user_name


def greet(u):
    return "hello " + get_user_name(u)


def signature(u):
    return "-- " + get_user_name(u)
