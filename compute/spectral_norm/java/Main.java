// spectral_norm: the benchmarks game's spectral-norm, N = 2500: 10 rounds
// of u <- AtA v, v <- AtA u from u = 1, A(i,j) = 1 / ((i+j)(i+j+1)/2 + i + 1),
// each sum over j in order; prints round(sqrt(u.v / v.v) * 1e9).
public class Main {
    static final int N = 2500;

    static double a(int i, int j) { return 1.0 / (double) ((i + j) * (i + j + 1) / 2 + i + 1); }

    static void av(double[] v, double[] out) {
        for (int i = 0; i < N; i++) {
            double s = 0.0;
            for (int j = 0; j < N; j++) s += a(i, j) * v[j];
            out[i] = s;
        }
    }

    static void atv(double[] v, double[] out) {
        for (int i = 0; i < N; i++) {
            double s = 0.0;
            for (int j = 0; j < N; j++) s += a(j, i) * v[j];
            out[i] = s;
        }
    }

    static void atav(double[] v, double[] out, double[] tmp) { av(v, tmp); atv(tmp, out); }

    public static void main(String[] args) {
        double[] u = new double[N], v = new double[N], t = new double[N];
        java.util.Arrays.fill(u, 1.0);
        for (int k = 0; k < 10; k++) { atav(u, v, t); atav(v, u, t); }
        double vbv = 0.0, vv = 0.0;
        for (int i = 0; i < N; i++) { vbv += u[i] * v[i]; vv += v[i] * v[i]; }
        System.out.println((long) Math.floor(Math.sqrt(vbv / vv) * 1000000000.0 + 0.5));
    }
}
