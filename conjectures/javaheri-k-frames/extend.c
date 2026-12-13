/* extend.c - try to lift a k-frame (length L=2^(k+2) in (Z2)^k) to a (k+1)-frame
   by the doubling + F2-linear-system method described in Javaheri, arXiv:2208.14334 v5, Sec. 4.4.
   usage: extend k infile outfile seed maxtrials
   Input file: L integers. Output: 2L integers (elements of (Z2)^(k+1) as ints, new bit = bit k). */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
static uint64_t rs;
static uint64_t rnd(void){ rs^=rs<<13; rs^=rs>>7; rs^=rs<<17; return rs; }
static int K,L,M;            /* M = 2L = new length */
static int *z,*w,*eps;
static int W;                /* words per row (n vars + 1 rhs) */
static uint64_t *A; static int nrows;
static void addeq(int *v,int nv){ uint64_t *r=A+(size_t)nrows*W; memset(r,0,8*W);
  for(int i=0;i<nv;i++) r[v[i]>>6]^=1ULL<<(v[i]&63);
  r[M>>6]^=1ULL<<(M&63); nrows++; }
static int frame_ok(int *x,int len,int k){ /* direct check of F1-F4 */
  int E=1<<k,N=len/2; int *c=calloc(E,sizeof(int)); int ok=1;
  for(int t=0;t<2&&ok;t++){ memset(c,0,E*sizeof(int));
    for(int i=0;i<len;i++){int r=i&3; if((t==0)==(r==0||r==3)) c[x[i]]++;}
    for(int v=0;v<E;v++) if(c[v]!=2) ok=0; }
  for(int par=0;par<2&&ok;par++){ memset(c,0,E*sizeof(int));
    for(int q=par;q<N;q+=2) c[x[2*q]^x[2*q+1]]++;
    for(int v=0;v<E;v++) if(c[v]!=1) ok=0; }
  if(ok){ memset(c,0,E*sizeof(int));
    for(int q=0;q<N;q++) c[x[(2*q-1+len)%len]^x[2*q]]++;
    for(int v=0;v<E;v++) if(c[v]!=2) ok=0; }
  free(c); return ok; }
/* random automorphism of (Z2)^k: random invertible matrix as images of basis */
static int rank_ins(int *basis,int v,int k){ for(int b=k-1;b>=0;b--) if(v>>b&1){ if(!basis[b]){basis[b]=v;return 1;} v^=basis[b]; } return 0; }
static void rand_aut(int *img,int k){ int basis[32]; for(;;){ memset(basis,0,sizeof basis); int ok=1;
  for(int i=0;i<k;i++){ img[i]=rnd()&((1<<k)-1); if(!rank_ins(basis,img[i],k)){ok=0;break;} } if(ok) return; } }
static int apply(int *img,int v,int k){ int r=0; for(int i=0;i<k;i++) if(v>>i&1) r^=img[i]; return r; }
/* group positions by value, pair randomly, emit equations sum(vars of a) + sum(vars of b) = 1 */
static int *bucket,*bcnt;
static void pair_groups(int ngroups,int per,int (*key)(int),int nitems,int nv,void (*vars)(int,int*)){
  memset(bcnt,0,ngroups*sizeof(int));
  for(int it=0;it<nitems;it++){ int g=key(it); if(g<0) continue; bucket[g*per+bcnt[g]++]=it; }
  for(int g=0;g<ngroups;g++){ int *b=bucket+g*per; if(bcnt[g]!=per){fprintf(stderr,"bucket %d has %d\n",g,bcnt[g]);exit(1);}
    for(int i=per-1;i>0;i--){int j=rnd()%(i+1);int t=b[i];b[i]=b[j];b[j]=t;}
    for(int i=0;i<per;i+=2){ int v[8]; vars(b[i],v); vars(b[i+1],v+nv); addeq(v,2*nv); } } }
