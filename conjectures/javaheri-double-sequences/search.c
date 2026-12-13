/* Randomized DFS with restarts for double sequences in a finite group.
   Usage: search tables.txt n id prop seconds seed
   prop: DS  g0=1, g in P2(G), (g0, linear quotients g_{t-1}^{-1}g_t) in P2(G)
         DR  cyclic, g in P2(G\1), cyclic quotients in P2(G\1)
         DH  cyclic, g in P2(G),   cyclic products g_{t-1}g_t in P2(G)
         DSH cyclic, g in P2(G\1), cyclic products in P2(G\1)   (doubly #-harmonious)
   Prints "FOUND e0 e1 ..." (0-based element indices) or "NONE". */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#define MX 260
static int CAP=2, dsq=0;
static int n, T[MX][MX], INV[MX], L, prop, inA[MX];
static int seq[2*MX], ce[MX], cd[MX];
static unsigned long long rs;
static unsigned rnd(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return (unsigned)(rs>>11); }
static long long nodes, lim;
static int op(int x,int y){ return (prop==0||prop==1)? T[INV[x]][y] : T[x][y]; }
static int cyc;
static int dfs(int t){
  if (t==L){
    if(!cyc) return 1;
    int d=op(seq[L-1],seq[0]);
    return inA[d] && cd[d]<CAP;  /* counts then total exactly 2 each by pigeonhole */
  }
  if(++nodes>lim) return 0;
  int x=seq[t-1], cand[MX], k=0;
  for(int y=0;y<n;y++) if(inA[y]&&ce[y]<CAP){ int d=op(x,y); if(inA[d]&&cd[d]<CAP) cand[k++]=y; }
  for(int i=k-1;i>0;i--){ int j=rnd()%(i+1); int tmp=cand[i]; cand[i]=cand[j]; cand[j]=tmp; }
  for(int i=0;i<k;i++){
    int y=cand[i], d=op(x,y);
    ce[y]++; cd[d]++; seq[t]=y;
    if(dfs(t+1)) return 1;
    ce[y]--; cd[d]--;
    if(nodes>lim) return 0;
  }
  return 0;
}
int main(int argc,char**argv){
  FILE*f=fopen(argv[1],"r"); int wn=atoi(argv[2]), wi=atoi(argv[3]);
  const char*p=argv[4]; double secs=atof(argv[5]); rs=strtoull(argv[6],0,10)*2654435761ULL+88172645463325252ULL;
  /* DSQ: find a sequencing (every element and quotient once) and print the DS sequence
     (a_1..a_n, a_n a_1, ..., a_n a_n) of length 2n built from it */
  if(!strcmp(p,"DSQ")){ dsq=1; CAP=1; p="DS"; }
  prop = !strcmp(p,"DS")?0: !strcmp(p,"DR")?1: !strcmp(p,"DH")?2:3;
  char tag[8]; int gn,gi,id,ninv; char ab[16],hp[16],sd[256];
  for(;;){
    if(fscanf(f,"%s %d %d %d %d %s %s %s",tag,&gn,&gi,&id,&ninv,ab,hp,sd)!=8){ fprintf(stderr,"group not found\n"); return 2; }
    for(int a=0;a<gn;a++) for(int b=0;b<gn;b++) fscanf(f,"%d",&T[a][b]);
    if(gn==wn&&gi==wi) break;
  }
  n=wn; for(int a=0;a<n;a++) for(int b=0;b<n;b++) if(T[a][b]==0) INV[a]=b;
  for(int a=0;a<n;a++) inA[a] = (prop==0||prop==2) ? 1 : (a!=0);
  int k=0; for(int a=0;a<n;a++) k+=inA[a]; L=CAP*k; cyc=(prop!=0);
  clock_t c0=clock(); long long restarts=0; lim=(getenv("LIMF")?atoll(getenv("LIMF")):200LL)*L;
  while((double)(clock()-c0)/CLOCKS_PER_SEC < secs){
    memset(ce,0,sizeof ce); memset(cd,0,sizeof cd); nodes=0; restarts++;
    if(prop==0){ seq[0]=0; ce[0]=1; cd[0]=1; }
    else { int s; do s=rnd()%n; while(!inA[s]); seq[0]=s; ce[s]=1; }
    if(dfs(1)){
      if(dsq){
        printf("FOUND %d %d DS %d",wn,wi,2*L); for(int t=0;t<L;t++) printf(" %d",seq[t]);
        for(int t=0;t<L;t++) printf(" %d",T[seq[L-1]][seq[t]]); printf("\n");
      } else {
        printf("FOUND %d %d %s %d",wn,wi,p,L); for(int t=0;t<L;t++) printf(" %d",seq[t]); printf("\n");
      }
      fprintf(stderr,"restarts %lld\n",restarts); return 0;
    }
  }
  printf("NONE %d %d %s\n",wn,wi,p); return 1;
}
