# list_pipeline: each stage a fresh list (list comprehensions), summed.
N = 1_000_000
ROUNDS = 100


def main():
    total = 0
    for r in range(ROUNDS):
        xs = list(range(N))
        ys = [(x * x + r) % 1000003 for x in xs]
        zs = [y for y in ys if y % 3 != 0]
        ws = [z * 2 + 1 for z in zs]
        total += sum(ws) + len(zs)
    print(f"total {total}")


main()
