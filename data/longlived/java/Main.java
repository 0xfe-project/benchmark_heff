// longlived: a heap of many small long-lived objects: 1M records (id, a
// name String of its own, a score; records) live for the whole run, and 10
// passes each replace every record by a new one (the same id and name, the
// score rehashed) -- 10M records made and dropped while the 1M others live
// in the old generation.  Prints the count, the names' total length and
// the scores' sum.
public class Main {
    static final int N = 1000000, PASSES = 10;

    record Rec(int id, String name, long score) {}

    public static void main(String[] args) {
        Rec[] recs = new Rec[N];
        long x = 42;
        for (int i = 0; i < N; i++) {
            x = x * 48271 % 2147483647;
            recs[i] = new Rec(i, "item" + i, x % 1000);
        }
        for (int p = 0; p < PASSES; p++)
            for (int i = 0; i < N; i++) {
                Rec old = recs[i];
                recs[i] = new Rec(old.id(), old.name(), (old.score() * 31 + i + p) % 1000003);
            }
        long names = 0, sum = 0;
        for (Rec r : recs) { names += r.name().length(); sum += r.score(); }
        System.out.println("records " + N + " names " + names + " checksum " + sum);
    }
}
