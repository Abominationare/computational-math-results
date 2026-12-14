/* Double sequences via 2-plexes of the Cayley table and an Euler circuit.
   Usage: search_plex tables.txt n id prop seconds seed
   prop: DS, DR, DH, DSH as in search.c / search_sa.c. Output: "FOUND n i PROP len e0 e1 ..."
   (0-based element indices, same format as the other searches) or "NONE n i PROP".

   Idea. Read a cyclic sequence g_0..g_{L-1} as a closed walk whose step g_{t-1} -> g_t carries
   the label d_t (the quotient g_{t-1}^{-1} g_t for DS/DR, the product g_{t-1} g_t for DH/DSH).
   Every element of A is visited twice and every label of A is used twice, so the L steps form
   a set of cells (x, a) of the table "x -> tgt(x,a)" (tgt = x a, resp. x^{-1} a) with every row
   x, every column (label) a and every target used exactly twice: a 2-plex. Conversely every
   2-plex whose digraph is connected has an Euler circuit, and that circuit is a valid sequence.
   So we search for a 2-plex by local search (tabu, min-conflicts), and when the digraph is not
   connected we perturb and keep searching. The Euler circuit is built with Hierholzer's method.

   DS (linear quotients, g_0 = 1): add a closing step g_{L-1} = z -> 1 with label z^{-1}, which
   is not counted. Then the label 1 is used once by real steps (d_0 = g_0 = 1 is the other use)
   and z must lie in the commutator subgroup G' (see search_sa.c). We fix z at each restart,
   force the cell (z, z^{-1}), give column 1 capacity 1 among the free cells, and rotate the Euler
   circuit so that the forced step comes last.

   The output is only a candidate: it is checked by the separate verifiers (verify_py.py, verify.g). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#define MX 1100
static int n, *T, INV[MX], prop, inA[MX], inD[MX];
static int L;                 /* number of steps in the cyclic sequence (= 2|A|) */
static int NF;                /* number of free cells */
static int cr[2*MX], cc[2*MX];/* free cell k: row cr[k], column cc[k] */
static int rcnt[MX], scnt[MX];
static int fz=-1;             /* DS: forced cell (fz, fz^-1) */
static int cost;
static unsigned long long rs;
static inline unsigned long long rnd64(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static inline unsigned rndn(unsigned k){ return (unsigned)((rnd64()>>11) % k); }
static double now(void){ struct timespec ts; clock_gettime(CLOCK_MONOTONIC,&ts); return ts.tv_sec+1e-9*ts.tv_nsec; }
static inline int tgt(int x,int a){ return (prop<=1)? T[x*n+a] : T[INV[x]*n+a]; }
static inline int ex(int c){ return c>2 ? c-2 : 0; }
static int *validrows[MX], nvalid[MX];   /* per column: rows x in A with tgt(x,a) in A */
static long long *tabu;                  /* tabu[x*n+a]: iteration until which (x,a) may not be entered */

/* union-find for connectivity */
static int uf[MX];
static int find(int x){ while(uf[x]!=x){ uf[x]=uf[uf[x]]; x=uf[x]; } return x; }
static int components(void){
  for(int a=0;a<n;a++) uf[a]=a;
  for(int k=0;k<NF;k++){ int a=find(cr[k]), b=find(tgt(cr[k],cc[k])); if(a!=b) uf[a]=b; }
  if(fz>=0){ int a=find(fz), b=find(tgt(fz,INV[fz])); if(a!=b) uf[a]=b; }
  int c=0; for(int a=0;a<n;a++) if(inA[a] && find(a)==a) c++;
  return c;
}

/* Hierholzer on the directed multigraph of all L steps; writes the vertex sequence to out[0..L-1] */
static int eh_head[MX], eh_next[2*MX+2], eh_to[2*MX+2], eh_used[2*MX+2], eh_id[2*MX+2];
static int euler(int *out){
  int ne=0; for(int a=0;a<n;a++) eh_head[a]=-1;
  for(int k=0;k<NF;k++){ int x=cr[k]; eh_to[ne]=tgt(x,cc[k]); eh_id[ne]=k; eh_used[ne]=0; eh_next[ne]=eh_head[x]; eh_head[x]=ne; ne++; }
  int forced=-1;
  if(fz>=0){ int x=fz; eh_to[ne]=tgt(x,INV[x]); eh_id[ne]=-1; eh_used[ne]=0; eh_next[ne]=eh_head[x]; eh_head[x]=ne; forced=ne; ne++; }
  if(ne!=L) return 0;
  /* iterative Hierholzer: stack of (vertex, edge used to arrive) */
  static int stv[2*MX+4], ste[2*MX+4], cv[2*MX+4], ce[2*MX+4];
  int sp=0, nc=0, start = (fz>=0)? 0 : cr[0];
  stv[sp]=start; ste[sp]=-1; sp++;
  while(sp){
    int v=stv[sp-1];
    while(eh_head[v]>=0 && eh_used[eh_head[v]]) eh_head[v]=eh_next[eh_head[v]];
    if(eh_head[v]>=0){ int e=eh_head[v]; eh_used[e]=1; eh_head[v]=eh_next[e]; stv[sp]=eh_to[e]; ste[sp]=e; sp++; }
    else { sp--; cv[nc]=stv[sp]; ce[nc]=ste[sp]; nc++; }
  }
  if(nc!=L+1) return 0;
  /* cv reversed is the circuit: vertices cv[nc-1], ..., cv[0]; edge ce[j] arrives at cv[j] */
  int seqv[2*MX+4], seqe[2*MX+4];
  for(int j=0;j<nc;j++){ seqv[j]=cv[nc-1-j]; seqe[j]=ce[nc-1-j]; } /* seqe[j] arrives at seqv[j], seqe[0]=-1 */
  if(fz<0){ for(int t=0;t<L;t++) out[t]=seqv[t]; return 1; }
  /* DS: rotate so that the forced edge is the last step, i.e. the walk starts at its head (1) */
  int j0=-1; for(int j=1;j<nc;j++) if(seqe[j]==forced){ j0=j; break; }
  if(j0<0) return 0;
  for(int t=0;t<L;t++){ int j=j0+t; if(j>=nc) j-=L; out[t]=seqv[j]; }
  return 1;
}

int main(int argc,char**argv){
  if(argc<7){ fprintf(stderr,"usage: search_plex tables n id prop seconds seed\n"); return 2; }
  FILE*f=fopen(argv[1],"r"); if(!f){ perror("tables"); return 2; }
  int wn=atoi(argv[2]), wi=atoi(argv[3]); const char*p=argv[4]; double secs=atof(argv[5]);
  rs=(strtoull(argv[6],0,10)*2654435761ULL+88172645463325252ULL) ^ ((unsigned long long)wn<<32) ^ ((unsigned long long)wi<<8); if(!rs) rs=1;
  prop = !strcmp(p,"DS")?0: !strcmp(p,"DR")?1: !strcmp(p,"DH")?2: !strcmp(p,"DSH")?3:-1;
  if(prop<0){ fprintf(stderr,"bad prop\n"); return 2; }
  char line[1024]; int found=0;
  while(fgets(line,sizeof line,f)){
    int gn,gi; if(line[0]!='G'||sscanf(line,"G %d %d",&gn,&gi)!=2) continue;
    if(gn==wn&&gi==wi){ found=1; break; }
    for(int a=0;a<gn;a++){ int c; while((c=fgetc(f))!='\n'&&c!=EOF); }
  }
  if(!found){ fprintf(stderr,"group not found\n"); return 2; }
  n=wn; if(n>MX){ fprintf(stderr,"too large\n"); return 2; }
  T=malloc(sizeof(int)*n*n);
  for(int a=0;a<n*n;a++) if(fscanf(f,"%d",&T[a])!=1){ fprintf(stderr,"short table\n"); return 2; }
  fclose(f);
  for(int a=0;a<n;a++) for(int b=0;b<n;b++) if(T[a*n+b]==0) INV[a]=b;
  for(int a=0;a<n;a++) inA[a] = (prop==0||prop==2) ? 1 : (a!=0);
  memset(inD,0,sizeof inD); inD[0]=1;
  for(int a=0;a<n;a++) for(int b=0;b<n;b++) inD[T[T[INV[a]*n+INV[b]]*n+T[a*n+b]]]=1;
  for(int ch=1;ch;){ ch=0; for(int a=0;a<n;a++) if(inD[a]) for(int b=0;b<n;b++) if(inD[b]&&!inD[T[a*n+b]]){ inD[T[a*n+b]]=1; ch=1; } }
  int k=0; for(int a=0;a<n;a++) k+=inA[a]; L=2*k;
  for(int a=0;a<n;a++){ validrows[a]=malloc(sizeof(int)*n); nvalid[a]=0;
    if(inA[a]) for(int x=0;x<n;x++) if(inA[x] && inA[tgt(x,a)]) validrows[a][nvalid[a]++]=x; }
  for(int a=0;a<n;a++) if(inA[a] && nvalid[a] < ((prop==0 && a==0)? 1 : 2)){
    printf("NONE %d %d %s\n",wn,wi,p); fprintf(stderr,"column %d has too few valid cells\n",a); return 1; }
  tabu=calloc((size_t)n*n,sizeof(long long));
  int nD=0, Dl[MX]; for(int a=0;a<n;a++) if(inD[a]) Dl[nD++]=a;
  double PN = getenv("PNOISE")? atof(getenv("PNOISE")) : 0.02;
  int TT = getenv("TABU")? atoi(getenv("TABU")) : 10;
  long long RESTART = getenv("RESTART")? atoll(getenv("RESTART")) : 0;  /* 0: 2000*L non-improving steps */
  if(!RESTART) RESTART=2000LL*L;
  static int bestx[MX], nb, *seqout; seqout=malloc(sizeof(int)*(L+2));
  double t0=now(); long long restarts=0, it=0, disc=0;
  while(now()-t0<secs){
    restarts++;
    memset(rcnt,0,sizeof rcnt); memset(scnt,0,sizeof scnt); NF=0; fz=-1;
    if(prop==0){ fz = (rndn(2)==0)? 0 : Dl[rndn(nD)]; rcnt[fz]++; scnt[tgt(fz,INV[fz])]++; }
    for(int a=0;a<n;a++) if(inA[a]){
      int cap = (prop==0 && a==0)? 1 : 2;
      for(int c=0;c<cap;c++){ int x=validrows[a][rndn(nvalid[a])]; cr[NF]=x; cc[NF]=a; NF++; rcnt[x]++; scnt[tgt(x,a)]++; }
    }
    cost=0; for(int a=0;a<n;a++) cost+=ex(rcnt[a])+ex(scnt[a]);
    int best=cost; long long lastimp=it;
    while(1){
      if((it&0x3FF)==0 && now()-t0>=secs) break;
      it++;
      if(cost==0){
        int comp=components();
        if(comp==1 && euler(seqout)){
          printf("FOUND %d %d %s %d",wn,wi,p,L); for(int t=0;t<L;t++) printf(" %d",seqout[t]); printf("\n");
          fprintf(stderr,"%d %d %s restarts %lld steps %lld disconnected %lld time %.2f\n",wn,wi,p,restarts,it,disc,now()-t0);
          return 0;
        }
        disc++;
        /* kick: move a few random cells to random rows */
        for(int r=0;r<3;r++){ int q=rndn(NF), a=cc[q], x=cr[q], y=validrows[a][rndn(nvalid[a])];
          rcnt[x]--; scnt[tgt(x,a)]--; rcnt[y]++; scnt[tgt(y,a)]++; cr[q]=y; }
        cost=0; for(int a=0;a<n;a++) cost+=ex(rcnt[a])+ex(scnt[a]);
        continue;
      }
      if(it-lastimp>RESTART) break;
      /* pick a cell in conflict (its row or its target over-full) */
      int q=-1;
      for(int tries=0;tries<8*NF;tries++){ int c=rndn(NF); if(rcnt[cr[c]]>2 || scnt[tgt(cr[c],cc[c])]>2){ q=c; break; } }
      if(q<0) continue;
      int a=cc[q], x=cr[q], s=tgt(x,a);
      if(rnd64()%1000000 < PN*1000000){
        int y=validrows[a][rndn(nvalid[a])]; if(y==x) continue;
        int s2=tgt(y,a);
        cost += ex(rcnt[x]-1)-ex(rcnt[x]) + ex(scnt[s]-1)-ex(scnt[s]); rcnt[x]--; scnt[s]--;
        cost += ex(rcnt[y]+1)-ex(rcnt[y]) + ex(scnt[s2]+1)-ex(scnt[s2]); rcnt[y]++; scnt[s2]++;
        cr[q]=y; tabu[x*n+a]=it+TT; continue;
      }
      int base = ex(rcnt[x]-1)-ex(rcnt[x]) + ex(scnt[s]-1)-ex(scnt[s]);
      int bd=1<<30; nb=0;
      for(int v=0;v<nvalid[a];v++){ int y=validrows[a][v]; if(y==x) continue;
        int s2=tgt(y,a);
        int d = base + ex(rcnt[y]+1)-ex(rcnt[y]) + ex(scnt[s2]+1)-ex(scnt[s2]);
        if(tabu[y*n+a]>it && cost+d>=best) continue;
        if(d<bd){ bd=d; nb=0; } if(d==bd) bestx[nb++]=y; }
      if(!nb) continue;
      int y=bestx[rndn(nb)], s2=tgt(y,a);
      rcnt[x]--; scnt[s]--; rcnt[y]++; scnt[s2]++; cr[q]=y; cost+=bd;
      tabu[x*n+a]=it+TT+rndn(TT+1);
      if(cost<best){ best=cost; lastimp=it; }
    }
    if(getenv("VERB")) fprintf(stderr,"restart %lld best %d it %lld disc %lld\n",restarts,best,it,disc);
  }
  printf("NONE %d %d %s\n",wn,wi,p);
  fprintf(stderr,"%d %d %s NONE restarts %lld steps %lld disconnected %lld\n",wn,wi,p,restarts,it,disc);
  return 1;
}
