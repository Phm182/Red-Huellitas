import sys,time; from bichos import hacer as perro; from esc import *; import formas
def tira(ks,tab,sal,W=300,H=250,col=4):
    I=[]; from PIL import ImageDraw
    for k in ks:
        b=tab[k][0]; s=perro(b); n=s.nuca; e=s.Tcab[2]; h=(n[1]+9*e); f=tuple(n+np.array((0,1.0,7*e))); at=(0,h*.47,-1); d=max(h*2.35,(s.med['zF']-s.med['zT']+(52 if 'L' not in b and b.get('tipo') not in('ave','tortuga','pez') else 34))*2.1)
        for i in(s.ver(42,9,d,at,W=W,H=H),s.ver(24,4,66*e,f,W=W,H=H)): ImageDraw.Draw(i).text((6,4),k,fill=(0,0,0)); I.append(i)
    hoja(I,col*2 if False else col,sal)
if __name__=='__main__':
    t=time.time(); T_=getattr(formas,sys.argv[1]); ks=sys.argv[2].split(',') if sys.argv[2]!='*' else list(T_); tira(ks,T_,sys.argv[3]); print(len(ks),round(time.time()-t,1),'s')
