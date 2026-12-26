#!/usr/bin/env python3
import json
import sys
from bisect import bisect_right
from itertools import accumulate
from pathlib import Path

MIB = 1 << 20
CONSONANTS, VOWELS = "bcdfghjklmnprstvwz", "aeiou"
LATIN = ["é", "ü", "ñ", "ø", "å", "ç"]
COMBINING = ["è", "ä", "õ", "ú", "î", "ộ", "ắ"]
GREEK = ["α", "β", "γ", "δ", "λ", "π", "σ", "ω"]
CYRILLIC = ["д", "ж", "л", "м", "я"]
HANGUL = ["한", "국", "어", "가", "나", "다"]
CJK = ["語", "言", "字", "文", "書", "風", "水", "火"]
EMOJI = ["😀", "🚀", "🌏", "👍🏽", "👋🏻", "🙏🏿", "👨‍👩‍👧", "👩‍💻", "🏳️‍🌈", "👨‍❤️‍👨", "❤️", "1️⃣", "7️⃣"]
FLAGS = ["🇯🇵", "🇹🇼", "🇫🇷"]
SYLLABLES = (
    "ka ki ku ke ko ta ti tu te to na ni nu ne no ma mi mu me mo ra ri ru re ro sa si so la lo ban dor fe"
    "l gim hul jas pek vin wex zum"
).split()
VOCABULARY = (
    "the of and a to in is you that it he was for on are as with his they at be this from heff effect han"
    "dler thread fiber bytes file line word stream socket buffer kernel cache lambda closure monad green "
    "yield spawn channel pipe grep count sum zig rust ocaml haskell go"
).split()
ALU = (
    "GGCCGGGCGCGGTGGCTCACGCCTGTAATCCCAGCACTTTGGGAGGCCGAGGCGGGCGGATCACCTGAGGTCAGGAGTTCGAGACCAGCCTGGCCAACAT"
    "GGTGAAACCCCGTCTCTACTAAAAATACAAAAATTAGCCGGGCGTGGTGGCGCGCGCCTGTAATCCCAGCTACTCGGGAGGCTGAGGCAGGAGAATCGCT"
    "TGAACCCGGGAGGCGGAGGTTGCAGTGAGCCGAGATCGCGCCACTGCACTCCAGCCTGGGCGACAGAGCGAGACTCCGTCTCAAAAA"
)
IUB = {"a": 0.27, "c": 0.12, "g": 0.12, "t": 0.27, **dict.fromkeys("BDHKMNRSVWY", 0.02)}
HOMO = {"a": 0.3029549426680, "c": 0.1979883004921, "g": 0.1975473066391, "t": 0.3015094502008}


def lcg(seed, mask):
    while True:
        seed = (seed * 1103515245 + 12345) & mask
        yield seed >> 8


