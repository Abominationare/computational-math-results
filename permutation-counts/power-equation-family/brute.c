/* Method 3 (AI-generated): brute force over the group elements.
   Usage: brute r p even n emax   -> prints N_H(a,b,n) for 1 <= a <= b <= emax.
   Elements of G(r,1,n): x(i) = (pi(i), c(i)); x maps point (i,k) to (pi(i), k + c(i) mod r).
   Composition and powers are done on this action directly (no cycle types are used).
   cnt[a][g] = #{x in H : x^a = g}, then N(a,b) = sum_g cnt[a][g] cnt[b][g]. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
static int n, r, p, ev, emax;
static long long fact[16];
static long long rank_el(const int *pi, const int *c) {
  long long rk = 0; int used[16] = {0};
  for (int i = 0; i < n; i++) { int s = 0; for (int j = 0; j < pi[i]; j++) if (!used[j]) s++; used[pi[i]] = 1; rk += s * fact[n - 1 - i]; }
  for (int i = 0; i < n; i++) rk = rk * r + c[i];
  return rk;
}
static int sign_even(const int *pi) { int inv = 0; for (int i = 0; i < n; i++) for (int j = i + 1; j < n; j++) if (pi[i] > pi[j]) inv++; return inv % 2 == 0; }
int main(int argc, char **argv) {
  r = atoi(argv[1]); p = atoi(argv[2]); ev = atoi(argv[3]); n = atoi(argv[4]); emax = atoi(argv[5]);
  fact[0] = 1; for (int i = 1; i < 16; i++) fact[i] = fact[i - 1] * i;
  long long G = fact[n]; for (int i = 0; i < n; i++) G *= r;
  uint32_t **cnt = malloc(sizeof(uint32_t *) * (emax + 1));
  for (int a = 1; a <= emax; a++) cnt[a] = calloc(G, sizeof(uint32_t));
  int pi[16], c[16];
  for (int i = 0; i < n; i++) pi[i] = i;
  long long nperm = fact[n], order = 0;
  for (long long t = 0; t < nperm; t++) {
    /* t-th permutation by unranking */
    int avail[16], m = n; long long x = t;
    for (int i = 0; i < n; i++) avail[i] = i;
    for (int i = 0; i < n; i++) { long long f = fact[n - 1 - i]; int k = x / f; x %= f; pi[i] = avail[k]; for (int j = k; j < m - 1; j++) avail[j] = avail[j + 1]; m--; }
    if (ev && !sign_even(pi)) continue;
    long long ncol = 1; for (int i = 0; i < n; i++) ncol *= r;
    for (long long u = 0; u < ncol; u++) {
      long long y = u; int cs = 0;
      for (int i = n - 1; i >= 0; i--) { c[i] = y % r; y /= r; cs += c[i]; }
      if (cs % p) continue;
      order++;
      int qp[16], qc[16], np2[16], nc[16];
      for (int i = 0; i < n; i++) { qp[i] = pi[i]; qc[i] = c[i]; }   /* q = x^1 */
      for (int a = 1; a <= emax; a++) {
        cnt[a][rank_el(qp, qc)]++;
        /* q <- q * x : apply q then x?  any fixed convention works as x^a commutes */
        for (int i = 0; i < n; i++) { np2[i] = pi[qp[i]]; nc[i] = (qc[i] + c[qp[i]]) % r; }
        memcpy(qp, np2, sizeof qp); memcpy(qc, nc, sizeof qc);
      }
    }
  }
  fprintf(stderr, "order %lld\n", order);
  for (int a = 1; a <= emax; a++) for (int b = a; b <= emax; b++) {
    unsigned long long s = 0; /* fits: <= |H|^2 */
    __uint128_t S = 0;
    for (long long g = 0; g < G; g++) S += (__uint128_t)cnt[a][g] * cnt[b][g];
    s = (unsigned long long)S;
    printf("%d %d %d %d %d %d %llu\n", r, p, ev, n, a, b, s);
  }
  return 0;
}
