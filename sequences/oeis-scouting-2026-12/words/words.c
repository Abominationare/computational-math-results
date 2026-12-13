// count words over k letters, length n, avoiding factors x s(x) with |x|>=m.
// s: 0=identity (squares), 1=reverse, 2=shift(+1 mod k), 3=reverse+shift
#include <stdio.h>
#include <stdlib.h>
int k,m,s,nmax; int w[256]; unsigned long long cnt[256];
static int bad(int len){ // check suffixes ending at len-1
  for(int L=m;2*L<=len;L++){
    int st=len-2*L, ok=1;
    for(int i=0;i<L&&ok;i++){
      int xi = (s==1||s==3)? w[st+L-1-i] : w[st+i];
      if(s>=2) xi=(xi+1)%k;
      if(w[st+L+i]!=xi) ok=0;
    }
    if(ok) return 1;
  }
  return 0;
}
static void dfs(int len){
  cnt[len]++; if(len==nmax) return;
  for(int c=0;c<k;c++){ w[len]=c; if(!bad(len+1)) dfs(len+1); }
}
int main(int argc,char**argv){k=atoi(argv[1]);m=atoi(argv[2]);s=atoi(argv[3]);nmax=atoi(argv[4]);
  dfs(0); for(int n=0;n<=nmax;n++) printf("%llu ",cnt[n]); printf("\n");}
