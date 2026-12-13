#include <stdio.h>
#include <string.h>
static char s[100000];
int main(int c,char**v){ FILE*f=fopen(v[1],"r"); int n=fread(s,1,sizeof s,f); while(n>0&&(s[n-1]=='\n'||s[n-1]=='\r')) n--; long long chk=0,bad=0;
 for(int a=0;a<n;a++) for(int b=a+1;2*b-a<n;b++){ chk++; if(s[a]==s[b]&&s[b]==s[2*b-a]) bad++; }
 printf("n=%d checked=%lld mono=%lld\n",n,chk,bad); return bad!=0; }
