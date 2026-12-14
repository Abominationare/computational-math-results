// Independent checker for Erdos #848 certificates (loop reading: a^2+1 must be non-squarefree).
// Builds a full bitmap of non-squarefree integers up to M*M+1 by striding p^2 (no modular inverses),
// then checks: (1) vertex list, (2) the 7 mod 25 class is a valid set, (3) for every vertex v the
// colouring-tree certificate proves: earlier neighbours of v have no clique of size c7(v).
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
typedef unsigned long long u64;
static u64 *nsf; static long LIM, M;
static inline int nonsqf(long x){ return (nsf[x>>6]>>(x&63))&1; }
static int *cert; static size_t cpos, clen;
static long *val; static int n; static long nodes=0;
static int fail(const char*m,long v){ fprintf(stderr,"CERT FAIL: %s (v=%ld)\n",m,v); exit(2); }
static inline int adj(int i,int j){ return i!=j && nonsqf(val[i]*val[j]+1); }
static int rd(){ if(cpos>=clen) fail("truncated",-1); return cert[cpos++]; }
// P given as sorted list of indices. mark: scratch array (0/1) sized n
static char *inP; static int *stamp; static int stampc=0;
static void node(int *P,int np,int need,long v){
  nodes++;
  if(need<=0) fail("need<=0",v);
  // mark membership
  for(int t=0;t<np;t++) inP[P[t]]=1;
  int covered=0; int k=rd(); if(k<0 || k>need-1) fail("too many classes",v);
  char *seen = calloc(n,1);
  for(int c=0;c<k;c++){ int s=rd(); int *cls=cert+cpos; if(s<0||cpos+s>clen) fail("bad class size",v); cpos+=s;
    for(int a=0;a<s;a++){ int x=cls[a]; if(x<0||x>=n||!inP[x]) fail("class member not in P",v); if(seen[x]) fail("dup",v); seen[x]=1; covered++;
      for(int b=0;b<a;b++) if(adj(x,cls[b])) fail("class not independent",v); } }
  int nb=rd(); if(nb<0) fail("nb",v);
  int *br=malloc(sizeof(int)*(nb+1));
  // branch vertices are interleaved with child certs: read lazily
    // Pc = P minus processed branch vertices
  char *removed=calloc(n,1);
  for(int t=0;t<np;t++) inP[P[t]]=0;
  for(int b=0;b<nb;b++){
    int x=rd(); int okP=0; for(int t=0;t<np;t++) if(P[t]==x){okP=1;break;}
    if(!okP) fail("branch not in P",v); if(seen[x]) fail("branch dup/in class",v); seen[x]=1; covered++;
    removed[x]=1;
    int *C=malloc(sizeof(int)*(np+1)); int nc=0;
    for(int t=0;t<np;t++){ int y=P[t]; if(!removed[y] && adj(x,y)) C[nc++]=y; }
    node(C,nc,need-1,v); free(C);
  }
  if(covered!=np) fail("P not covered",v);
  free(removed); free(br); free(seen);
}
int main(int argc,char**argv){
  FILE*f=fopen(argv[1],"rb"); int hdr[2]; fread(hdr,4,2,f); M=hdr[0]; int ncert=hdr[1];
  LIM=M*M+2; size_t W=(LIM>>6)+1; nsf=calloc(W,8);
  // sieve: non-squarefree marks, stride p^2, p prime up to sqrt(LIM)
  long R=1; while((R+1)*(R+1)<=LIM) R++;
  char*comp=calloc(R+2,1);
  for(long p=2;p<=R;p++){ if(comp[p]) continue; for(long j=p*p;j<=R;j+=p) comp[j]=1; }
  #pragma omp parallel for schedule(dynamic,1)
  for(long p=2;p<=R;p++){ if(comp[p]) continue; long q=p*p; for(long x=q;x<LIM;x+=q) __atomic_fetch_or(&nsf[x>>6],1ULL<<(x&63),__ATOMIC_RELAXED); }
  fprintf(stderr,"sieve done to %ld\n",LIM);
  val=malloc(sizeof(long)*(M+1)); n=0; for(long a=1;a<=M;a++) if(nonsqf(a*a+1)) val[n++]=a;
  if(n!=ncert) fail("vertex count mismatch",n);
  inP=calloc(n,1); stamp=calloc(n,sizeof(int));
  // read whole rest of file
  long pos0=ftell(f); fseek(f,0,SEEK_END); long sz=ftell(f)-pos0; fseek(f,pos0,SEEK_SET);
  cert=malloc(sz); clen=fread(cert,4,sz/4,f); cpos=0;
  // witness: 7 mod 25 class
  int cls=0; for(int i=0;i<n;i++) if(val[i]%25==7){ cls++; for(int j=0;j<i;j++) if(val[j]%25==7 && !adj(i,j)) fail("7mod25 not valid",val[i]); }
  for(long a=7;a<=M;a+=25) if(!nonsqf(a*a+1)) fail("7mod25 loop",a);
  int *P=malloc(sizeof(int)*n);
  for(int i=0;i<n;i++){
    int vv=rd(), len=rd(); if(vv!=val[i]) fail("vertex mismatch",vv); size_t end=cpos+len;
    int np=0; for(int j=0;j<i;j++) if(adj(i,j)) P[np++]=j;
    long need = val[i]<7?0:(val[i]-7)/25+1;
    node(P,np,(int)need,val[i]);
    if(cpos!=end) fail("cert length mismatch",val[i]);
  }
  printf("VERIFIED M=%ld: vertices=%d, 7mod25 class (size %d) valid, every vertex certified, cert nodes=%ld\n",M,n,cls,nodes);
  printf("=> for every N<=%ld, max |A| = #{n<=N : n==7 mod 25}\n",M);
  return 0;
}
