# str_concat: s built as a list of pieces joined once (the Python way to
# grow a string); fields by str.split; t by ";".join of the reversed fields.
N = 10_000_000


def main():
    s = "".join([f"{(i * 7919) % 1000003}," for i in range(N)])
    fields = s.split(",")[:-1]
    h = 0
    for f in fields:
        h = (h * 31 + len(f) + ord(f[0])) % 1000000007
    t = ";".join(reversed(fields))
    sample = sum(map(ord, t[::1000]))
    print(f"len_s {len(s)}\nfields {len(fields)}\nhash {h}\nlen_t {len(t)}\nsample {sample}")


main()
