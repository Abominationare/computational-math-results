// Tabu local search for r-colourings of [0,n) with no monochromatic 3-AP.
// usage: tabu r n_start n_max seconds seed [initfile]
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#define MAXN 16384
#define MAXR 32
static int n, r;
static unsigned char c[MAXN];
static int cnt[MAXN][MAXR];      // cnt[i][k]: #APs through i whose other two are colour k
static long long tabu_until[MAXN][MAXR];
static int conf[MAXN], confpos[MAXN], nconf; // positions with cnt[i][c[i]]>0
static long long viol; // sum_i cnt[i][c[i]] = 3*#mono APs
static unsigned long long rs;
static inline unsigned long long rnd(){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static double now(){ struct timespec t; clock_gettime(CLOCK_MONOTONIC,&t); return t.tv_sec+1e-9*t.tv_nsec; }
static void confupd(int i){ int bad = cnt[i][c[i]]>0;
  if(bad && confpos[i]<0){ confpos[i]=nconf; conf[nconf++]=i; }
  else if(!bad && confpos[i]>=0){ int p=confpos[i]; int last=conf[--nconf]; conf[p]=last; confpos[last]=p; confpos[i]=-1; } }
// iterate partners: APs containing i as (i,j,l) with j,l the other two
#define FOR_PAIRS(i, ...) { int _i=(i); \
  for(int d=1; _i+2*d<n; d++){ int j=_i+d,l=_i+2*d; __VA_ARGS__ } \
  for(int d=1; _i-2*d>=0; d++){ int j=_i-d,l=_i-2*d; __VA_ARGS__ } \
  for(int d=1; _i-d>=0 && _i+d<n; d++){ int j=_i-d,l=_i+d; __VA_ARGS__ } }
static void recompute(){ memset(cnt,0,sizeof(cnt)); viol=0; nconf=0; for(int i=0;i<n;i++) confpos[i]=-1;
  for(int i=0;i<n;i++){ FOR_PAIRS(i, if(c[j]==c[l]) cnt[i][c[j]]++; ) }
  for(int i=0;i<n;i++){ viol+=cnt[i][c[i]]; confupd(i);} }
static void setcol(int i,int b){ int a=c[i]; if(a==b) return;
  FOR_PAIRS(i, {
    if(c[l]==a){ cnt[j][a]--; if(c[j]==a) viol--; }
    if(c[l]==b){ cnt[j][b]++; if(c[j]==b) viol++; }
    if(c[j]==a){ cnt[l][a]--; if(c[l]==a) viol--; }
    if(c[j]==b){ cnt[l][b]++; if(c[l]==b) viol++; }
    confupd(j); confupd(l); })
  viol += cnt[i][b]-cnt[i][a]; c[i]=b; confupd(i); }
int main(int argc,char**argv){
  if(argc<6){fprintf(stderr,"usage\n");return 1;}
  r=atoi(argv[1]); int n0=atoi(argv[2]); int nmax=atoi(argv[3]); double secs=atof(argv[4]); rs=strtoull(argv[5],0,10)*2654435761ULL+12345;
  for(int i=0;i<20;i++) rnd();
  n=n0; for(int i=0;i<MAXN;i++) c[i]=rnd()%r;
  if(argc>6){ FILE*f=fopen(argv[6],"r"); int k=0,ch; while((ch=fgetc(f))!=EOF && k<MAXN){ if(ch>='a'&&ch<'a'+MAXR) c[k++]=ch-'a'; } fclose(f); fprintf(stderr,"loaded %d\n",k); }
  recompute();
  double t0=now(); long long it=0, lastimp=0; long long best=viol; int bestn=0;
  char fn[64];
  while(now()-t0<secs){
    if(viol==0){
      // save solution
      sprintf(fn,"sol_r%d_n%d.txt",r,n); FILE*f=fopen(fn,"w"); for(int i=0;i<n;i++) fputc('a'+c[i],f); fputc('\n',f); fclose(f);
      if(n>bestn){ bestn=n; fprintf(stderr,"[%.1fs] r=%d solved n=%d it=%lld\n",now()-t0,r,n,it); }
      if(n>=nmax) break;
      // extend
      c[n]=rnd()%r; n++; recompute(); best=viol; lastimp=it; memset(tabu_until,0,sizeof(tabu_until));
      continue;
    }
    it++;
    int i0=conf[rnd()%nconf];
    // find a mono AP through i0 (random start)
    int cand[3]; int found=0; int col=c[i0];
    int start = rnd()%3;
    for(int pass=0; pass<3 && !found; pass++){ int type=(start+pass)%3;
      if(type==0){ for(int d=1;i0+2*d<n;d++) if(c[i0+d]==col&&c[i0+2*d]==col){cand[0]=i0;cand[1]=i0+d;cand[2]=i0+2*d;found=1;break;} }
      else if(type==1){ for(int d=1;i0-2*d>=0;d++) if(c[i0-d]==col&&c[i0-2*d]==col){cand[0]=i0;cand[1]=i0-d;cand[2]=i0-2*d;found=1;break;} }
      else { for(int d=1;i0-d>=0&&i0+d<n;d++) if(c[i0-d]==col&&c[i0+d]==col){cand[0]=i0;cand[1]=i0-d;cand[2]=i0+d;found=1;break;} } }
    if(!found){ confupd(i0); continue; }
    int bi=-1,bk=-1; long long bd=1LL<<60; int nt=0;
    if(rnd()%100<2){ bi=cand[rnd()%3]; do bk=rnd()%r; while(bk==c[bi]); }
    else for(int a=0;a<3;a++){ int i=cand[a];
      for(int k=0;k<r;k++){ if(k==c[i]) continue; long long d=(long long)cnt[i][k]-cnt[i][c[i]];
        int tabu = tabu_until[i][k]>it; if(tabu && !(viol+3*d<best)) continue;
        if(d<bd || (d==bd && (rnd()%(++nt))==0)){ if(d<bd) nt=1; bd=d; bi=i; bk=k; } } }
    if(bi<0){ bi=cand[rnd()%3]; do bk=rnd()%r; while(bk==c[bi]); }
    int a=c[bi]; setcol(bi,bk); tabu_until[bi][a]=it+2+rnd()%(7+ (int)(nconf/4));
    if(viol<best){best=viol; lastimp=it;}
    if(it-lastimp>2000000){ // perturb
      for(int t=0;t<n/50+1;t++){ int p=rnd()%n; setcol(p,rnd()%r);} best=viol; lastimp=it; }
  }
  fprintf(stderr,"r=%d end n=%d viol=%lld best_solved=%d it=%lld\n",r,n,viol,bestn,it);
  return 0; }
