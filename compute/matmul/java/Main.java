// matmul: C = A x B, N x N matrices of doubles, the naive O(N^3) product
// (loops i, k, j over double[][] rows).  A(i,j) = (3i + 5j) % 17 - 8,
// B(i,j) = (7i + 2j) % 13 - 6: small integers, so every sum is exact.
// Prints the sum of C and C(N/2, N/3).
public class Main {
    static final int N = 1000;

    public static void main(String[] args) {
        double[][] a = new double[N][N], b = new double[N][N], c = new double[N][N];
        for (int i = 0; i < N; i++)
            for (int j = 0; j < N; j++) {
                a[i][j] = (3 * i + 5 * j) % 17 - 8;
                b[i][j] = (7 * i + 2 * j) % 13 - 6;
            }
        for (int i = 0; i < N; i++) {
            double[] ci = c[i];
            for (int k = 0; k < N; k++) {
                double aik = a[i][k];
                double[] bk = b[k];
                for (int j = 0; j < N; j++) ci[j] += aik * bk[j];
            }
        }
        double sum = 0;
        for (double[] row : c) for (double x : row) sum += x;
        System.out.println("sum " + (long) sum + " center " + (long) c[N / 2][N / 3]);
    }
}
