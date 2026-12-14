// Audit 2026-12-14 (AI-generated): independent brute force, written without reading brute.c of the audited folder.
// Audit brute force (independent): N_H(a,b)/|H| for H <= G(r,1,n), 2<=a<=b<=10.
// usage: bf r p even n
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int n,r,p,ev; static long long fact[13];
static long long rankperm(const int*P){ long long rk=0; for(int i=0;i<n;i++){int c=0; for(int j=i+1;j<n;j++) if(P[j]<P[i]) c++; rk=rk*(n-i)+c;} return rk; }
static int parity(const int*P){int s=0; for(int i=0;i<n;i++) for(int j=i+1;j<n;j++) if(P[j]<P[i]) s^=1; return s;}
static int nextperm(int*a){int i=n-2; while(i>=0&&a[i]>=a[i+1]) i--; if(i<0) return 0; int j=n-1; while(a[j]<=a[i]) j--; int t=a[i];a[i]=a[j];a[j]=t; for(int l=i+1,h=n-1;l<h;l++,h--){t=a[l];a[l]=a[h];a[h]=t;} return 1;}
int main(int argc,char**argv){
  r=atoi(argv[1]); p=atoi(argv[2]); ev=atoi(argv[3]); n=atoi(argv[4]);
  fact[0]=1; for(int i=1;i<13;i++) fact[i]=fact[i-1]*i;
  long long rn=1; for(int i=0;i<n;i++) rn*=r; long long G=fact[n]*rn;
  unsigned int *h[11]; for(int a=1;a<=10;a++){h[a]=calloc(G,sizeof(unsigned int)); if(!h[a]){fprintf(stderr,"oom\n");return 1;}}
  int s[12],c[12],P[12],C[12]; for(int i=0;i<n;i++) s[i]=i; long long H=0;
  do{
    if(ev && parity(s)) continue;
    for(long long cc=0;cc<rn;cc++){
      long long t=cc; int cs=0; for(int i=0;i<n;i++){c[i]=t%r; t/=r; cs+=c[i];}
      if(cs%p) continue;
      H++;
      memcpy(P,s,sizeof(int)*n); memcpy(C,c,sizeof(int)*n);
      for(int a=1;a<=10;a++){
        long long cr=0; for(int i=n-1;i>=0;i--) cr=cr*r+C[i];
        h[a][rankperm(P)*rn+cr]++;
        int P2[12],C2[12]; for(int i=0;i<n;i++){C2[i]=(C[i]+c[P[i]])%r; P2[i]=s[P[i]];}
        memcpy(P,P2,sizeof(int)*n); memcpy(C,C2,sizeof(int)*n);
      }
    }
  }while(nextperm(s));
  for(int a=2;a<=10;a++) for(int b=a;b<=10;b++){
    unsigned long long N=0; for(long long g=0;g<G;g++) N+=(unsigned long long)h[a][g]*h[b][g];
    if(N%H) printf("NONINT %d %d\n",a,b);
    printf("%d %d %llu\n",a,b,N/H);
  }
  return 0;
}
