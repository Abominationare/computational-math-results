/* Local search (simulated annealing on swaps) for double sequences in a finite group.
   Usage: search_sa tables.txt n id prop seconds seed
   prop: DS  g0=1, g in P2(G), (g0, linear quotients g_{t-1}^{-1}g_t) in P2(G)
         DR  cyclic, g in P2(G\1), cyclic quotients in P2(G\1)
         DH  cyclic, g in P2(G),   cyclic products g_{t-1}g_t in P2(G)
         DSH cyclic, g in P2(G\1), cyclic products in P2(G\1)   (doubly #-harmonious)
   The sequence g always holds every element of A exactly twice (it is a permutation
   of that multiset); a move swaps two positions. The cost counts derived values that
   are outside A or that occur more than twice; cost 0 means a valid sequence.
   Prints "FOUND n i PROP len e0 e1 ..." (0-based element indices) or "NONE n i PROP".
   The tables file may hold many groups; only the requested one is read. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <time.h>
#define MX 520
static int FOCUS=7;
static int n, *T, INV[MX], L, prop, inA[MX], cyc;
static int seq[2*MX], cd[MX], cost;
static unsigned long long rs;
static inline unsigned long long rnd64(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static inline unsigned rndn(unsigned k){ return (unsigned)((rnd64()>>11) % k); }
static inline double rndu(void){ return (rnd64()>>11) * (1.0/9007199254740992.0); }
static inline int op(int x,int y){ return (prop<=1)? T[INV[x]*n+y] : T[x*n+y]; }
/* derived value at position t (t>=1, or t==0 for cyclic: uses seq[L-1]) */
static inline int der(int t){
  if(t==0) return cyc ? op(seq[L-1],seq[0]) : seq[0];
  return op(seq[t-1],seq[t]);
}
static inline void dec(int d){ if(!inA[d]) cost--; else { if(cd[d]>2) cost--; } cd[d]--; }
static inline void inc(int d){ if(!inA[d]) cost++; else { if(cd[d]>=2) cost++; } cd[d]++; }
static double now(void){ struct timespec ts; clock_gettime(CLOCK_MONOTONIC,&ts); return ts.tv_sec+1e-9*ts.tv_nsec; }

