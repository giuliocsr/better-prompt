import json


def main():
    with open("config.json") as f:
        cfg = json.load(f)
    print(cfg["greeting"])


if __name__ == "__main__":
    main()
