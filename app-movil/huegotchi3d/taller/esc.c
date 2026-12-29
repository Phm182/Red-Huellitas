// Escultor: campo de distancias con uniones suaves, por grupos. Se usa para ver
// la forma (trazado de rayos) y para sacar la malla.
#include <math.h>
#include <stdlib.h>
#include <string.h>
typedef float f;
// prim: [tipo, op, k, grupo, hueso, cx,cy,cz, rx,ry,rz, R(9), a.., ] -> 40 floats
#define NP 40
#define MAXG 24
static inline f mx(f a,f b){return a>b?a:b;} static inline f mn(f a,f b){return a<b?a:b;}
static inline f smin(f a,f b,f k){ if(k<=0) return mn(a,b); f h=mx(k-fabsf(a-b),0)/k; return mn(a,b)-h*h*h*k/6.f;}
static f rcone(const f*p,const f*a,const f*b,f r1,f r2){
  f ba[3]={b[0]-a[0],b[1]-a[1],b[2]-a[2]}; f l2=ba[0]*ba[0]+ba[1]*ba[1]+ba[2]*ba[2]; f rr=r1-r2; f a2=l2-rr*rr; f il2=1.f/l2;
  f pa[3]={p[0]-a[0],p[1]-a[1],p[2]-a[2]}; f y=pa[0]*ba[0]+pa[1]*ba[1]+pa[2]*ba[2]; f z=y-l2;
  f q0=pa[0]*l2-ba[0]*y,q1=pa[1]*l2-ba[1]*y,q2=pa[2]*l2-ba[2]*y; f x2=q0*q0+q1*q1+q2*q2; f y2=y*y*l2,z2=z*z*l2;
  f k=(rr>0?1.f:(rr<0?-1.f:0.f))*rr*rr*x2;
  if((z>0?1.f:-1.f)*a2*z2>k) return sqrtf(x2+z2)*il2-r2;
  if((y>0?1.f:-1.f)*a2*y2<k) return sqrtf(x2+y2)*il2-r1;
  return (sqrtf(x2*a2*il2)+y*rr)*il2-r1;
}
static inline f prim(const f*q,const f*P){
  int t=(int)q[0]; const f*c=q+5,*r=q+8,*R=q+11;
  f d[3]={P[0]-c[0],P[1]-c[1],P[2]-c[2]};
  f p[3]={R[0]*d[0]+R[1]*d[1]+R[2]*d[2],R[3]*d[0]+R[4]*d[1]+R[5]*d[2],R[6]*d[0]+R[7]*d[1]+R[8]*d[2]};
  if(t==0){ // elipsoide
    f u[3]={p[0]/r[0],p[1]/r[1],p[2]/r[2]}; f k0=sqrtf(u[0]*u[0]+u[1]*u[1]+u[2]*u[2]);
    f v[3]={u[0]/r[0],u[1]/r[1],u[2]/r[2]}; f k1=sqrtf(v[0]*v[0]+v[1]*v[1]+v[2]*v[2]);
    return k1<1e-6f?-mn(r[0],mn(r[1],r[2])):k0*(k0-1.f)/k1;
  }
  if(t==1){ // cono redondeado, aplastable: r = escala por eje; q[20..22]=a q[23..25]=b q[26]=r1 q[27]=r2
    f u[3]={p[0]/r[0],p[1]/r[1],p[2]/r[2]}; return rcone(u,q+20,q+23,q[26],q[27])*mn(r[0],mn(r[1],r[2]));
  }
  if(t==2){ // superelipsoide (hocicos algo cuadrados): q[26]=exponente
    f e=q[26]; f ax=fabsf(p[0]/r[0]),ay=fabsf(p[1]/r[1]),az=fabsf(p[2]/r[2]); f s=powf(powf(ax,e)+powf(ay,e)+powf(az,e),1.f/e);
    return (s-1.f)*mn(r[0],mn(r[1],r[2]));
  }
  return 1e9f;
}
// gj: por grupo [kUnion con lo anterior, activo]
static f campo(const f*pr,int n,const f*gj,int ng,const f*P,f*dg){
  for(int g=0;g<ng;g++) dg[g]=1e9f;
  for(int i=0;i<n;i++){ const f*q=pr+i*NP; int g=(int)q[3]; int op=(int)q[1]; f k=q[2];
    f ex=P[0]-q[30],ey=P[1]-q[31],ez=P[2]-q[32]; f lim=(op==0?dg[g]:op==1?-dg[g]:1e9f)+k+q[33]; // no llega a influir: se saltea
    if(op<2&&dg[g]<1e8f){ if(lim<=0) continue; if(ex*ex+ey*ey+ez*ez>lim*lim) continue; }
    f d=prim(q,P);
    if(op==0) dg[g]=dg[g]>1e8f?d:smin(dg[g],d,k);
    else if(op==1) dg[g]=-smin(-dg[g],d,k);          // resta suave
    else dg[g]=-smin(-dg[g],-d,k); }                 // interseccion
  f D=1e9f; for(int g=0;g<ng;g++){ if(gj[g*2+1]<.5f||dg[g]>1e8f) continue; D=D>1e8f?dg[g]:smin(D,dg[g],gj[g*2]); }
  return D;
}
void evaluar(const f*pr,int n,const f*gj,int ng,const f*pts,long m,f*out,f*outg){
  #pragma omp parallel for schedule(static,4096)
  for(long i=0;i<m;i++){ f dg[MAXG]; out[i]=campo(pr,n,gj,ng,pts+i*3,dg); if(outg) memcpy(outg+i*ng,dg,ng*sizeof(f)); }
}
void normales(const f*pr,int n,const f*gj,int ng,const f*pts,long m,f e,f*out){
  #pragma omp parallel for schedule(static,1024)
  for(long i=0;i<m;i++){ f dg[MAXG],g[3]={0,0,0}; static const f K[4][3]={{1,-1,-1},{-1,-1,1},{-1,1,-1},{1,1,1}};
    for(int j=0;j<4;j++){ f p[3]={pts[i*3]+K[j][0]*e,pts[i*3+1]+K[j][1]*e,pts[i*3+2]+K[j][2]*e}; f d=campo(pr,n,gj,ng,p,dg); g[0]+=K[j][0]*d; g[1]+=K[j][1]*d; g[2]+=K[j][2]*d; }
    f l=sqrtf(g[0]*g[0]+g[1]*g[1]+g[2]*g[2])+1e-9f; out[i*3]=g[0]/l;out[i*3+1]=g[1]/l;out[i*3+2]=g[2]/l; }
}
// distancia por primitiva (para pesos de huesos)
void porprim(const f*pr,int n,const f*pts,long m,f*out){
  #pragma omp parallel for schedule(static,1024)
  for(long i=0;i<m;i++) for(int j=0;j<n;j++) out[i*n+j]=prim(pr+j*NP,pts+i*3);
}
static f cruz(f*o,const f*a,const f*b){o[0]=a[1]*b[2]-a[2]*b[1];o[1]=a[2]*b[0]-a[0]*b[2];o[2]=a[0]*b[1]-a[1]*b[0];return 0;}
static void nz(f*a){f l=sqrtf(a[0]*a[0]+a[1]*a[1]+a[2]*a[2])+1e-9f;a[0]/=l;a[1]/=l;a[2]/=l;}
// vista de arcilla. ojos: [cx,cy,cz,r, ax,ay,az(direccion mirada), iris] x no
void ver(const f*pr,int n,const f*gj,int ng,const f*gc,const f*ojos,int no,const f*eye,const f*at,f fov,int W,int H,unsigned char*img,int ns){
  f bc[3]={0,0,0},br=0; for(int i=0;i<n;i++) if(pr[i*NP+1]<.5f) for(int j=0;j<3;j++) bc[j]+=pr[i*NP+30+j]; int nu=0; for(int i=0;i<n;i++) nu+=pr[i*NP+1]<.5f; for(int j=0;j<3;j++) bc[j]/=nu; for(int i=0;i<n;i++) if(pr[i*NP+1]<.5f){ f d=0; for(int j=0;j<3;j++){f e=pr[i*NP+30+j]-bc[j]; d+=e*e;} br=mx(br,sqrtf(d)+pr[i*NP+33]+1.f);}
  f F[3]={at[0]-eye[0],at[1]-eye[1],at[2]-eye[2]}; nz(F); f up[3]={0,1,0},X[3],Y[3]; cruz(X,F,up); nz(X); cruz(Y,X,F); f tf=tanf(fov*.5f*3.14159f/180);
  f L[3]={.45f,.8f,.55f}; nz(L); f L2[3]={-.7f,.25f,-.4f}; nz(L2);
  #pragma omp parallel for schedule(dynamic,4)
  for(int y=0;y<H;y++) for(int x=0;x<W;x++){
    f col[3]={0,0,0}; 
    for(int s=0;s<ns;s++){ f sx=(x+(ns==1?.5f:s?.75f:.25f))/W*2-1, sy=1-(y+(ns==1?.5f:s?.25f:.75f))/H*2; sx*=(f)W/H; f D[3]; for(int j=0;j<3;j++) D[j]=F[j]+X[j]*sx*tf+Y[j]*sy*tf; nz(D);
      f t=0; int hit=0; f dg[MAXG]; f p[3]; f to=1e9f; int oi=-1;
      for(int o=0;o<no;o++){ const f*q=ojos+o*8; f oc[3]={eye[0]-q[0],eye[1]-q[1],eye[2]-q[2]}; f b=oc[0]*D[0]+oc[1]*D[1]+oc[2]*D[2],c=oc[0]*oc[0]+oc[1]*oc[1]+oc[2]*oc[2]-q[3]*q[3]; f h=b*b-c; if(h>0){f tt=-b-sqrtf(h); if(tt>0&&tt<to){to=tt;oi=o;}}}
      { f oc[3]={eye[0]-bc[0],eye[1]-bc[1],eye[2]-bc[2]}; f b=oc[0]*D[0]+oc[1]*D[1]+oc[2]*D[2],cc=oc[0]*oc[0]+oc[1]*oc[1]+oc[2]*oc[2]-br*br,h=b*b-cc; if(h<0) t=1e4f; else t=mx(0,-b-sqrtf(h)); }
      if(t<1e3f) for(int i=0;i<140;i++){ for(int j=0;j<3;j++) p[j]=eye[j]+D[j]*t; if(p[1]<0) break; f d=campo(pr,n,gj,ng,p,dg); if(d<.02f){hit=1;break;} t+=d*.85f; if(t>420) break; if(t>to) break; }
      f c3[3]={.86f,.89f,.91f}; f N[3];
      if(oi>=0&&(!hit||t>to)){ const f*q=ojos+oi*8; for(int j=0;j<3;j++){p[j]=eye[j]+D[j]*to;N[j]=(p[j]-q[j])/q[3];} f a=N[0]*q[4]+N[1]*q[5]+N[2]*q[6]; f ang=acosf(mn(1,mx(-1,a))); f ir=q[7];
        if(ang<ir*.55f){c3[0]=c3[1]=c3[2]=.02f;} else if(ang<ir){c3[0]=.32f;c3[1]=.17f;c3[2]=.07f;} else {c3[0]=.16f;c3[1]=.1f;c3[2]=.08f;}
        f dl=mx(0,N[0]*L[0]+N[1]*L[1]+N[2]*L[2])*.6f+.5f; f R[3]; f dn=D[0]*N[0]+D[1]*N[1]+D[2]*N[2]; for(int j=0;j<3;j++) R[j]=D[j]-2*dn*N[j]; f sp=powf(mx(0,R[0]*L[0]+R[1]*L[1]+R[2]*L[2]),180.f); for(int j=0;j<3;j++) c3[j]=c3[j]*dl+sp*1.2f; }
      else if(hit){ f e=.05f; static const f K[4][3]={{1,-1,-1},{-1,-1,1},{-1,1,-1},{1,1,1}}; N[0]=N[1]=N[2]=0; f dd[MAXG];
        for(int j=0;j<4;j++){ f q[3]={p[0]+K[j][0]*e,p[1]+K[j][1]*e,p[2]+K[j][2]*e}; f d=campo(pr,n,gj,ng,q,dd); N[0]+=K[j][0]*d;N[1]+=K[j][1]*d;N[2]+=K[j][2]*d; } nz(N);
        f ao=0,sc=1; for(int j=1;j<=5;j++){ f h=.35f*j*j*.6f; f q[3]={p[0]+N[0]*h,p[1]+N[1]*h,p[2]+N[2]*h}; f d=campo(pr,n,gj,ng,q,dd); ao+=(h-d)*sc/h; sc*=.6f; } ao=mx(0,1-ao*.42f);
        f sh=1,tt=.6f; for(int j=0;j<28;j++){ f q[3]={p[0]+N[0]*.2f+L[0]*tt,p[1]+N[1]*.2f+L[1]*tt,p[2]+N[2]*.2f+L[2]*tt}; f d=campo(pr,n,gj,ng,q,dd); sh=mn(sh,9*d/tt); tt+=mx(.3f,mn(d,4)); if(sh<.02f||tt>70) break; } sh=mx(0,sh);
        int gg=0; f best=1e9f; for(int g=0;g<ng;g++) if(gj[g*2+1]>.5f&&dg[g]<best){best=dg[g];gg=g;} const f*base=gc+gg*3;
        f dl=mx(0,N[0]*L[0]+N[1]*L[1]+N[2]*L[2])*sh; f d2=mx(0,N[0]*L2[0]+N[1]*L2[1]+N[2]*L2[2]); f am=.5f+.5f*N[1]; f rim=powf(1-mx(0,-(D[0]*N[0]+D[1]*N[1]+D[2]*N[2])),3.f);
        for(int j=0;j<3;j++) c3[j]=base[j]*((dl*1.05f)*(j==0?1.f:j==1?.96f:.9f)+(.22f+.3f*am)*ao*(j==2?1.08f:1.f)+d2*.18f)+rim*.10f*ao; }
      else if(D[1]<0){ f tt=-eye[1]/D[1]; f q0[3]={eye[0]+D[0]*tt,.05f,eye[2]+D[2]*tt}; f rr=sqrtf(q0[0]*q0[0]+q0[2]*q0[2]); if(tt>0&&rr<200){ f sh=1,t2=.5f; f dd[MAXG]; for(int j=0;j<26;j++){ f q[3]={q0[0]+L[0]*t2,q0[1]+L[1]*t2,q0[2]+L[2]*t2}; f d=campo(pr,n,gj,ng,q,dd); sh=mn(sh,7*d/t2); t2+=mx(.5f,mn(d,6)); if(sh<.02f||t2>90) break; } f q[3]={q0[0],2.f,q0[2]}; f d=campo(pr,n,gj,ng,q,dd); f ao=mn(1,.45f+mx(0,d)*.08f); f m=mx(0,1-rr/200); f v=(.62f+.3f*mx(0,sh))*ao; c3[0]=c3[0]*(1-m)+m*v*.93f; c3[1]=c3[1]*(1-m)+m*v*.87f; c3[2]=c3[2]*(1-m)+m*v*.78f; } }
      for(int j=0;j<3;j++) col[j]+=c3[j]/ns; }
    for(int j=0;j<3;j++){ f v=col[j]; v=v*(2.51f*v+.03f)/(v*(2.43f*v+.59f)+.14f); v=powf(mx(0,mn(1,v)),1/2.2f); img[(y*W+x)*3+j]=(unsigned char)(v*255); }
  }
}
