# state_count: the state is a local variable.
N = 80_000_000


def main():
    s = 1
    for i in range(N):
        s = (s * 31 + i) % 1000003
    print(f"state {s}")


main()