static int keyI(int p){ int r=p&3; return (r==0||r==3)?w[p]:-1; }
static int keyII(int p){ int r=p&3; return (r==1||r==2)?w[p]:-1; }
static void vpos(int p,int *v){ v[0]=p; }
static int keyF3e(int q){ return (q&1)?-1:(w[2*q]^w[2*q+1]); }
static int keyF3o(int q){ return (q&1)?(w[2*q]^w[2*q+1]):-1; }
static void vblk(int q,int *v){ v[0]=2*q; v[1]=2*q+1; }
static int keyJ(int q){ return w[(2*q-1+M)%M]^w[2*q]; }
static void vjun(int q,int *v){ v[0]=(2*q-1+M)%M; v[1]=2*q; }
static int solve(void){ /* Gaussian elimination; returns 1 and fills eps if consistent */
  int n=M,r=0; int *piv=malloc(n*sizeof(int));
  for(int c=0;c<n&&r<nrows;c++){ int p=-1; for(int i=r;i<nrows;i++) if(A[(size_t)i*W+(c>>6)]>>(c&63)&1){p=i;break;}
    piv[c]=-1; if(p<0) continue;
    if(p!=r) for(int x=0;x<W;x++){uint64_t t=A[(size_t)p*W+x];A[(size_t)p*W+x]=A[(size_t)r*W+x];A[(size_t)r*W+x]=t;}
    uint64_t *R=A+(size_t)r*W;
    for(int i=0;i<nrows;i++) if(i!=r && (A[(size_t)i*W+(c>>6)]>>(c&63)&1)){ uint64_t *S=A+(size_t)i*W; for(int x=c>>6;x<W;x++) S[x]^=R[x]; }
    piv[c]=r; r++; }
  for(int i=r;i<nrows;i++) if(A[(size_t)i*W+(M>>6)]>>(M&63)&1){ free(piv); return 0; }
  /* free vars random, back-substitute (matrix is reduced, so each pivot row has only free vars besides pivot) */
  for(int c=0;c<n;c++) eps[c]=-1;
  /* locate pivot columns */
  int *isp=calloc(n,sizeof(int)); int *rowof=malloc(n*sizeof(int));
  for(int i=0;i<r;i++){ uint64_t *R=A+(size_t)i*W; int c; for(c=0;c<n;c++) if(R[c>>6]>>(c&63)&1) break; isp[c]=1; rowof[c]=i; }
  for(int c=0;c<n;c++) if(!isp[c]) eps[c]=rnd()&1;
  for(int c=0;c<n;c++) if(isp[c]){ uint64_t *R=A+(size_t)rowof[c]*W; int v=(R[M>>6]>>(M&63))&1;
      for(int d=0;d<n;d++) if(d!=c && !isp[d] && (R[d>>6]>>(d&63)&1)) v^=eps[d];
      eps[c]=v; }
  free(piv); free(isp); free(rowof); return 1; }
int main(int argc,char**argv){
  if(argc<6){fprintf(stderr,"usage\n");return 1;}
  K=atoi(argv[1]); L=1<<(K+2); M=2*L; rs=strtoull(argv[4],0,10)*0x9E3779B97F4A7C15ULL+1; long maxt=atol(argv[5]);
  z=malloc(L*sizeof(int)); w=malloc(M*sizeof(int)); eps=malloc(M*sizeof(int));
  FILE*f=fopen(argv[2],"r"); for(int i=0;i<L;i++) if(fscanf(f,"%d",&z[i])!=1){fprintf(stderr,"short input\n");return 1;} fclose(f);
  if(!frame_ok(z,L,K)){fprintf(stderr,"input is not a %d-frame\n",K);return 1;}
  W=(M+1+63)/64; A=malloc((size_t)8*W*(M+8)); bucket=malloc(sizeof(int)*4*(1<<K)); bcnt=malloc(sizeof(int)*(1<<K));
  int img[32]; int *out=malloc(M*sizeof(int));
  for(long t=0;t<maxt;t++){
    int s=rnd()%(L/4); int useA = t>=200; /* first plain paper construction, then random automorphisms */
    for(int i=0;i<K;i++) img[i]=1<<i;
    if(useA) rand_aut(img,K);
    int c=z[0]^apply(img,z[(4*s)%L],K);
    for(int i=0;i<L;i++){ w[i]=z[i]; w[L+i]=apply(img,z[(i+4*s)%L],K)^c; }
    nrows=0;
    pair_groups(1<<K,4,keyI,M,1,vpos);
    pair_groups(1<<K,4,keyII,M,1,vpos);
    pair_groups(1<<K,2,keyF3e,L,2,vblk);
    pair_groups(1<<K,2,keyF3o,L,2,vblk);
    pair_groups(1<<K,4,keyJ,L,2,vjun);
    if(solve()){
      for(int i=0;i<M;i++) out[i]=w[i]|(eps[i]<<K);
      if(!frame_ok(out,M,K+1)){fprintf(stderr,"BUG: solution fails check\n");continue;}
      FILE*g=fopen(argv[3],"w"); for(int i=0;i<M;i++) fprintf(g,"%d%c",out[i],i==M-1?'\n':' '); fclose(g);
      printf("k=%d: found %d-frame at trial %ld (s=%d, aut=%d)\n",K,K+1,t,s,useA); return 0; }
  }
  printf("k=%d: no lift in %ld trials\n",K,maxt); return 2; }
