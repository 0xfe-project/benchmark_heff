// base64_sha256: input.bin (32 MiB) encoded to Base64 (standard alphabet,
// padded) and decoded back, the round trip compared, and the SHA-256 of
// the bytes and of their Base64 -- both written here (std has neither).
// Koka has no byte type or binary file reading: read-text-file maps each
// invalid UTF-8 byte to a char of its "raw" range (losslessly), so the bytes
// are recovered from the chars into a vector of ints; the Base64 is a
// string (made in chunks from lists of chars, joined once), read back
// through std foreach; SHA-256 on std/num/int32 (wrapping, rotr, shr).
module main

import std/os/file
import std/os/path
import std/num/int32

val b64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

// ---- bytes from the text read ----

val raw-ofs = 0xEE000   // kklib's KK_RAW_UTF8_OFS: an invalid byte b reads as char raw-ofs + b

fun nbytes(c : char) : int
  val cp = c.int
  if cp < 0x80 then 1
  elif cp >= raw-ofs + 0x80 && cp <= raw-ofs + 0xFF then 1
  elif cp < 0x800 then 2 elif cp < 0x10000 then 3 else 4

fun bytes-of(s : string) : <div,exn> vector<int>
  var n := 0
  s.foreach fn(c) n := n + nbytes(c)
  var v := vector(n, 0)
  var k := 0
  s.foreach fn(c)
    val cp = c.int
    if cp < 0x80 then
      v[k] := cp
      k := k + 1
    elif cp >= raw-ofs + 0x80 && cp <= raw-ofs + 0xFF then
      v[k] := cp - raw-ofs
      k := k + 1
    elif cp < 0x800 then
      v[k] := 0xC0 + cp / 64
      v[k + 1] := 0x80 + cp % 64
      k := k + 2
    elif cp < 0x10000 then
      v[k] := 0xE0 + cp / 4096
      v[k + 1] := 0x80 + (cp / 64) % 64
      v[k + 2] := 0x80 + cp % 64
      k := k + 3
    else
      v[k] := 0xF0 + cp / 262144
      v[k + 1] := 0x80 + (cp / 4096) % 64
      v[k + 2] := 0x80 + (cp / 64) % 64
      v[k + 3] := 0x80 + cp % 64
      k := k + 4
  v

// ---- Base64 ----

val chunk = 3 * 16384

// the Base64 chars of bytes i .. i+len-1 of v, consed onto acc last first
fun enc(v : vector<int>, abc : vector<char>, i : int, stop : int, acc : list<char>) : <div,exn> list<char>
  if i + 3 <= stop then
    val x = v[i] * 65536 + v[i + 1] * 256 + v[i + 2]
    enc(v, abc, i + 3, stop, Cons(abc[x % 64], Cons(abc[(x / 64) % 64], Cons(abc[(x / 4096) % 64], Cons(abc[x / 262144], acc)))))
  elif stop - i == 1 then
    val x = v[i] * 65536
    Cons('=', Cons('=', Cons(abc[(x / 4096) % 64], Cons(abc[x / 262144], acc))))
  elif stop - i == 2 then
    val x = v[i] * 65536 + v[i + 1] * 256
    Cons('=', Cons(abc[(x / 64) % 64], Cons(abc[(x / 4096) % 64], Cons(abc[x / 262144], acc))))
  else acc

fun encode(v : vector<int>) : <div,exn> string
  val abc = b64.vector
  val n = v.length
  fun go(i : int, parts : list<string>) : <div,exn> list<string>
    if i >= n then parts
    else go(i + chunk, Cons(enc(v, abc, i, min(i + chunk, n), []).reverse.string, parts))
  go(0, []).reverse-join

fun decode(s : string, len : int) : <div,exn> (vector<int>, int)
  val value = vector-init-total(128, fn(c) b64.list.index-of(fn(d) d.int == c).max(0))
  var out := vector(len / 4 * 3, 0)
  var k := 0
  var q := 0
  var x := 0
  var pad2 := False
  s.foreach fn(c)
    x := x * 64 + value[c.int]
    q := q + 1
    if q == 3 then pad2 := (c == '=')
    if q == 4 then
      out[k] := x / 65536
      k := k + 1
      if !pad2 then
        out[k] := (x / 256) % 256
        k := k + 1
      if c != '=' then
        out[k] := x % 256
        k := k + 1
      x := 0
      q := 0
  (out, k)

