// Blow-ups of base graph: part i -> clique (c=1) or independent set (c=0) of size s_i. Exact-structure spectra via equitable partition.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
extern void dsyev_(char*,char*,int*,double*,int*,double*,double*,int*,int*);
static int k; static int b[8][8]; static int dist[8][8];
static int NS; static double SZ[32];
static double minS[4]={1e9,1e9,1e9,1e9}; static char mdesc[4][256]; static long cnt=0,viol=0;
static void eigsym(int N,double*M,double*w){char jz='N',up='U';int lw=256,info;double work[256];dsyev_(&jz,&up,&N,M,&N,w,work,&lw,&info);}
static int cmpd(const void*a,const void*b){double x=*(double*)a,y=*(double*)b;return x<y?1:x>y?-1:0;}
static void eval(const char*g6,int*c,double*s){
  double d[8]; for(int i=0;i<k;i++){d[i]=c[i]*(s[i]-1); for(int j=0;j<k;j++) if(b[i][j]) d[i]+=s[j];}
  for(int i=0;i<k;i++) if(d[i]<=0) return; // disconnected (single isolated vertex part)
  // symmetrized quotient: A_q sym = sqrt(s_i s_j) b_ij, diag c_i(s_i-1)
  double Aq[64],Lq[64],wa[8],wl[8];
  for(int i=0;i<k;i++)for(int j=0;j<k;j++){ double v=(i==j)?c[i]*(s[i]-1):(b[i][j]?sqrt(s[i]*s[j]):0); Aq[i*k+j]=v; Lq[i*k+j]=(i==j?d[i]:0)-v; }
  eigsym(k,Aq,wa); eigsym(k,Lq,wl);
  // collect eigenvalues with multiplicities (only need top few and rank)
  double ea[24],el[24]; int na=0,nl=0; long rk=0;
  for(int i=0;i<k;i++){ ea[na++]=wa[i]; el[nl++]=wl[i]; if(fabs(wa[i])>1e-9) rk++; }
  for(int i=0;i<k;i++) if(s[i]>1){ double va=-c[i], vl=d[i]+c[i]; ea[na++]=va; el[nl++]=vl; if(c[i]) rk+=(long)(s[i]-1); if(s[i]>2){ea[na++]=va; el[nl++]=vl;} }
  qsort(ea,na,sizeof(double),cmpd); qsort(el,nl,sizeof(double),cmpd);
  double l2=ea[1], mu1=el[0], mu2=el[1];
  double R=0; for(int i=0;i<k;i++){ if(c[i]) R+= s[i]*(s[i]-1)/2.0/d[i]; for(int j=i+1;j<k;j++) if(b[i][j]) R+= s[i]*s[j]/sqrt(d[i]*d[j]); }
  int rad=1<<30; for(int i=0;i<k;i++){ int e=0; for(int j=0;j<k;j++) if(j!=i && dist[i][j]>e) e=dist[i][j]; if(s[i]>1){int w=c[i]?1:2; if(w>e)e=w;} if(e<rad)rad=e; }
  double nt=0; for(int i=0;i<k;i++) nt+=s[i]; if(nt<2) return;
  double sl[4]={mu2*mu2-4*l2-1, mu1*mu1-4*l2-8, R-1.5*sqrt((double)rk)-1+1.5*sqrt(2.0), R-rad-sqrt(2.0)+1.5};
  cnt++;
  for(int q=0;q<4;q++){ if(sl[q]<minS[q]){ minS[q]=sl[q]; char*p=mdesc[q]; p+=sprintf(p,"%s c=",g6); for(int i=0;i<k;i++)p+=sprintf(p,"%d",c[i]); p+=sprintf(p," s="); for(int i=0;i<k;i++)p+=sprintf(p,"%g,",s[i]); }
    if(sl[q]<-1e-9){ viol++; if(viol<50){printf("VIOL %d %s c=",q,g6); for(int i=0;i<k;i++)printf("%d",c[i]); printf(" s="); for(int i=0;i<k;i++)printf("%g,",s[i]); printf(" slack=%.10g\n",sl[q]);} } }
}
static int c[8]; static double s[8];
static void rec_s(const char*g6,int i){ if(i==k){eval(g6,c,s);return;} for(int t=0;t<NS;t++){s[i]=SZ[t]; rec_s(g6,i+1);} }
int main(int argc,char**argv){
  NS=argc-1; for(int i=0;i<NS;i++) SZ[i]=atof(argv[i+1]);
  char line[256];
  while(fgets(line,256,stdin)){ line[strcspn(line,"\r\n")]=0; const unsigned char*p=(const unsigned char*)line; k=*p++-63; memset(b,0,sizeof b);
    int kk=6,x=0; for(int j=1;j<k;j++)for(int i=0;i<j;i++){ if(kk==6){x=*p++-63;kk=0;} if((x>>(5-kk))&1) b[i][j]=b[j][i]=1; kk++; }
    for(int i=0;i<k;i++)for(int j=0;j<k;j++) dist[i][j]=(i==j)?0:(b[i][j]?1:99);
    for(int m=0;m<k;m++)for(int i=0;i<k;i++)for(int j=0;j<k;j++) if(dist[i][m]+dist[m][j]<dist[i][j]) dist[i][j]=dist[i][m]+dist[m][j];
    for(int t=0;t<(1<<k);t++){ for(int i=0;i<k;i++)c[i]=(t>>i)&1; rec_s(line,0);} }
  printf("configs=%ld viol=%ld\n",cnt,viol);
  const char*nm[4]={"6ii","6iii","6ivb","7"};
  for(int q=0;q<4;q++) printf("MIN %s %.10g %s\n",nm[q],minS[q],mdesc[q]);
}
