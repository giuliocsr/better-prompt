import sys


def main():
    with open(sys.argv[1]) as f:
        total = 0
        for line in f:
            total += int(line)
    print(total)


if __name__ == "__main__":
    main()
