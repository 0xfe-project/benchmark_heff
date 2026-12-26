# json: input.json parsed by json.loads into dicts, lists, ints, strs,
# bools and None, the tree walked (how many objects, arrays, numbers and
# their sum, strings and their bytes, booleans and nulls), then written
# back minified by json.dumps, whose length is printed.
import json


def main():
    try:
        with open("input.json", "rb") as f:
            root = json.loads(f.read())
    except OSError:
        print("no input.json")
        raise SystemExit(1)
    t = dict.fromkeys(("objects", "arrays", "numbers", "sum", "strings", "bytes", "bools", "nulls"), 0)
    stack = [root]
    while stack:
        v = stack.pop()
        if isinstance(v, dict):
            t["objects"] += 1
            stack.extend(v.values())
        elif isinstance(v, list):
            t["arrays"] += 1
            stack.extend(v)
        elif isinstance(v, str):
            t["strings"] += 1
            t["bytes"] += len(v.encode())
        elif isinstance(v, bool):
            t["bools"] += 1
        elif v is None:
            t["nulls"] += 1
        else:
            t["numbers"] += 1
            t["sum"] += int(v)
    out = json.dumps(root, separators=(",", ":"), ensure_ascii=False).encode()
    print(" ".join(f"{k} {v}" for k, v in t.items()))
    print(f"length {len(out)}")


main()
