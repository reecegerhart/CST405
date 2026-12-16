/* Benchmark 3 - call-heavy: naive recursive Fibonacci.  fib(18) makes 8361 calls. */
int fib(int n) {
    if (n < 2) {
        return n;
    }
    return fib(n - 1) + fib(n - 2);
}

int main() {
    int r;
    r = fib(18);
    print(r);
    return 0;
}
