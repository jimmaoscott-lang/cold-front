// moonlit cloud deck seen from above, equirect panorama (raw rgb24)
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <pthread.h>
#define W 2560
#define H 1280
static float N[128][128][128]; static unsigned char out[H][W][3];
static float n3(float x,float y,float z){int i=floorf(x),j=floorf(y),k=floorf(z);float a=x-i,b=y-j,c=z-k;a=a*a*(3-2*a);b=b*b*(3-2*b);c=c*c*(3-2*c);
#define G(I,J,K) N[(i+I)&127][(j+J)&127][(k+K)&127]
float p=G(0,0,0)+a*(G(1,0,0)-G(0,0,0)),q=G(0,1,0)+a*(G(1,1,0)-G(0,1,0)),r=G(0,0,1)+a*(G(1,0,1)-G(0,0,1)),s=G(0,1,1)+a*(G(1,1,1)-G(0,1,1));
p+=b*(q-p);r+=b*(s-r);return p+c*(r-p);}
static float dens(float x,float y,float z,int oct){ // y up, deck -700..-150
 float h=(y+700)/520; if(h<0||h>1)return 0;
 float f=0,a=.5,s=1/420.f; for(int o=0;o<oct;o++){f+=a*n3(x*s+o*17,y*s*1.5f+o*5,z*s+o*31);a*=.5f;s*=2.13f;}
 float big=n3(x/1900.f,3.3,z/1900.f);
 float top=.35f+.6f*big; float cov=f/(1-a*2+1e-3)*1.0f; float d=(cov-.36f-.55f*fmaxf(0,h-top)*2.2f)*(h<.12f?h/.12f:1);
 return d>0?fminf(d*4,1):0;}
static void*run(void*p){int t=(long)p;float L[3]={.52,.42,-.744};
for(int j=t;j<H;j+=2)for(int i=0;i<W;i++){float az=(i+.5f)/W*6.2831853f,el=(.5f-(j+.5f)/H)*3.14159265f;
 float d[3]={cosf(el)*sinf(az),sinf(el),-cosf(el)*cosf(az)};
 float mu=d[0]*L[0]+d[1]*L[1]+d[2]*L[2];
 float up=fmaxf(d[1],0); float hz=expf(-up*6);
 float sky[3]={.010f+.050f*hz,.017f+.075f*hz,.040f+.125f*hz};
 float gl=.10f*expf((mu-1)*18)+.35f*expf((mu-1)*260); sky[0]+=gl*.85f;sky[1]+=gl*.92f;sky[2]+=gl;
 if(mu>.99975f){float m=.85f+.3f*n3(d[0]*160,d[1]*160,d[2]*160);sky[0]+=2.2f*m;sky[1]+=2.2f*m;sky[2]+=2.1f*m;}
 if(d[1]>.02f){unsigned h=(i*73856093u)^(j*19349663u);h^=h>>13;h*=0x5bd1e995;h^=h>>15;if((h%2600)==0){float b=((h>>12)%100)/100.f;b=b*b*.8f*(1-hz);sky[0]+=b;sky[1]+=b;sky[2]+=b*1.1f;}}
 float T=1,c[3]={0,0,0};
 if(d[1]<-.004f){float t0=170/-d[1],t1=700/-d[1];if(t1>26000)t1=26000;
  if(t0<t1){int n=110;float st=(t1-t0)/n;if(st>70)st=70;float tt=t0+st*(((i*7+j*13)%17)/17.f);
  for(int q=0;q<260&&T>.02f&&tt<t1;q++){float x=d[0]*tt,y=d[1]*tt,z=d[2]*tt;int oc=tt<5000?6:4;float de=dens(x,y,z,oc);
   if(de>0){float sh=0;for(int l=1;l<=5;l++){float s=l*l*7.f;sh+=dens(x+L[0]*s,y+L[1]*s,z+L[2]*s,4)*(2*l-1)*7.f;}
    float li=expf(-sh*.022f)*.8f+.2f*expf(-sh*.005f);float ph=.75f+1.1f*powf(fmaxf(mu,0),6);float hh=(y+700)/520;
    float a=1-expf(-de*st*.03f);float am=.25f+.75f*hh;
    float e[3]={li*ph*.52f+.022f*am,li*ph*.62f+.036f*am,li*ph*.78f+.070f*am};
    float fg=1-expf(-tt/9000);float hs[3]={.060,.092,.165};
    for(int k=0;k<3;k++)c[k]+=T*a*(e[k]*(1-fg)+(hs[k]+gl*.5f)*fg);T*=1-a;}
   tt+=de>0?st:st*1.3f; if(tt>4000)st=fminf(st*1.02f,160);}}
  float hs[3]={.060,.092,.165};for(int k=0;k<3;k++)c[k]+=T*(d[1]<-.03f?hs[k]*.5f:sky[k]);}
 else for(int k=0;k<3;k++)c[k]=sky[k];
 for(int k=0;k<3;k++){float v=c[k];v=v*(1+v*.15f)/(1+v*.55f);v=powf(v,1/2.2f)*255+((i*31+j*57+k*11)%16)/16.f;out[j][i][k]=v>255?255:v;}}
return 0;}
int main(){srand(7);for(int i=0;i<128;i++)for(int j=0;j<128;j++)for(int k=0;k<128;k++)N[i][j][k]=rand()/(float)RAND_MAX;
pthread_t a,b;pthread_create(&a,0,run,(void*)0);pthread_create(&b,0,run,(void*)1);pthread_join(a,0);pthread_join(b,0);fwrite(out,1,sizeof out,stdout);}