// ---- SHA-256 ----

val kk : vector<int32> = [
  0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01,
  0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc,
  0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da, 0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
  0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
  0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070, 0x19a4c116, 0x1e376c08,
  0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
  0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2 ].map(uint32).vector

// the message schedule of the 64 bytes byte(off) .. byte(off+63)
fun schedule(byte : int -> exn int, off : int) : <div,exn> vector<int32>
  var w := vector(64, zero)
  for(0, 15) fn(i)
    val j = off + 4 * i
    w[i] := uint32(byte(j) * 16777216 + byte(j + 1) * 65536 + byte(j + 2) * 256 + byte(j + 3))
  for(16, 63) fn(i)
    val w15 = w[i - 15]
    val w2 = w[i - 2]
    val s0 = w15.rotr(7).xor(w15.rotr(18)).xor(w15.shr(3))
    val s1 = w2.rotr(17).xor(w2.rotr(19)).xor(w2.shr(10))
    w[i] := w[i - 16] + s0 + w[i - 7] + s1
  w

fun rounds(w : vector<int32>, h : vector<int32>, i : int, a : int32, b : int32, c : int32, d : int32,
           e : int32, f : int32, g : int32, hh : int32) : <div,exn> vector<int32>
  if i == 64 then [h[0] + a, h[1] + b, h[2] + c, h[3] + d, h[4] + e, h[5] + f, h[6] + g, h[7] + hh].vector
  else
    val t1 = hh + e.rotr(6).xor(e.rotr(11)).xor(e.rotr(25)) + e.and(f).xor(e.not.and(g)) + kk[i] + w[i]
    val t2 = a.rotr(2).xor(a.rotr(13)).xor(a.rotr(22)) + a.and(b).xor(a.and(c)).xor(b.and(c))
    rounds(w, h, i + 1, t1 + t2, a, b, c, d + t1, e, f, g)

// (noinline: inlined into its three uses, koka -O2 runs for minutes and 13 GB)
// the 8 words h after the block of the 64 bytes byte(off) .. byte(off+63)
noinline fun block(h : vector<int32>, byte : int -> exn int, off : int) : <div,exn> vector<int32>
  rounds(schedule(byte, off), h, 0, h[0], h[1], h[2], h[3], h[4], h[5], h[6], h[7])

// SHA-256 of the n bytes byte(0) .. byte(n-1), in hex
fun sha256(n : int, byte : int -> exn int) : <div,exn> string
  val h0 = [0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19].map(uint32).vector
  val full = n / 64 * 64
  fun go(h : vector<int32>, off : int) : <div,exn> vector<int32>
    if off >= full then h else go(block(h, byte, off), off + 64)
  val h1 = go(h0, 0)
  val r = n - full
  val total = if r + 9 <= 64 then 64 else 128
  val bits = n * 8
  val last = vector-init(total) fn(i)
    if i < r then byte(full + i)
    elif i == r then 0x80
    elif i >= total - 8 then (bits / exp2(8 * (total - 1 - i))) % 256
    else 0
  val h2 = block(h1, fn(i) last[i], 0)
  val h3 = if total == 128 then block(h2, fn(i) last[i], 64) else h2
  h3.list.map(fn(x) x.show-hex32(8, False, "")).join

pub fun main()
  val bytes = bytes-of(read-text-file("input.bin".path))
  val n = bytes.length
  val e = encode(bytes)
  val elen = e.count
  val (d, dn) = decode(e, elen)
  var same := dn == n
  for(0, n - 1) fn(i)
    if same && d[i] != bytes[i] then same := False
  val ec = e.vector
  println("encoded " ++ elen.show)
  println("roundtrip " ++ (if same then "ok" else "differs"))
  println("sha256 " ++ sha256(n, fn(i) bytes[i]))
  println("sha256 of base64 " ++ sha256(elen, fn(i) ec[i].int))
