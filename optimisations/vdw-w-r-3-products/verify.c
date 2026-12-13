// independent brute-force check: counts monochromatic x,x+d,x+2d; reads letters a.. (other chars ignored)
#include <stdio.h>
#include <stdlib.h>
int main(int c,char**v){FILE*f=fopen(v[1],"r");static char s[200000];int n=0,ch,mx=0;
while((ch=fgetc(f))!=EOF) if(ch>='a'&&ch<='z'){s[n++]=ch; if(ch-'a'+1>mx) mx=ch-'a'+1;}
long long bad=0,chk=0; for(int x=0;x<n;x++) for(int d=1;x+2*d<n;d++){chk++; if(s[x]==s[x+d]&&s[x]==s[x+2*d]) bad++;}
printf("n=%d colours=%d checked=%lld mono=%lld\n",n,mx,chk,bad); return bad!=0;}