int main(int argc,char**argv){
  if(argc<7){ fprintf(stderr,"usage\n"); return 2; }
  FILE*f=fopen(argv[1],"r"); if(!f){ perror("tables"); return 2; }
  int wn=atoi(argv[2]), wi=atoi(argv[3]);
  const char*p=argv[4]; double secs=atof(argv[5]);
  rs=strtoull(argv[6],0,10)*2654435761ULL+88172645463325252ULL ^ ((unsigned long long)wn<<32) ^ ((unsigned long long)wi<<8);
  if(!rs) rs=1;
  prop = !strcmp(p,"DS")?0: !strcmp(p,"DR")?1: !strcmp(p,"DH")?2: !strcmp(p,"DSH")?3:-1;
  if(prop<0){ fprintf(stderr,"bad prop\n"); return 2; }
  char line[1024]; int found=0;
  while(fgets(line,sizeof line,f)){
    int gn,gi; if(line[0]!='G'||sscanf(line,"G %d %d",&gn,&gi)!=2) continue;
    if(gn==wn&&gi==wi){ found=1; break; }
    for(int a=0;a<gn;a++){ int c; while((c=fgetc(f))!='\n'&&c!=EOF); } /* skip rows */
  }
  if(!found){ fprintf(stderr,"group not found\n"); return 2; }
  n=wn; if(n>MX){ fprintf(stderr,"too large\n"); return 2; }
  T=malloc(sizeof(int)*n*n);
  for(int a=0;a<n*n;a++) if(fscanf(f,"%d",&T[a])!=1){ fprintf(stderr,"short table\n"); return 2; }
  fclose(f);
  for(int a=0;a<n;a++) for(int b=0;b<n;b++) if(T[a*n+b]==0) INV[a]=b;
  for(int a=0;a<n;a++) inA[a] = (prop==0||prop==2) ? 1 : (a!=0);
  int k=0; for(int a=0;a<n;a++) k+=inA[a]; L=2*k; cyc=(prop!=0);
  int lo = (prop==0)?1:0;     /* DS: position 0 is fixed to the identity */
  double t0=now(); long long restarts=0, moves=0;
  while(now()-t0 < secs){
    restarts++;
    /* random initial arrangement of the multiset */
    int m=0; for(int a=0;a<n;a++) if(inA[a]){ seq[m++]=a; seq[m++]=a; }
    if(prop==0){ /* put one identity first */ for(int t=0;t<L;t++) if(seq[t]==0){ int x=seq[0]; seq[0]=0; seq[t]=x; break; } }
    for(int i=L-1;i>lo;i--){ int j=lo+rndn(i-lo+1); int x=seq[i]; seq[i]=seq[j]; seq[j]=x; }
    memset(cd,0,sizeof cd); cost=0;
    for(int t=0;t<L;t++) inc(der(t));
    double T0=0.6, T1=0.05; double SF = getenv("SF")? atof(getenv("SF")) : 30;
    long long steps = (long long)(SF*L*L);
    int best=cost; if(getenv("FOCUS")) FOCUS=atoi(getenv("FOCUS"));
    if(getenv("T0")) T0=atof(getenv("T0")); if(getenv("T1")) T1=atof(getenv("T1"));
    for(long long s=0; s<steps && cost>0; s++){
      if((s&0xFFFF)==0 && now()-t0>=secs) break;
      double temp = T0*pow(T1/T0,(double)s/steps);
      int i=-1, j=lo+rndn(L-lo);
      /* min-conflicts bias: usually move an element next to a bad derived value */
      if(rndn(10)<FOCUS){
        for(int tries=0;tries<64;tries++){
          int q=rndn(L); if(!cyc && q==0) continue;
          int d=der(q);
          if(!inA[d] || cd[d]>2){ int c=q-(int)rndn(2); if(c<0) c=L-1; if(c>=lo){ i=c; break; } }
        }
      }
      if(i<0) i=lo+rndn(L-lo);
      if(i==j||seq[i]==seq[j]) continue;
      /* affected derived positions: i, i+1, j, j+1 (cyclic mod L; in DS position L wraps to nothing) */
      int pos[4], np=0;
      int cand[4]={i,i+1,j,j+1};
      for(int c=0;c<4;c++){
        int q=cand[c]; if(q==L){ if(!cyc) continue; q=0; }
        int dup=0; for(int e=0;e<np;e++) if(pos[e]==q) dup=1;
        if(!dup) pos[np++]=q;
      }
      int old=cost;
      for(int e=0;e<np;e++) dec(der(pos[e]));
      int x=seq[i]; seq[i]=seq[j]; seq[j]=x;
      for(int e=0;e<np;e++) inc(der(pos[e]));
      int delta=cost-old; moves++;
      if(delta<=0 || rndu() < exp(-delta/temp)){ if(cost<best) best=cost; continue; }
      for(int e=0;e<np;e++) dec(der(pos[e]));
      x=seq[i]; seq[i]=seq[j]; seq[j]=x;
      for(int e=0;e<np;e++) inc(der(pos[e]));
    }
    if(getenv("VERB")) fprintf(stderr,"restart %lld best %d final %d\n",restarts,best,cost);
    if(cost==0){
      printf("FOUND %d %d %s %d",wn,wi,p,L); for(int t=0;t<L;t++) printf(" %d",seq[t]); printf("\n");
      fprintf(stderr,"%d %d %s restarts %lld moves %lld time %.2f\n",wn,wi,p,restarts,moves,now()-t0);
      return 0;
    }
  }
  printf("NONE %d %d %s\n",wn,wi,p);
  fprintf(stderr,"%d %d %s NONE restarts %lld moves %lld\n",wn,wi,p,restarts,moves);
  return 1;
}
