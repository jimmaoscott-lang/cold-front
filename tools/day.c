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
 float h=(y+820)/430; if(h<0||h>1)return 0;
 float f=0,a=.5,s=1/420.f; for(int o=0;o<oct;o++){f+=a*n3(x*s+o*17,y*s*1.5f+o*5,z*s+o*31);a*=.5f;s*=2.13f;}
 float big=n3(x/1900.f,3.3,z/1900.f);
 float top=.25f+.8f*big; float cov=f/(1-a*2+1e-3)*1.0f; float d=(cov-.62f+.26f*big-.55f*fmaxf(0,h-top)*2.2f)*(h<.12f?h/.12f:1);
 return d>0?fminf(d*4,1):0;}
static void*run(void*p){int t=(long)p;float L[3]={.62,.42,-.66};
for(int j=t;j<H;j+=2)for(int i=0;i<W;i++){float az=(i+.5f)/W*6.2831853f,el=(.5f-(j+.5f)/H)*3.14159265f;
 float d[3]={cosf(el)*sinf(az),sinf(el),-cosf(el)*cosf(az)};
 float mu=d[0]*L[0]+d[1]*L[1]+d[2]*L[2];float up=fmaxf(d[1],0);float hz=expf(-up*5.5f);
 float gl=.30f*expf((mu-1)*9)+1.2f*expf((mu-1)*220);float hs[3]={.66f+gl*.8f,.74f+gl*.66f,.82f+gl*.42f};
 float sky[3]={.10f*(1-hz)+hs[0]*hz+gl*.6f*(1-hz),.24f*(1-hz)+hs[1]*hz+gl*.55f*(1-hz),.52f*(1-hz)+hs[2]*hz+gl*.45f*(1-hz)};
 if(mu>.99985f){sky[0]+=5;sky[1]+=4.6;sky[2]+=4;}
 if(up>.05f){float ux=d[0]/(up+.12f)*1.3f,uz=d[2]/(up+.12f)*1.3f;float w=0,a=.5,q=1;for(int o=0;o<6;o++){w+=a*n3(ux*q*(1.6f),uz*q*.5f,o*9.1f);a*=.55f;q*=2.1f;}w=fmaxf(0,(w-.52f)*1.9f)*fminf(1,(up-.05f)*6);if(w>.5f)w=.5f;for(int k=0;k<3;k++)sky[k]+=w*(.95f-sky[k]);}
 float bg[3];for(int k=0;k<3;k++)bg[k]=sky[k];
 if(d[1]<-.004f){float tg=1900/-d[1];float x=d[0]*tg,z=d[2]*tg;
  float wx=x+240*n3(x/900,1,z/900),wz=z+240*n3(x/900,7,z/900);float ca=.86f,sa=.5f;float u=(wx*ca-wz*sa)/330,v=(wx*sa+wz*ca)/190;v+=.5f*(((int)floorf(u))&1);
  int iu=floorf(u),iv=floorf(v);unsigned h=iu*73856093u^iv*19349663u;h^=h>>13;h*=0x5bd1e995;h^=h>>15;float r=(h%1000)/1000.f,r2=((h>>10)%1000)/1000.f;float fu=u-iu,fv=v-iv;float ed=fminf(fminf(fu,1-fu)*330,fminf(fv,1-fv)*190);
  float g[3]={.10f+.22f*r*r,.16f+.13f*r,.055f+.05f*r2};if(r2>.72f){g[0]=.34;g[1]=.29;g[2]=.13;}
  float fo=n3(x/1500,3,z/1500)*.6f+n3(x/420,5,z/420)*.4f;if(fo>.54f){g[0]=.035;g[1]=.065;g[2]=.035;}else if(ed<7){g[0]*=.5;g[1]*=.55;g[2]*=.5;}
  float rv=fabsf(n3(x/5200,11,z/5200)-.5f);if(rv<.006f){g[0]=.22;g[1]=.30;g[2]=.38;}
  float tx=n3(x/60,2,z/60);float sd=0;for(int l=1;l<=6;l++){float s=(1900-820+l*70)/L[1]*1.f;sd+=dens(x+L[0]*s,-1900+L[1]*s,z+L[2]*s,4)*70;}float sh=.38f+.62f*expf(-sd*.02f);
  float fg=1-expf(-tg/11000);for(int k=0;k<3;k++)bg[k]=g[k]*(.8f+.4f*tx)*sh*1.25f*(1-fg)+hs[k]*.93f*fg;}
 float T=1,c[3]={0,0,0};
 if(d[1]<-.004f){float t0=390/-d[1],t1=820/-d[1];if(t1>30000)t1=30000;
  if(t0<t1){float st=(t1-t0)/110;if(st>60)st=60;float tt=t0+st*(((i*7+j*13)%17)/17.f);
  for(int q=0;q<340&&T>.02f&&tt<t1;q++){float x=d[0]*tt,y=d[1]*tt,z=d[2]*tt;float de=dens(x,y,z,tt<6000?6:4);
   if(de>0){float sh=0;for(int l=1;l<=5;l++){float s=l*l*7.f;sh+=dens(x+L[0]*s,y+L[1]*s,z+L[2]*s,4)*(2*l-1)*7.f;}
    float li=expf(-sh*.024f)*.8f+.2f*expf(-sh*.005f);float ph=.8f+.9f*powf(fmaxf(mu,0),6);float hh=(y+820)/430;float a=1-expf(-de*st*.035f);float am=.45f+.55f*hh;
    float e[3]={li*ph*1.02f+.26f*am,li*ph*.95f+.33f*am,li*ph*.84f+.43f*am};float fg=1-expf(-tt/13000);
    for(int k=0;k<3;k++)c[k]+=T*a*(e[k]*(1-fg)+hs[k]*.95f*fg);T*=1-a;}
   tt+=de>0?st:st*1.3f;if(tt>5000)st=fminf(st*1.02f,150);}}}
 for(int k=0;k<3;k++)c[k]+=T*bg[k];
 for(int k=0;k<3;k++){float v=c[k];v=v*(1+v*.15f)/(1+v*.55f);v=powf(v,1/2.2f)*255+((i*31+j*57+k*11)%16)/16.f;out[j][i][k]=v>255?255:v;}}
return 0;}
int main(){srand(7);for(int i=0;i<128;i++)for(int j=0;j<128;j++)for(int k=0;k<128;k++)N[i][j][k]=rand()/(float)RAND_MAX;
pthread_t a,b;pthread_create(&a,0,run,(void*)0);pthread_create(&b,0,run,(void*)1);pthread_join(a,0);pthread_join(b,0);fwrite(out,1,sizeof out,stdout);}
