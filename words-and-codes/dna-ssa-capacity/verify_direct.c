/* Independent direct check (written separately from the search and from verify_exact.py).
   Reads a set S of 4-mers. Checks:
   (1) S has 120 distinct words, none equal to its reverse complement, never both w and rc(w).
   (2) EXHAUSTIVELY: every word of length L (default 13) spelled by a walk in the de Bruijn graph of S
       (i.e. every word all of whose 4-mers lie in S) satisfies the 4-SSA definition directly:
       no positions i, j with |i-j| >= 4 and factor(j) = reverse complement of factor(i).
   (3) prints the number of such words for each length up to L (exact counts, 64-bit). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int inS[256]; static int L; static long long cnt[64]; static long long bad=0; static char wbuf[64];
static int code(char c){return c=='A'?0:c=='C'?1:c=='G'?2:c=='T'?3:-1;}
static char comp(char c){return c=='A'?'T':c=='T'?'A':c=='C'?'G':'C';}
static int ssa_ok(const char*s,int n){
  for(int i=0;i+4<=n;i++)for(int j=0;j+4<=n;j++){ if(abs(i-j)<4)continue;
    int eq=1; for(int k=0;k<4;k++) if(s[j+k]!=comp(s[i+3-k])){eq=0;break;} if(eq)return 0;}
  return 1;}
static void rec(int n){ cnt[n]++; if(n==L){ if(!ssa_ok(wbuf,n))bad++; return; }
  for(int c=0;c<4;c++){ wbuf[n]="ACGT"[c];
    if(n>=3){int w=0;for(int k=n-3;k<=n;k++)w=w*4+code(wbuf[k]); if(!inS[w])continue;}
    rec(n+1);} }
int main(int argc,char**argv){
  FILE*f=fopen(argv[1],"r"); L=argc>2?atoi(argv[2]):13; char s[32]; int nS=0;
  while(fscanf(f,"%31s",s)==1){ if(strlen(s)!=4){puts("bad length");return 1;}
    int w=0;for(int k=0;k<4;k++){int c=code(s[k]);if(c<0){puts("bad letter");return 1;}w=w*4+c;}
    if(inS[w]){puts("duplicate");return 1;} inS[w]=1; nS++; }
  int okset=(nS==120);
  for(int w=0;w<256;w++){ char a[5],r[5]; for(int k=0;k<4;k++)a[k]="ACGT"[(w>>(2*(3-k)))&3]; for(int k=0;k<4;k++)r[k]=comp(a[3-k]);
    int rw=0;for(int k=0;k<4;k++)rw=rw*4+code(r[k]);
    if(rw==w&&inS[w])okset=0; if(rw!=w&&inS[w]&&inS[rw])okset=0; if(rw!=w&&!inS[w]&&!inS[rw])okset=0; }
  printf("set valid (120 words, one per RC pair, no self-RC): %s\n",okset?"yes":"NO");
  rec(0);
  for(int n=4;n<=L;n++) printf("n=%d words=%lld ratio=%.5f\n",n,cnt[n],(double)cnt[n]/cnt[n-1]);
  printf("words of length %d checked exhaustively: %lld, violating 4-SSA: %lld\n",L,cnt[L],bad);
  return (okset&&bad==0)?0:1; }
