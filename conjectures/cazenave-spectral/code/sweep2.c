// Screen connected graphs (graph6 on stdin) against Cazenave conjectures 6(ii),6(iii),6(iv-b),7.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#define MAXN 64
extern void dsyev_(char*,char*,int*,double*,int*,double*,double*,int*,int*);
static int n; static int adj[MAXN][MAXN]; static int deg[MAXN];
static int parse_g6(const char*s){
  const unsigned char*p=(const unsigned char*)s; if(*p=='>'){p+=10;}
  n=*p++-63; if(n>MAXN) return 0;
  memset(adj,0,sizeof adj); memset(deg,0,sizeof deg);
  int k=6,x=0;
  for(int j=1;j<n;j++)for(int i=0;i<j;i++){ if(k==6){x=*p++-63;k=0;} int b=(x>>(5-k))&1;k++; if(b){adj[i][j]=adj[j][i]=1;deg[i]++;deg[j]++;} }
  return 1;
}
static void eig(double*M,double*w){ char jz='N',up='U'; int N=n,lda=n,lw=64*MAXN,info; static double work[64*MAXN]; dsyev_(&jz,&up,&N,M,&lda,w,work,&lw,&info); }
static int radius(void){ int best=1<<30; int q[MAXN],d[MAXN];
  for(int s=0;s<n;s++){ for(int i=0;i<n;i++)d[i]=-1; d[s]=0;int h=0,t=0;q[t++]=s;int ecc=0;
    while(h<t){int u=q[h++]; for(int v=0;v<n;v++) if(adj[u][v]&&d[v]<0){d[v]=d[u]+1;ecc=d[v];q[t++]=v;}}
    if(t<n) return -1; if(ecc<best)best=ecc;} return best; }
int main(int argc,char**argv){
  char line[4096]; double minS[4]={1e9,1e9,1e9,1e9}; char ming[4][4096]; double minX[4]={1e9,1e9,1e9,1e9}; char minxg[4][4096]; long cnt=0,neig=0,viol[4]={0};
  double A[MAXN*MAXN],L[MAXN*MAXN],wa[MAXN],wl[MAXN];
  const char*nm[4]={"6ii  mu2^2>=4l2+1","6iii mu1^2>=4l2+8","6ivb R>=1.5sqrt(rk)+1-3sqrt2/2","7    R>=rad+sqrt2-3/2"};
  while(fgets(line,sizeof line,stdin)){
    line[strcspn(line,"\r\n")]=0; if(!line[0]) continue; if(!parse_g6(line)) continue; if(n<2) continue;
    double R=0; for(int i=0;i<n;i++)for(int j=i+1;j<n;j++) if(adj[i][j]) R+=1.0/sqrt((double)deg[i]*deg[j]);
    int rad=radius(); if(rad<0) continue; cnt++;
    int D1=0,D2=0; for(int i=0;i<n;i++){ if(deg[i]>D1){D2=D1;D1=deg[i];} else if(deg[i]>D2) D2=deg[i]; }
    int need6ii = (D2<=4), need6iii=(D1==3), need4 = (R < 1.5*sqrt(n)+1-1.5*sqrt(2.0)+1e-6);
    double s[4]={1e9,1e9,1e9,1e9}; double l2=0;
    if(need6ii||need6iii||need4){ neig++;
      for(int i=0;i<n;i++)for(int j=0;j<n;j++){A[i*n+j]=adj[i][j]; L[i*n+j]=(i==j)?deg[i]:-adj[i][j];}
      eig(A,wa); l2=wa[n-2];
      if(need6ii||need6iii){ eig(L,wl); double mu1=wl[n-1], mu2=wl[n-2]; if(need6ii) s[0]=mu2*mu2-4*l2-1; if(need6iii) s[1]=mu1*mu1-4*l2-8; }
      if(need4){ int rk=0; for(int i=0;i<n;i++) if(fabs(wa[i])>1e-7) rk++; s[2]=R-1.5*sqrt(rk)-1+1.5*sqrt(2.0);} }
    s[3]=R-rad-sqrt(2.0)+1.5;
    for(int c=0;c<4;c++){ if(s[c]<minS[c]){minS[c]=s[c];strcpy(ming[c],line);} int ok = (s[c]<1e8) && ((c==1)? (l2>2+1e-9) : (s[c]>1e-9)); if(ok && s[c]<minX[c]){minX[c]=s[c];strcpy(minxg[c],line);}
      if(s[c]<-1e-9){viol[c]++; if(viol[c]<=20) printf("VIOL %d %s slack=%.12g\n",c,line,s[c]);} }
  }
  printf("graphs=%ld\neigcalls=%ld\n",cnt,neig);
  for(int c=0;c<4;c++) printf("MIN %-32s %.12g %s viol=%ld\n",nm[c],minS[c],ming[c],viol[c]);
  for(int c=0;c<4;c++) printf("MINX %-32s %.12g %s\n",nm[c],minX[c],minxg[c]);
  return 0;
}
