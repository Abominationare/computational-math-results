/* Method 3 (AI-generated): direct enumeration of S_n. For every x in S_n compute
   x^4, index it by its Lehmer rank, count preimages r(g); then
   a(n) = sum_g r(g)^2 / n!  (the division is checked to be exact). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static long long fact[16];
static long long rank_(const int *p, int n){ long long r=0; for(int i=0;i<n;i++){int c=0; for(int j=i+1;j<n;j++) if(p[j]<p[i]) c++; r+=c*fact[n-1-i];} return r; }
int main(int argc,char**argv){
  int nmax=argc>1?atoi(argv[1]):10; fact[0]=1; for(int i=1;i<16;i++) fact[i]=fact[i-1]*i;
  for(int n=1;n<=nmax;n++){
    unsigned *cnt=calloc(fact[n],sizeof(unsigned)); int p[16],q[16],used[16];
    for(long long k=0;k<fact[n];k++){
      long long t=k; memset(used,0,sizeof used);
      for(int i=0;i<n;i++){ long long f=fact[n-1-i]; int c=t/f; t%=f; for(int j=0;j<n;j++) if(!used[j]){ if(c==0){p[i]=j;used[j]=1;break;} c--; } }
      for(int i=0;i<n;i++) q[i]=p[p[p[p[i]]]];
      cnt[rank_(q,n)]++;
    }
    unsigned long long s=0; for(long long k=0;k<fact[n];k++) s+=(unsigned long long)cnt[k]*cnt[k];
    if(s%fact[n]){ printf("n=%d not divisible!\n",n); return 1; }
    printf("%d %llu\n",n,s/fact[n]); fflush(stdout); free(cnt);
  }
}
