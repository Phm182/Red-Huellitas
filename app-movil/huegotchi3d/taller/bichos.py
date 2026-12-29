# Animales chicos con el cuerpo propio (redondo y agachado), en vez del cuerpo de perro.
from perro import *
import perro as _p
CH=dict(L=20.,W=11.,H=12.,Y=None,arco=0.,rumpW=1.,rumpH=1.,pechoW=.86,pechoH=.86,baja=0.,nY=25.,nZ=13.,xf=5.2,zf=11.,yf=13.,xt=8.4,zt=-2.,pie=17.,anca=1.,manos=1.,pies=1.,puas=0.)
def chico(b={}):
    b={**BASE,**CH,**b}; s=Esc(); g=s.grupo; L,W,H=b['L'],b['W'],b['H']; yc=b['Y'] or H+1.6; ar=b['arco']; e=b['cab']
    g('tronco',0); g('cabeza',3.6)
    for n in('pdI','pdD'): g(n,2.2)
    for n in('ptI','ptD'): g(n,2.6)
    g('cola',1.6); g('orI',1.2); g('orD',1.2); g('trufa',.3,1,(.70,.50,.48)); g('parp',.45); g('mand',.8,1,(.80,.72,.64)); g('lengua',0,1,(.75,.30,.32)); g('unas',0,1,(.12,.10,.09)); g('dientes',0,1,(.95,.93,.86))
    zP,zA=L*.40,-L*.40; nuca=np.array((0,b['nY'],b['nZ']),float)
    s.el('tronco','pelvis',(0,yc+ar*.45-(1-b['rumpH'])*H*.5,zA),(W*b['rumpW'],H*b['rumpH'],L*.62)); s.el('tronco','lomo',(0,yc+ar,-L*.06),(W,H,L*.60),(0,0,0),6); s.el('tronco','pecho',(0,yc-b['baja'],zP),(W*b['pechoW'],H*b['pechoH'],L*.56),(-6,0,0),6)
    base=np.array((0,yc-b['baja']+H*.10,zP+L*.06)); s.co('tronco','cuello',base,nuca+(0,-1.5*e,-.6*e),W*.66,5.3*e*b['craneo_w']**.5,6); s.co('tronco','cuello',(0,yc-b['baja']-H*.35,zP+L*.18),nuca+(0,-4.2*e,2.2*e),W*.52,4.0*e*b['craneo_w']**.5,5)
    if b['melena']: s.el('tronco','cuello',base+(nuca-base)*.55+(0,-1.,1.),(W*.95,H*.80,L*.42),(-30,0,0),5)
    if b['polleras']: s.el('tronco','lomo',(0,H*.62,-L*.10),(W*1.16*b['polleras'],H*.70,L*1.02),(0,0,0),4)
    s.nuca=nuca; ma,pi=b['manos'],b['pies']; Lp=b['pie']
    J=s.J={}; xf,zf,yf,xt,zt=b['xf'],b['zf'],b['yf'],b['xt'],b['zt']; hz=zt-Lp*.78; hip=(xt*.72,yc+H*.10,zA+2.); kn=(xt*1.06,max(7.,yc*.62),zt-1.0); ho=(xt,3.4*pi+.4,hz)
    el_=(xf*1.10,yf*.55+1.2,zf-2.2); mu_=(xf*.98,4.6*ma,zf+1.2); de=(xf*.96,2.6*ma,zf+3.0*ma)
    def lado(x):
        n='I' if x>0 else 'D'; pd='pd'+n; pt='pt'+n; X=lambda v:(v[0]*x,v[1],v[2])
        s.co(pd,'brazo'+n,X((xf*.86,yf,zf-1.)),X(el_),3.5*ma,2.7*ma,3); s.co(pd,'ante'+n,X(el_),X(mu_),2.6*ma,2.0*ma,1.6); s.co(pd,'mano'+n,X(mu_),X((de[0],de[1]+.3,de[2]-1.)),2.0*ma,1.9*ma,1.2); patita(s,pd,'dedoF'+n,X(de),x,.74*ma,1.)
        a_=b['anca']; s.el(pt,'muslo'+n,X((xt*.92,yc*.80,(hip[2]+kn[2])/2-1.)),(W*.40*a_,H*.80*a_,L*.46*a_),(14,0,0),3); s.co(pt,'pierna'+n,X(kn),X(ho),3.4*pi,2.5*pi,2.6); s.co(pt,'pie'+n,X(ho),X((xt*1.02,2.5*pi,zt-1.5)),2.55*pi,2.5*pi,1.6); patita(s,pt,'dedoT'+n,X((xt*1.02,2.45*pi,zt)),x,.86*pi,1.)
    s.par(lado); o=np.array((0,yc+ar*.4+H*(b['rumpH']-.62),zA-L*.56)); cola(s,b,o)
    s.marco(nuca,(b['cab_ang'],0,0),e); s.Tcab=s.T; cabeza_chico(s,b); s.marco(); Hh=lambda *v:s.Tcab[1]+s.Tcab[2]*(s.Tcab[0]@np.array(v,float))
    J['pelvis']=(None,(0,yc+ar*.4,zA)); J['lomo']=('pelvis',(0,yc+ar,-L*.12)); J['pecho']=('lomo',(0,yc-b['baja']*.6,zP-L*.16)); J['cuello']=('pecho',base); J['cabeza']=('cuello',nuca); J['mandibula']=('cabeza',Hh(*s.piv)); J['lengua1']=('mandibula',Hh(*s.lengua[0])); J['lengua']=('lengua1',Hh(*s.lengua[1]))
    for i,p in enumerate(s.colap[:4]): J[f'cola{i+1}']=('pelvis' if i==0 else f'cola{i}',p)
    for x,n in((1,'I'),(-1,'D')):
        X=lambda v:np.array((v[0]*x,v[1],v[2]),float)
        J['brazo'+n]=('pecho',X((xf*.86,yf,zf-1.))); J['ante'+n]=('brazo'+n,X(el_)); J['mano'+n]=('ante'+n,X(mu_)); J['dedoF'+n]=('mano'+n,X((de[0],de[1],de[2]-1.2)))
        J['muslo'+n]=('pelvis',X(hip)); J['pierna'+n]=('muslo'+n,X(kn)); J['pie'+n]=('pierna'+n,X(ho)); J['dedoT'+n]=('pie'+n,X((xt*1.02,2.5*pi,zt-1.6)))
        for i,p in enumerate(s.orep[n]): J[f'oreja{i+1}{n}']=('cabeza' if i==0 else f'oreja{i}{n}',Hh(*p))
    s.b=b; s.med=dict(codo=max(yf*.62,6.),dy=0.,zF=zf-3.,zT=zA,la=1.,an=W/9.,pr=H/12.); return s
def patita(s,g,h,c,x,e,u):
    c=np.array(c,float); s.el(g,h,c,(2.8*e,2.3*e,3.3*e),(0,0,0),1.4)
    for dx,dz,r in((-1.7,1.9,1.05),(-.58,2.7,1.15),(.58,2.7,1.15),(1.7,1.9,1.05)):
        s.el(g,h,c+np.array((dx*e,-.75*e,dz*e)),(r*.9*e,r*.95*e,r*1.45*e),(8,dx*8,0),.45); s.co('unas',h,c+np.array((dx*1.1*e,-.95*e,(dz+r)*e)),c+np.array((dx*1.2*e,-1.5*e,(dz+r+1.0)*e)),.30*e,.10*e,.08)
def hacer(b):
    if b.get('tipo') in('tortuga','ave','pez'): import exoticos as x; return getattr(x,b['tipo'])(b)
    return chico(b) if 'L' in b else perro(b)
