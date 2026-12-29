#include <math.h>
#include <stdlib.h>
#include <string.h>
typedef float f;
// Pasa los triangulos del atlas a texeles: para cada uno, que triangulo es y sus pesos.
void raster(const f*uv,const int*tri,int nt,int W,int*id,f*bar){
  for(int i=0;i<W*W;i++) id[i]=-1;
  for(int t=0;t<nt;t++){ const f*a=uv+tri[t*3]*2,*b=uv+tri[t*3+1]*2,*c=uv+tri[t*3+2]*2; f ax=a[0]*W,ay=a[1]*W,bx=b[0]*W,by=b[1]*W,cx=c[0]*W,cy=c[1]*W;
    f ar=(bx-ax)*(cy-ay)-(cx-ax)*(by-ay); if(fabsf(ar)<1e-9f) continue;
    int x0=(int)floorf(fminf(ax,fminf(bx,cx))-1.5f),x1=(int)ceilf(fmaxf(ax,fmaxf(bx,cx))+1.5f),y0=(int)floorf(fminf(ay,fminf(by,cy))-1.5f),y1=(int)ceilf(fmaxf(ay,fmaxf(by,cy))+1.5f);
    if(x0<0)x0=0; if(y0<0)y0=0; if(x1>W-1)x1=W-1; if(y1>W-1)y1=W-1;
    for(int y=y0;y<=y1;y++) for(int x=x0;x<=x1;x++){ f px=x+.5f,py=y+.5f; f w0=((bx-px)*(cy-py)-(cx-px)*(by-py))/ar,w1=((cx-px)*(ay-py)-(ax-px)*(cy-py))/ar,w2=1-w0-w1; f m=fminf(w0,fminf(w1,w2));
      int i=y*W+x; if(m>=-1e-4f){ id[i]=t; bar[i*3]=w0;bar[i*3+1]=w1;bar[i*3+2]=w2; }
      else { // borde: se rellena un poco para que no se vean las costuras
        f u0=fmaxf(w0,0),u1=fmaxf(w1,0),u2=fmaxf(w2,0),s=u0+u1+u2; f qx=(u0*ax+u1*bx+u2*cx)/s-px,qy=(u0*ay+u1*by+u2*cy)/s-py; if(qx*qx+qy*qy<2.6f&&id[i]==-1){ id[i]=t+(1<<28); bar[i*3]=u0/s;bar[i*3+1]=u1/s;bar[i*3+2]=u2/s; } }
    } }
  for(int i=0;i<W*W;i++) if(id[i]>=(1<<28)) id[i]-=(1<<28);
}
static inline unsigned hs(int x,int y,int z,unsigned s){ unsigned h=x*374761393u+y*668265263u+z*2147483647u+s*974711u; h=(h^(h>>13))*1274126177u; return h^(h>>16);}
static inline f val(f x,f y,f z,unsigned s){ int X=(int)floorf(x),Y=(int)floorf(y),Z=(int)floorf(z); f u=x-X,v=y-Y,w=z-Z; u=u*u*(3-2*u);v=v*v*(3-2*v);w=w*w*(3-2*w);
  f r=0; for(int k=0;k<2;k++)for(int j=0;j<2;j++)for(int i=0;i<2;i++) r+=(i?u:1-u)*(j?v:1-v)*(k?w:1-w)*(hs(X+i,Y+j,Z+k,s)&0xffff)/65535.f; return r; }
// Ruido 3D estirado en la direccion del pelo: da mechones continuos, sin costuras.
void pelos(const f*P,const f*D,const f*len,long n,f frec,int pasos,unsigned sem,f*out){
  #pragma omp parallel for schedule(static,2048)
  for(long i=0;i<n;i++){ f a=0,wt=0; f L=len[i]; for(int s=-pasos;s<=pasos;s++){ f t=L*s/pasos; f w=1-fabsf((f)s)/(pasos+1); a+=w*val((P[i*3]+D[i*3]*t)*frec,(P[i*3+1]+D[i*3+1]*t)*frec,(P[i*3+2]+D[i*3+2]*t)*frec,sem); wt+=w; } out[i]=a/wt; }
}
void ruido(const f*P,long n,f frec,int oct,unsigned sem,f*out){
  #pragma omp parallel for schedule(static,2048)
  for(long i=0;i<n;i++){ f a=0,am=1,fr=frec,t=0; for(int o=0;o<oct;o++){ a+=am*val(P[i*3]*fr,P[i*3+1]*fr,P[i*3+2]*fr,sem+o); t+=am; am*=.5f; fr*=2.03f; } out[i]=a/t; }
}
