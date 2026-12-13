// DFS with run lengths: r[L] = number of trailing positions i with w[i] = P(w[i-L]).
// The word ends with x.P(x), |x| = L, iff r[L] >= L. Any occurrence is detected the
// first time it becomes a suffix, so checking suffixes suffices.
// usage: runs k m perm nmax [splitdepth]
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
typedef unsigned long long u64;
#define MAXN 96
static int k, m, nmax, P[8], sd;
typedef struct { uint8_t s[MAXN]; uint8_t r[MAXN]; } st_t; // s[j] = P(w[j]); r[L]
static u64 total[MAXN+1];
// try to append c to word of length n with state a; write new state into b; return 1 if ok
static inline int step(const st_t *a, st_t *b, int n, int c) {
  int badf = 0;
  for (int L = 1; L <= n; L++) {
    uint8_t rr = (a->s[n-L] == c) ? (uint8_t)(a->r[L] + 1) : 0;
    b->r[L] = rr;
    badf |= (L >= m) & (2*L <= n+1) & (rr >= L);
  }
  if (badf) return 0;
  memcpy(b->s, a->s, n); b->s[n] = P[c]; b->r[n+1] = 0;
  return 1;
}
static void dfs(const st_t *a, int n, u64 *cnt) {
  cnt[n]++;
  if (n == nmax) return;
  st_t b;
  if (n == nmax-1) { for (int c = 0; c < k; c++) cnt[n+1] += step(a, &b, n, c); return; }
  for (int c = 0; c < k; c++) if (step(a, &b, n, c)) dfs(&b, n+1, cnt);
}
static st_t *pre; static int np, cap;
static void rec(const st_t *a, int n) {
  total[n]++;
  if (n == sd) { total[n]--; if (np == cap) { cap *= 2; pre = realloc(pre, cap*sizeof(st_t)); } pre[np++] = *a; return; }
  st_t b; for (int c = 0; c < k; c++) if (step(a, &b, n, c)) rec(&b, n+1);
}
int main(int argc, char **argv) {
  k = atoi(argv[1]); m = atoi(argv[2]);
  for (int i = 0; i < k; i++) P[i] = argv[3][i] - '0';
  nmax = atoi(argv[4]); sd = argc > 5 ? atoi(argv[5]) : 12; if (sd > nmax) sd = nmax;
  if (nmax >= MAXN) return 1;
  st_t z; memset(&z, 0, sizeof z);
  cap = 1024; pre = malloc(cap*sizeof(st_t)); rec(&z, 0);
  #pragma omp parallel
  {
    u64 cnt[MAXN+1] = {0};
    #pragma omp for schedule(dynamic, 1)
    for (int j = 0; j < np; j++) dfs(&pre[j], sd, cnt);
    #pragma omp critical
    for (int n = 0; n <= nmax; n++) total[n] += cnt[n];
  }
  for (int n = 0; n <= nmax; n++) printf("%llu%c", total[n], n == nmax ? '\n' : ' ');
  return 0;
}