def noise(size, seed):
    period = 1 << 24
    block = bytearray(period)
    for i in range(period):
        seed = (seed * 1103515245 + 12345) & 0xFFFFFF
        block[i] = seed >> 16
    return (bytes(block) * (size // period + 1))[:size]


def zipfian(vocabulary, draw):
    r = next(draw) % 4000
    return vocabulary[0 if r * r % 4000 == 0 else r * (next(draw) % 4000) % 4000]


def csv(count):
    x = 11

    def draw():
        nonlocal x
        x = x * 48271 % 2147483647
        return x

    rows = ["id,name,city,amount,qty,note"]
    for i in range(count):
        a, b, c, d = draw(), draw(), draw(), draw()
        name = f'"Last{a % 1000}, First{a % 100}"' if a % 5 == 0 else f"Name{a % 10000}"
        note = '"He said ""hi"", ok"' if d % 7 == 0 else "" if d % 3 == 0 else f"n{d % 100}"
        rows.append(f"{i},{name},City{b % 40},{c % 1000000 // 100}.{c % 100:02},{c % 50 + 1},{note}")
    return "\n".join(rows) + "\n"


def fasta(count):
    modulus, state = 139968, 42

    def lines(text):
        return "".join(text[i : i + 60] + "\n" for i in range(0, len(text), 60))

    def tiled(text, size):
        return (text * (size // len(text) + 1))[:size]

    def drawn(table, size):
        nonlocal state
        symbols, limits = list(table), list(accumulate(table.values()))
        states = [state := (state * 3877 + 29573) % modulus for _ in range(modulus)]
        period = "".join(symbols[min(bisect_right(limits, s / modulus), len(symbols) - 1)] for s in states)
        state = states[(size - 1) % modulus]
        return tiled(period, size)

    return (
        ">ONE Homo sapiens alu\n" + lines(tiled(ALU, 2 * count))
        + ">TWO IUB ambiguity codes\n" + lines(drawn(IUB, 3 * count))
        + ">THREE Homo sapiens frequency\n" + lines(drawn(HOMO, 5 * count))
    )


def users(count):
    x = 7

    def draw(below):
        nonlocal x
        x = x * 48271 % 2147483647
        return x % below

    def user(i):
        entry = {"id": i, "name": f"user{i}", "email": f"user{i}@example.com", "active": draw(2) == 0, "score": draw(100000)}
        entry["tags"] = [f"tag{draw(50)}" for _ in range(draw(4))]
        entry["address"] = {"street": f"{draw(1000)} Main St", "city": f"City{draw(100)}", "zip": f"Z{draw(90000)}"}
        entry["friends"] = [{"id": draw(count), "weight": draw(10)} for _ in range(draw(5))]
        k = draw(2147483647)
        entry["note"] = None if k % 3 == 0 else f"note number {k}"
        return entry

    return json.dumps({"count": count, "users": [user(i) for i in range(count)]}, indent=2) + "\n"


def text(size):
    draw = lcg(12345, 0xFFFFFFFF)

    def pool(kind, word, i):
        plain = (CONSONANTS, VOWELS)[i % 2]
        if kind <= 5:
            return plain
        if kind == 6:
            return LATIN if next(draw) % 3 == 0 else plain
        if kind == 7:
            return (GREEK, CYRILLIC)[word % 2]
        if kind == 8:
            return CJK
        return EMOJI[:3] if next(draw) % 2 == 0 else plain

    def word(number):
        kind, length = next(draw) % 10, 2 + next(draw) % 7
        letters = []
        for i in range(length):
            letters_from = pool(kind, number, i)
            letters.append(letters_from[next(draw) % len(letters_from)])
        return "".join(letters).encode()

    vocabulary = [word(number) for number in range(4000)]
    out, left = bytearray(), 8 + next(draw) % 16
    while len(out) + len(piece := zipfian(vocabulary, draw)) + 1 <= size:
        out += piece
        left -= 1
        if left:
            out += b" "
        else:
            out += b"\n"
            left = 8 + next(draw) % 16
    return out


def graphemes(size):
    draw = lcg(20261019, 0xFFFFFFFF)

    def pick(pool):
        return pool[next(draw) % len(pool)]

    def letter(i):
        return pick(VOWELS if i % 2 else CONSONANTS)

    def cluster(kind, i):
        if kind <= 10:
            return letter(i)
        if kind <= 14:
            return pick(LATIN if kind <= 12 else COMBINING) if next(draw) % 3 == 0 else letter(i)
        if kind <= 18:
            return pick((GREEK, CYRILLIC, HANGUL, CJK)[kind - 15])
        r = next(draw) % 8
        if r < 3:
            return pick(EMOJI)
        if r == 3:
            return pick(FLAGS) + (pick(FLAGS) if next(draw) % 3 == 0 else "")
        return letter(i)

    def word():
        kind, length = next(draw) % 20, 2 + next(draw) % 7
        return "".join(cluster(kind, i) for i in range(length)).encode()

    vocabulary = [word() for _ in range(4000)]
    out = bytearray()
    while True:
        line = b" ".join([zipfian(vocabulary, draw) for _ in range(8 + next(draw) % 16)]) + b"\n"
        if len(out) + len(line) > size:
            return out
        out += line


def words(size):
    draw = lcg(20261019, 0xFFFFFFFF)
    distinct = {}
    while len(distinct) < 20000:
        distinct["".join([SYLLABLES[next(draw) % len(SYLLABLES)] for _ in range(2 + next(draw) % 3)]).encode()] = None
    vocabulary = list(distinct)
    limits = list(accumulate((1 << 30) // (i + 1) for i in range(len(vocabulary))))
    out, left = bytearray(), 5 + next(draw) % 16
    while len(out) + len(word := vocabulary[bisect_right(limits, ((next(draw) << 24) + next(draw)) % limits[-1])]) + 1 <= size:
        out += word
        left -= 1
        if left:
            out += b" "
        else:
            out += b"\n"
            left = 5 + next(draw) % 16
    out[-1:] = b"\n"
    return out


def lines(size, seed):
    draw = lcg(seed, 0x7FFFFFFF)
    out = bytearray()
    while True:
        count = next(draw) % 13
        parts = []
        for i in range(count):
            parts.append(VOCABULARY[next(draw) % len(VOCABULARY)])
            space = next(draw)
            if i + 1 < count:
                parts.append("\t" if space % 7 == 0 else " ")
        line = "".join(parts).encode() + b"\n"
        if len(out) + len(line) > size:
            return out
        out += line


KINDS = {
    "bytes": lambda size: noise(size, 20261015),
    "big": lambda size: noise(size, 20261010),
    "lines": lambda size: lines(size, 42),
    "pipe": lambda size: lines(size, 7),
    "csv": csv,
    "fasta": fasta,
    "users": users,
    "text": text,
    "graphemes": graphemes,
    "words": words,
}


def main():
    kind, out, size = sys.argv[1], Path(sys.argv[2]), int(sys.argv[3])
    if out.exists():
        return
    content = KINDS[kind](size)
    out.parent.mkdir(parents=True, exist_ok=True)
    partial = out.with_name(out.name + ".partial")
    partial.write_bytes(content.encode() if isinstance(content, str) else content)
    partial.rename(out)


if __name__ == "__main__":
    main()
