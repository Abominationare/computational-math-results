// Count words over k letters avoiding x.sigma(x), |x|>=m, sigma(x) = perm applied
// letterwise to x (reversed when rev=1). Depth-first, checks only new suffixes.
// usage: dfs k m rev perm(e.g. 120) nmax [splitdepth]
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <omp.h>
typedef unsigned long long u64;
static int k, m, rev, nmax, P[16];
static inline int bad(const int *w, int len) { // does w[0..len-1] end with x.sigma(x)?
  for (int L = m; 2*L <= len; L++) {
    int st = len - 2*L, ok = 1;
    for (int i = L-1; i >= 0 && ok; i--) {     // compare from the end (cheap rejection)
      int xi = rev ? w[st + L - 1 - i] : w[st + i];
      if (w[st + L + i] != P[xi]) ok = 0;
    }
    if (ok) return 1;
  }
  return 0;
}
static void dfs(int *w, int len, u64 *cnt) {
  cnt[len]++;
  if (len == nmax) return;
  for (int c = 0; c < k; c++) {
    w[len] = c;
    if (!bad(w, len+1)) dfs(w, len+1, cnt);
  }
}
int main(int argc, char **argv) {
  k = atoi(argv[1]); m = atoi(argv[2]); rev = atoi(argv[3]);
  for (int i = 0; i < k; i++) P[i] = argv[4][i] - '0';
  nmax = atoi(argv[5]); int sd = argc > 6 ? atoi(argv[6]) : 10;
  if (sd > nmax) sd = nmax;
  // enumerate valid prefixes of length sd (counting shorter levels on the way)
  u64 total[256] = {0};
  int cap = 1 << 22, np = 0; int *pre = malloc(sizeof(int) * cap * sd);
  { int w[256]; int len = 0; int stackc[256]; stackc[0] = 0;
    // simple recursive lambda substitute
    void rec(int len) {
      total[len]++;
      if (len == sd) { memcpy(pre + (size_t)np*sd, w, sizeof(int)*sd); np++; total[len]--; return; }
      for (int c = 0; c < k; c++) { w[len] = c; if (!bad(w, len+1)) rec(len+1); }
    }
    rec(0); (void)stackc; (void)len;
  }
  #pragma omp parallel
  {
    u64 cnt[256] = {0}; int w[256];
    #pragma omp for schedule(dynamic, 1)
    for (int j = 0; j < np; j++) {
      memcpy(w, pre + (size_t)j*sd, sizeof(int)*sd);
      dfs(w, sd, cnt);
    }
    #pragma omp critical
    for (int n = 0; n <= nmax; n++) total[n] += cnt[n];
  }
  for (int n = 0; n <= nmax; n++) printf("%llu%c", total[n], n == nmax ? '\n' : ' ');
  return 0;
}
