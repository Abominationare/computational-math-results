// Simulated annealing / tabu over generating sets for m-SSA (m=4 default).
// state: for each RC pair p, bit b[p] chooses word w or rc(w). rho via shifted power iteration (A+I), warm start.
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
#include <time.h>
int m,NV,NP; int pw[4096],prc[4096]; // pair word index and its rc (indices in 4^m)
int bit[4096];
static unsigned long long rs=88172645463325252ULL;
static inline unsigned long long xr(){rs^=rs<<13;rs^=rs>>7;rs^=rs<<17;return rs;}
static inline double ur(){return (xr()>>11)*(1.0/9007199254740992.0);}
int rcw(int w){int r=0;for(int i=0;i<m;i++){r=r*4+(3-(w&3));w>>=2;}return r;} // A0 C1 G2 T3, comp = 3-x
double vec[4096],tmp[4096];
int out_n[1024],out_t[1024][4];
void build(){memset(out_n,0,sizeof(out_n));for(int p=0;p<NP;p++){int w=bit[p]?prc[p]:pw[p];int u=w>>2,v=w&(NV-1);out_t[u][out_n[u]++]=v;}}
double rho(double *x,int iters,double tol){ // x warm vector (sum 1), returns rho(A); converge on vector change
  double lam=0;
  for(int it=0;it<iters;it++){
    double s=0; for(int u=0;u<NV;u++){double t=x[u];for(int k=0;k<out_n[u];k++)t+=x[out_t[u][k]];tmp[u]=t;s+=t;}
    double d=0; for(int u=0;u<NV;u++){double z=tmp[u]/s; d+=fabs(z-x[u]); x[u]=z;}
    lam=s-1; if(d<tol)break;}
  return lam;}
int main(int argc,char**argv){
  m=4; long iters=atol(argv[1]); rs^=atoll(argv[2])*0x9E3779B97F4A7C15ULL; double T0=atof(argv[3]),T1=atof(argv[4]);
  NV=1<<(2*(m-1)); int N=1<<(2*m); NP=0;
  for(int w=0;w<N;w++){int r=rcw(w); if(w<r){pw[NP]=w;prc[NP]=r;NP++;}}
  for(int p=0;p<NP;p++)bit[p]=xr()&1;
  if(argc>5){FILE*f=fopen(argv[5],"r");char s[16];while(fscanf(f,"%15s",s)==1){int w=0;for(int i=0;i<m;i++)w=w*4+(strchr("ACGT",s[i])-"ACGT");for(int p=0;p<NP;p++){if(pw[p]==w)bit[p]=0;if(prc[p]==w)bit[p]=1;}}fclose(f);}
  build(); double x[1024],y[1024]; for(int i=0;i<NV;i++)x[i]=1.0/NV; double cur=rho(x,100000,1e-13),best=cur; int bb[4096];memcpy(bb,bit,sizeof bit);
  clock_t c0=clock();
  for(long it=0;it<iters;it++){
    double T=T0*pow(T1/T0,(double)it/iters);
    int p=xr()%NP; bit[p]^=1; build(); memcpy(y,x,sizeof(double)*NV);
    double r=rho(y,20000,1e-11);
    if(r>=cur||ur()<exp((r-cur)/T)){cur=r;memcpy(x,y,sizeof(double)*NV);
      if(cur>best+1e-12){best=cur;memcpy(bb,bit,sizeof bit);}}
    else bit[p]^=1;
  }
  memcpy(bit,bb,sizeof bit); build(); for(int i=0;i<NV;i++)x[i]=1.0/NV; best=rho(x,200000,1e-15);
  fprintf(stderr,"best %.10f log2 %.10f time %.1fs\n",best,log2(best),(double)(clock()-c0)/CLOCKS_PER_SEC);
  printf("%.10f ",best); for(int p=0;p<NP;p++){int w=bit[p]?prc[p]:pw[p];for(int i=m-1;i>=0;i--)putchar("ACGT"[(w>>(2*i))&3]);putchar(' ');} putchar('\n');
}
