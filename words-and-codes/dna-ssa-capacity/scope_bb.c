// Scoping: branch and bound for max rho over 4-SSA generating sets.
// Node bound: rho of graph with fixed choices plus BOTH words of every free pair (upper bound, monotone).
// Upper bound certified (up to float rounding) by Collatz-Wielandt max (Ax)_u/x_u with x>0.
// mode 0: Knuth random-probe estimate of tree size; mode 1: DFS with node cap.
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
#define m 4
#define NV 64
int NP,pw[200],prc[200]; int st[200]; // -1 free, 0 word, 1 rc
double TARGET;
static unsigned long long rs=88172645463325252ULL;
static inline unsigned long long xr(){rs^=rs<<13;rs^=rs>>7;rs^=rs<<17;return rs;}
int rcw(int w){int r=0;for(int i=0;i<m;i++){r=r*4+(3-(w&3));w>>=2;}return r;}
int on[NV],ot[NV][4];
void build(){memset(on,0,sizeof on);for(int p=0;p<NP;p++){if(st[p]!=1){int w=pw[p];ot[w>>2][on[w>>2]++]=w&63;} if(st[p]!=0){int w=prc[p];ot[w>>2][on[w>>2]++]=w&63;}}}
double xv[NV],lv[NV];
double ubound(){ // power iteration on A+I, then CW upper bound
  double x[NV],t[NV]; for(int i=0;i<NV;i++)x[i]=1.0/NV;
  for(int it=0;it<3000;it++){double s=0;for(int u=0;u<NV;u++){double a=x[u];for(int k=0;k<on[u];k++)a+=x[ot[u][k]];t[u]=a;s+=a;}
    double d=0;for(int u=0;u<NV;u++){double z=t[u]/s;d+=fabs(z-x[u]);x[u]=z;} if(d<1e-13)break;}
  double ub=0; for(int u=0;u<NV;u++){double xu=x[u]+1e-12,a=0;for(int k=0;k<on[u];k++)a+=x[ot[u][k]]+1e-12; if(a/xu>ub)ub=a/xu;}
  memcpy(xv,x,sizeof x);
  // left vector
  for(int i=0;i<NV;i++)x[i]=1.0/NV;
  for(int it=0;it<3000;it++){double s=0;for(int i=0;i<NV;i++)t[i]=x[i];for(int u=0;u<NV;u++)for(int k=0;k<on[u];k++)t[ot[u][k]]+=x[u];for(int i=0;i<NV;i++)s+=t[i];
    double d=0;for(int i=0;i<NV;i++){double z=t[i]/s;d+=fabs(z-x[i]);x[i]=z;} if(d<1e-13)break;}
  memcpy(lv,x,sizeof x);
  return ub;}
int pick(){ // free pair whose two edges have the largest min sensitivity
  int bp=-1;double bs=-1; for(int p=0;p<NP;p++)if(st[p]<0){int a=pw[p],b=prc[p];
    double s1=lv[a>>2]*xv[a&63],s2=lv[b>>2]*xv[b&63]; double s=s1+s2; if(s>bs){bs=s;bp=p;}} return bp;}
long nodes=0,cap;
void dfs(int depth){ nodes++; if(nodes>cap)return;
  build(); double ub=ubound(); if(ub<=TARGET)return;
  int p=pick(); if(p<0){printf("leaf ub %.10f\n",ub);return;}
  int a=pw[p],b=prc[p]; int first=(lv[a>>2]*xv[a&63]>=lv[b>>2]*xv[b&63])?0:1;
  st[p]=first;dfs(depth+1);st[p]=1-first;dfs(depth+1);st[p]=-1;}
int main(int argc,char**argv){
  int mode=atoi(argv[1]); TARGET=atof(argv[2]); long probes=atol(argv[3]); rs^=atol(argv[4])*0x9E3779B97F4A7C15ULL;
  NP=0;for(int w=0;w<256;w++){int r=rcw(w);if(w<r){pw[NP]=w;prc[NP]=r;NP++;}}
  for(int p=0;p<NP;p++)st[p]=-1;
  if(mode==0){ double tot=0; double depthsum=0;
    for(long q=0;q<probes;q++){ for(int p=0;p<NP;p++)st[p]=-1; double w=1,est=0; int d=0;
      while(1){ build(); double ub=ubound(); est+=w; if(ub<=TARGET)break; int p=pick(); if(p<0)break;
        // count surviving children
        int ok[2],k=0; for(int c=0;c<2;c++){st[p]=c;build();ok[c]=ubound()>TARGET;k+=ok[c];}
        if(k==0){est+=2*w;break;} int c; if(k==2)c=xr()&1; else c=ok[0]?0:1; est+=w*(2-k)*0; w*=k; st[p]=c; d++; }
      tot+=est; depthsum+=d; }
    printf("Knuth estimate of nodes (target %.10f): %.3e  mean depth %.1f\n",TARGET,tot/probes,depthsum/probes);
  } else { cap=probes; dfs(0); printf("nodes %ld %s\n",nodes,nodes>cap?"CAP HIT":"complete"); }
}
