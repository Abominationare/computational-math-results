// Capacity of the relaxed "windowed" constraint: no 4-mer w at i and rc(w) at j with 4<=|i-j|<=D.
// Every 4-SSA word satisfies it, so its capacity is >= the 4-SSA capacity.
// Words of length n=D+4 checked; graph on (n-1)-mers; rho by power iteration with CW upper bound.
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
int rc4(int w){int r=0;for(int i=0;i<4;i++){r=r*4+(3-(w&3));w>>=2;}return r;}
int main(int argc,char**argv){
  int D=atoi(argv[1]); int n=D+4; long NW=1L<<(2*n); long NS=NW>>2;
  unsigned char *ok=calloc(NW,1); int RC[256];for(int w=0;w<256;w++)RC[w]=rc4(w);
  for(long x=0;x<NW;x++){ // positions: 4-mer at i = bits from the left
    int q[64]; for(int i=0;i<=n-4;i++) q[i]=(x>>(2*(n-4-i)))&255;
    int good=1; for(int i=0;i<=n-4&&good;i++)for(int j=i+4;j<=n-4;j++) if(q[j]==RC[q[i]]){good=0;break;}
    ok[x]=good; }
  double *a=malloc(NS*8),*b=malloc(NS*8); for(long s=0;s<NS;s++)a[s]=1.0;
  double lo=0,hi=0;
  for(int it=0;it<20000;it++){ double mx=0;
    for(long s=0;s<NS;s++){double t=0; for(int c=0;c<4;c++){long x=(s<<2)|c; if(ok[x]) t+=a[x&(NS-1)];} b[s]=t; if(t>mx)mx=t;}
    lo=1e9;hi=0; for(long s=0;s<NS;s++){ if(a[s]>1e-300){double r=b[s]/a[s]; if(r>hi)hi=r;} }
    for(long s=0;s<NS;s++)a[s]=b[s]/mx+1e-300;
    if(it%50==0) { // lower estimate: rho approx mx-normalised
    }
    if(it>200 && it%100==0){ static double prev=0; if(fabs(hi-prev)<1e-12)break; prev=hi; }
  }
  printf("D=%d window n=%d  CW upper %.8f  log2 %.6f\n",D,n,hi,log2(hi));
}
