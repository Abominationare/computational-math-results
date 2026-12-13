// Erdos #848 exact solver.
// Graph: vertices a in [1,M] (mode L: with a^2+1 non-squarefree; mode D: all a),
// edge a~b (a!=b) iff ab+1 non-squarefree.
// mode L/D "cert": for every vertex v, decide whether earlier neighbours of v contain a clique of size c(v)=#{n<=v: n==7 mod 25}.
//   None found for all v<=M  <=>  max|A| <= c(N) for all N<=M (and the 7 mod 25 class attains c(N)).
//   Writes a colouring-tree certificate per v.
// mode "inc": exact omega(N) for every N<=M by incremental search (Russian-doll), prints changes.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <omp.h>
typedef unsigned long long u64; typedef __int128 i128;
static int n, W; static long M; static long *val; static u64 *adj; static int *idx;
static int *primes, np;
static long modinv(long a, long m){ long t=0,nt=1,r=m,nr=a%m; if(nr<0)nr+=m; while(nr){long q=r/nr,x;x=t-q*nt;t=nt;nt=x;x=r-q*nr;r=nr;nr=x;} if(r!=1) return -1; if(t<0)t+=m; return t;}
static long pw(long b,long e,long m){ long r=1; b%=m; while(e){ if(e&1) r=(long)((i128)r*b%m); b=(long)((i128)b*b%m); e>>=1;} return r;}
#define ADJ(i) (adj+(size_t)(i)*W)
static inline int tst(const u64*s,int i){return (s[i>>6]>>(i&63))&1;}
static inline void setb(u64*s,int i){s[i>>6]|=1ULL<<(i&63);}
static inline void clrb(u64*s,int i){s[i>>6]&=~(1ULL<<(i&63));}
static long c7(long v){ return v<7?0:(v-7)/25+1; }
// ---- certificate buffer ----
typedef struct { int *a; size_t len, cap; } buf;
static void push(buf*b,int x){ if(b->len==b->cap){b->cap=b->cap?2*b->cap:1024;b->a=realloc(b->a,b->cap*sizeof(int));} b->a[b->len++]=x; }
static long nodes_total=0;
// returns 1 if clique of size need found in P (P is consumed/modified? no: copied)
static int search(const u64*P, int need, buf*cb, int*clq, int depth, long*nodes){
  (*nodes)++;
  if(need<=0) return 1;
  u64 *Q = malloc(sizeof(u64)*W*3); u64*R=Q+W; u64*Pc=Q+2*W;
  memcpy(Q,P,sizeof(u64)*W);
  int cnt=0; for(int w=0;w<W;w++) cnt+=__builtin_popcountll(Q[w]);
  int *order=malloc(sizeof(int)*(cnt+1)), *col=malloc(sizeof(int)*(cnt+1)); int m=0,k=0;
  size_t hdr=0; int nclasses_low=0;
  if(cb){ hdr=cb->len; push(cb,0); }
  int remaining=cnt;
  while(remaining){
    k++; memcpy(R,Q,sizeof(u64)*W);
    int start=m;
    for(int w=0;w<W;w++) while(R[w]){ int b=__builtin_ctzll(R[w]); int v=w*64+b; R[w]&=R[w]-1; // take v
        order[m]=v; col[m]=k; m++; clrb(Q,v); remaining--;
        const u64*a=ADJ(v); for(int x=w;x<W;x++) R[x]&=~a[x]; }
    if(k<need && cb){ nclasses_low++; push(cb,m-start); for(int i=start;i<m;i++) push(cb,order[i]); }
  }
  if(cb) cb->a[hdr]=nclasses_low;
  // branch vertices: those with col>=need, processed from last to first
  int nb=0; for(int i=0;i<m;i++) if(col[i]>=need) nb++;
  if(cb) push(cb,nb);
  memcpy(Pc,P,sizeof(u64)*W);
  int found=0;
  for(int i=m-1;i>=0 && col[i]>=need;i--){
    int x=order[i]; clrb(Pc,x);
    if(cb) push(cb,x);
    u64*C=malloc(sizeof(u64)*W); const u64*a=ADJ(x); for(int w=0;w<W;w++) C[w]=Pc[w]&a[w];
    if(search(C,need-1,cb,clq,depth+1,nodes)){ clq[depth]=x; found=1; free(C); break; }
    free(C);
  }
  free(Q); free(order); free(col);
  return found;
}
int main(int argc,char**argv){
  if(argc<4){fprintf(stderr,"usage: solve M L|D cert|inc [certfile]\n");return 1;}
  M=atol(argv[1]); int loop = argv[2][0]=='L'; int inc = !strcmp(argv[3],"inc");
  long P = M+2; // primes up to sqrt(M*M+1) ~ M
  char*comp=calloc(P+1,1); primes=malloc(sizeof(int)*(P+1)); np=0;
  for(long i=2;i<=P;i++){ if(!comp[i]){primes[np++]=i; for(long j=i*i;j<=P;j+=i) comp[j]=1;} }
  // vertex set
  char*isv=calloc(M+1,1);
  if(loop){ // a^2+1 non-squarefree: p^2 | a^2+1 needs p==1 mod 4
    for(int t=0;t<np;t++){ long p=primes[t]; if(p%4!=1) continue; long m2=p*p; if(m2>M*M+1) break;
      long g=2; while(pw(g,(p-1)/2,p)!=p-1) g++; long s=pw(g,(p-1)/4,p); // s^2=-1 mod p
      // hensel: s' = s - (s^2+1)*inv(2s) mod p^2
      long f=(long)(((i128)s*s+1)%m2); long iv=modinv((2*s)%m2,m2); long s2=(long)(((i128)s - (i128)f*iv%m2 + 2*(i128)m2)%m2);
      if((long)(((i128)s2*s2+1)%m2)!=0){fprintf(stderr,"hensel fail p=%ld\n",p);return 1;}
      for(long r0=0;r0<2;r0++){ long r = r0? m2-s2 : s2; for(long a=r;a<=M;a+=m2) if(a>=1) isv[a]=1; }
    }
  } else for(long a=1;a<=M;a++) isv[a]=1;
  idx=malloc(sizeof(int)*(M+1)); val=malloc(sizeof(long)*(M+1)); n=0;
  for(long a=1;a<=M;a++){ idx[a]=-1; if(isv[a]){ idx[a]=n; val[n++]=a; } }
  W=(n+63)/64; adj=calloc((size_t)n*W,sizeof(u64));
  #pragma omp parallel for schedule(dynamic,16)
  for(int i=0;i<n;i++){ long a=val[i];
    for(int t=0;t<np;t++){ long p=primes[t]; long m2=p*p; if(m2 > a*M+1) break; if(a%p==0) continue;
      long r = (m2 - modinv(a%m2,m2))%m2; // b == -1/a mod p^2
      for(long b=r;b<=M;b+=m2) if(b>=1 && idx[b]>=0 && b!=a) setb(ADJ(i),idx[b]);
    } }
  long ecount=0; for(size_t i=0;i<(size_t)n*W;i++) ecount+=__builtin_popcountll(adj[i]);
  fprintf(stderr,"M=%ld mode=%c n=%d edges=%ld\n",M,loop?'L':'D',n,ecount/2);
  for(int i=0;i<n;i++) for(int j=0;j<i;j++) if(tst(ADJ(i),j)!=tst(ADJ(j),i)){fprintf(stderr,"asym\n");return 1;}
  if(inc){
    int om=0; int*clq=malloc(sizeof(int)*(n+1)); long nodes=0;
    u64*Pv=malloc(sizeof(u64)*W);
    for(int i=0;i<n;i++){
      memset(Pv,0,sizeof(u64)*W); for(int j=0;j<i;j++) if(tst(ADJ(i),j)) setb(Pv,j);
      if(search(Pv,om,NULL,clq,0,&nodes)){ om++; printf("N=%ld omega=%d c7=%ld clique:",val[i],om,c7(val[i]));
        for(int t=0;t<om-1;t++) printf(" %ld",val[clq[t]]); printf(" %ld\n",val[i]); fflush(stdout);}
    }
    printf("DONE M=%ld final omega=%d c7(M)=%ld nodes=%ld\n",M,om,c7(M),nodes); return 0;
  }
  // cert mode
  buf*bufs=calloc(n,sizeof(buf)); int bad=-1; long totnodes=0;
  int *vio=calloc(n,sizeof(int));
  #pragma omp parallel for schedule(dynamic,1) reduction(+:totnodes)
  for(int ii=n-1;ii>=0;ii--){ int i=ii;
    u64*Pv=calloc(W,sizeof(u64)); for(int j=0;j<i;j++) if(tst(ADJ(i),j)) setb(Pv,j);
    int*clq=malloc(sizeof(int)*(n+1)); long nodes=0;
    int need=(int)c7(val[i]);
    if(search(Pv,need,&bufs[i],clq,0,&nodes)){
      #pragma omp critical
      { vio[i]=1; printf("VIOLATION v=%ld: clique of size %d (> c7=%ld) :",val[i],need+1,c7(val[i])); for(int t=0;t<need;t++) printf(" %ld",val[clq[t]]); printf(" %ld\n",val[i]); fflush(stdout); }
    }
    totnodes+=nodes; free(Pv); free(clq);
  }
  size_t tot=0; for(int i=0;i<n;i++) tot+=bufs[i].len;
  int nv=0; for(int i=0;i<n;i++) nv+=vio[i];
  printf("DONE M=%ld n=%d violations=%d search_nodes=%ld cert_ints=%zu\n",M,n,nv,totnodes,tot);
  if(argc>4){ FILE*f=fopen(argv[4],"wb"); int hdr[2]={(int)M,n}; fwrite(hdr,4,2,f);
    for(int i=0;i<n;i++){ int h[2]={(int)val[i],(int)bufs[i].len}; fwrite(h,4,2,f); fwrite(bufs[i].a,4,bufs[i].len,f);} fclose(f);}
  return 0;
}
