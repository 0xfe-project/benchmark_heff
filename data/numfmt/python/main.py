# numfmt: 1M integers and 1M floats formatted into one text, each on a
# line (str(), and format spec ".6f"): the integers x - 1073741823, the
# floats ((x % 2000001) - 1000000) / 64 with six decimals (each exact in
# binary and in six decimals, so no rounding is asked of any formatter), x
# drawn from MINSTD (x = x * 48271 % 2147483647, from 42), an integer and
# then a float each step; prints the text's length and byte sum.
N = 1_000_000


def main():
    parts = []
    x = 42
    for _ in range(N):
        x = x * 48271 % 2147483647
        a = x - 1073741823
        x = x * 48271 % 2147483647
        parts.append(f"{a}\n{(x % 2000001 - 1000000) / 64.0:.6f}\n")
    out = "".join(parts).encode()
    print(f"numbers {2 * N} bytes {len(out)} sum {sum(out)}")


main()
