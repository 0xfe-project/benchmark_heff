# base64_sha256: input.bin (32 MiB) encoded to Base64 (base64.b64encode,
# standard, padded) and decoded back, the round trip compared, and the
# SHA-256 (hashlib) of the bytes and of their Base64.
import base64
import hashlib


def main():
    try:
        with open("input.bin", "rb") as f:
            s = f.read()
    except OSError:
        print("no input.bin")
        raise SystemExit(1)
    e = base64.b64encode(s)
    d = base64.b64decode(e)
    print(f"encoded {len(e)}")
    print(f"roundtrip {'ok' if d == s else 'differs'}")
    print(f"sha256 {hashlib.sha256(s).hexdigest()}")
    print(f"sha256 of base64 {hashlib.sha256(e).hexdigest()}")


main()
