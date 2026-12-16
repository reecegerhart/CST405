/* Benchmark 2 - hot nested loop: 20x20 integer matrix multiply (flat arrays).
 * Inner loop runs 20*20*20 = 8000 times.  i*n and k*n are recomputed inside
 * the inner loop on purpose (no loop-invariant code motion in this compiler). */
int main() {
    int n;
    int total;
    int A[400];
    int B[400];
    int C[400];
    int i;
    int j;
    int k;
    int sum;
    int check;
    n = 20;
    total = n * n;

    for (i = 0; i < n; i = i + 1) {
        for (j = 0; j < n; j = j + 1) {
            A[i * n + j] = i + j;
            B[i * n + j] = i - j;
        }
    }

    for (i = 0; i < n; i = i + 1) {
        for (j = 0; j < n; j = j + 1) {
            sum = 0;
            for (k = 0; k < n; k = k + 1) {
                sum = sum + A[i * n + k] * B[k * n + j];
            }
            C[i * n + j] = sum;
        }
    }

    check = 0;
    for (i = 0; i < total; i = i + 1) {
        check = check + C[i];
    }
    print(C[0]);
    print(C[total - 1]);
    print(check);
    return 0;
}
