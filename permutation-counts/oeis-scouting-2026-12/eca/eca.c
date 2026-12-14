// ECA on cycle C_n: for each rule, count periodic points, number of cycles, Garden-of-Eden states.
// Method A: functional-graph walk with colouring.
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
static uint32_t step(uint32_t x,int n,int rule){
  uint32_t y=0,mask=(n==32)?0xffffffffu:((1u<<n)-1);
  for(int i=0;i<n;i++){
    int l=(x>>((i+1)%n))&1, c=(x>>i)&1, r=(x>>((i+n-1)%n))&1;
    if((rule>>((l<<2)|(c<<1)|r))&1) y|=1u<<i;
  }
  return y&mask;
}
int main(int argc,char**argv){
  int rule=atoi(argv[1]), nmax=atoi(argv[2]);
  for(int n=1;n<=nmax;n++){
    uint32_t N=1u<<n; uint32_t *f=malloc(4*N); uint8_t *st=calloc(N,1); uint8_t *hasp=calloc(N,1);
    for(uint32_t x=0;x<N;x++){f[x]=step(x,n,rule);hasp[f[x]]=1;}
    uint64_t per=0,cyc=0,goe=0;
    for(uint32_t x=0;x<N;x++) if(!hasp[x]) goe++;
    uint32_t *stk=malloc(4*N);
    for(uint32_t s=0;s<N;s++){ if(st[s]) continue;
      uint32_t k=0,x=s; while(!st[x]){st[x]=1;stk[k++]=x;x=f[x];}
      if(st[x]==1){ // new cycle found at x
        cyc++; uint32_t y=x; do{per++; y=f[y];}while(y!=x);
      }
      for(uint32_t i=0;i<k;i++) st[stk[i]]=2;
    }
    printf("%d %d %llu %llu %llu\n",rule,n,(unsigned long long)per,(unsigned long long)cyc,(unsigned long long)goe);
    fflush(stdout); free(f);free(st);free(hasp);free(stk);
  }
}
