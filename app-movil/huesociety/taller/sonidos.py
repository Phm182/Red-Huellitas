# Sonidos armados con numpy (los ladridos, maullidos y el jadeo son grabaciones CC0 aparte) -> demo/sonidos/*.mp3
import numpy as np,subprocess,os,sys
from scipy.signal import lfilter,butter,sosfilt,fftconvolve
SR=32000; D='/home/claude/g3d/demo/sonidos/'; R=np.random.default_rng(7)
T=lambda d:np.arange(int(d*SR))/SR
def reson(x,f,bw,g=1.): # resonador de dos polos
    r=np.exp(-np.pi*bw/SR); return lfilter([g*(1-r)],[1,-2*r*np.cos(2*np.pi*f/SR),r*r],x)
def formantes(x,F): return sum(reson(x,f,b,g) for f,b,g in F)
def banda(x,a,b,o=2): return sosfilt(butter(o,[a,b],'bandpass',fs=SR,output='sos'),x)
def bajo(x,a,o=2): return sosfilt(butter(o,a,'lowpass',fs=SR,output='sos'),x)
def env(n,a,d,p=1.): t=np.arange(n)/SR; L=n/SR; return np.clip(t/a,0,1)**p*np.clip((L-t)/d,0,1)**p
def pon(y,x,t,g=1.):
    i=max(0,int(t*SR)); e=min(len(y),i+len(x))
    if e>i: y[i:e]+=x[:e-i]*g
def sala(y,m=.10,d=.16): h=R.normal(size=int(d*SR))*np.exp(-np.arange(int(d*SR))/SR/(d*.28)); h=bajo(h,4200); h/=np.sqrt((h**2).sum()); return y+m*fftconvolve(y,h)[:len(y)]
def glot(f): # pulso de garganta con frecuencia variable (Hz por muestra)
    ph=np.cumsum(f)/SR; q=ph%1; return np.where(q<.62,np.sin(np.pi*q/.62)**2,0)-.31
def guarda(n,y,v=.72,q=5):
    y=np.asarray(y,float); y=y-y.mean(); y=y/np.abs(y).max()*v; f=int(.006*SR); y[:f]*=np.linspace(0,1,f); y[-f:]*=np.linspace(1,0,f); w=f'/tmp/son/{n}.wav'
    import wave; o=wave.open(w,'wb'); o.setnchannels(1); o.setsampwidth(2); o.setframerate(SR); o.writeframes((y*32767).astype('<i2').tobytes()); o.close()
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i',w,'-ac','1','-codec:a','libmp3lame','-q:a',str(q),D+n+'.mp3'],check=True); print(n,round(len(y)/SR,2),'s',os.path.getsize(D+n+'.mp3')//1024,'KB','rms',round(float(np.sqrt((y**2).mean())),3))
def ronroneo(dur=4.2):
    y=np.zeros(int(dur*SR)); t=.0; ex=True
    while t<dur-.3:
        L=1.18 if ex else .86; f0=25.5 if ex else 28.; amp=1. if ex else .55; u=0
        while u<L:
            e=np.sin(np.pi*min(1,max(0,(u+.04)/(L+.05))))**.55*amp; n=int(.040*SR); k=R.normal(size=n)*np.exp(-np.arange(n)/SR/.0065); p=formantes(k,[(92,60,1.5),(205,90,1.1),(390,150,.55),(720,260,.26),(1350,500,.10)]) if ex else formantes(k,[(120,70,1.),(260,110,1.1),(520,190,.6),(980,340,.32),(1900,700,.14)])
            pon(y,p,t+u,e*(.82+.36*R.random())); u+=1/(f0*(1+.05*R.normal()))
        t+=L+.05; ex=not ex
    return bajo(y,2600)
def gruñido(dur=1.15,f0=78):
    n=int(dur*SR); t=np.arange(n)/SR; j=np.cumsum(R.normal(size=n))*.0009; f=f0*(1+.10*np.sin(2*np.pi*1.7*t)+.05*np.sin(2*np.pi*5.1*t+1))+np.clip(j,-6,6); g=glot(f)*(1+.5*np.sin(2*np.pi*27*t+2*np.sin(2*np.pi*3*t)))+.22*R.normal(size=n); y=formantes(g,[(330,110,1.2),(760,170,.9),(1500,300,.42),(2500,500,.16)]); return y*env(n,.10,.28,.8)
def lengua(dur=.17): # un lengüetazo
    n=int(dur*SR); t=np.arange(n)/SR; x=R.normal(size=n); a=banda(x,900,2600)*np.exp(-((t-.030)/.016)**2); b=banda(x,350,1100)*np.exp(-((t-.085)/.022)**2)*.9; c=np.sin(2*np.pi*(260*t+900*t*t))*np.exp(-((t-.10)/.018)**2)*.30; return a+b+c
def gota(f=900,d=.09): t=T(d); return np.sin(2*np.pi*(f*t+f*3.2*t*t))*np.exp(-t/.018)*np.clip(t/.002,0,1)
def tomar():
    y=np.zeros(int(2.0*SR)); t=.03
    while t<1.8: pon(y,lengua(),t,.8+.4*R.random()); pon(y,gota(700+500*R.random()),t+.07,.35); t+=.175+.02*R.normal()
    return sala(y,.12)
def oler():
    y=np.zeros(int(1.5*SR)); t=.04
    for i in range(8): n=int(.085*SR); x=R.normal(size=n); k=banda(x,1500,4200) if i%2==0 else banda(x,700,2300); pon(y,k*env(n,.018,.05),t,(1. if i%2==0 else .55)*(1-.05*i)); t+=.125 if i%4!=3 else .30
    return y
def lamer():
    y=np.zeros(int(1.0*SR))
    for i in range(3): n=int(.20*SR); x=R.normal(size=n); tt=np.arange(n)/SR; k=banda(x,500,1900)*np.sin(np.pi*tt/.20)**2*(1+.4*np.sin(2*np.pi*55*tt)); pon(y,k,.02+i*.31,1); pon(y,lengua(.12),.17+i*.31,.7)
    return y
def dientes(): # conejo contento: rechina suave
    y=np.zeros(int(1.9*SR)); t=.03
    while t<1.75: n=int(.018*SR); k=R.normal(size=n)*np.exp(-np.arange(n)/SR/.0022); pon(y,formantes(k,[(1700,400,.8),(3100,600,1.),(5200,900,.5)]),t,(.5+.5*np.sin(np.pi*t/1.8))*(.7+.5*R.random())); t+=1/13.5*(1+.10*R.normal())
    return y+.05*banda(R.normal(size=len(y)),300,900)*env(len(y),.5,.6)
def cobayo():
    n=int(1.7*SR); t=np.arange(n)/SR; am=(.5+.5*np.sin(2*np.pi*31*t))**2; y=formantes(glot(np.full(n,205.)+8*np.sin(2*np.pi*2*t)),[(420,130,1.),(1100,260,.6),(2300,500,.2)])*am*env(n,.12,.5)
    for q,f in((.55,900),(.95,1050)): m=T(.16); pon(y,np.sin(2*np.pi*(f*m+f*2.0*m*m))*np.sin(np.pi*m/.16)**2,q,.35*np.abs(y).max())
    return y
def chillidos(f0=2600,n=5):
    y=np.zeros(int(1.2*SR)); t=.02
    for i in range(n): d=.05+.04*R.random(); m=T(d); f=f0*(1+.25*R.normal()*.5); c=np.sin(2*np.pi*(f*m+f*(1.2 if i%2 else -.6)*m*m)+.8*np.sin(2*np.pi*70*m))*np.sin(np.pi*m/d)**1.5; pon(y,c,t,.6+.4*R.random()); t+=.12+.12*R.random()
    return y
def pajarito(f0=2100,n=9):
    y=np.zeros(int(1.7*SR)); t=.02
    for i in range(n): d=.045+.075*R.random(); m=T(d); f=f0*(1+.18*np.sin(i*1.9)); vib=1+.045*np.sin(2*np.pi*38*m); c=(np.sin(2*np.pi*np.cumsum(f*vib*(1+.5*(m/d-.5)*(1 if i%3 else -1)))/SR)+.18*np.sin(4*np.pi*np.cumsum(f*vib)/SR))*np.sin(np.pi*m/d); pon(y,c,t,.45+.55*np.sin(np.pi*(i+1)/(n+1))); t+=d+.035+.07*R.random()*(1+(i%4==3)*1.8)
    return sala(y,.14)
def gallina():
    y=np.zeros(int(2.1*SR))
    for q,d,f in((.02,.13,300),(.28,.12,320),(.52,.13,290),(.86,.75,265)): n=int(d*SR); m=np.arange(n)/SR; fr=f*(1+.16*np.sin(np.pi*m/d))+ (12*np.sin(2*np.pi*14*m) if d>.3 else 0); pon(y,formantes(glot(fr),[(700,140,1.),(1450,240,.8),(2900,500,.28)])*env(n,.025,d*.55,.8),q,.8)
    return y
def cuac():
    y=np.zeros(int(1.4*SR))
    for i,q in enumerate((.02,.34,.62,.88)): d=.17; n=int(d*SR); m=np.arange(n)/SR; pon(y,formantes(glot(235*(1-.25*m/d))+.08*R.normal(size=n),[(1050,150,1.1),(1900,260,.8),(2900,420,.4)])*env(n,.012,.10,.7),q,1-.13*i)
    return y
def arrullo():
    n=int(1.9*SR); m=np.arange(n)/SR; f=330+40*np.sin(2*np.pi*.9*m)+22*np.sin(2*np.pi*17*m); a=(.35+.65*(.5+.5*np.sin(2*np.pi*17*m)))*env(n,.18,.4); return (np.sin(2*np.pi*np.cumsum(f)/SR)+.2*np.sin(4*np.pi*np.cumsum(f)/SR))*a
def gruñiditos(f0=92,n=4,sep=.27):
    y=np.zeros(int((n*sep+.2)*SR))
    for i in range(n): d=.15+.06*R.random(); k=int(d*SR); m=np.arange(k)/SR; g=glot(f0*(1+.22*np.sin(np.pi*m/d)+.06*R.normal()))*(1+.6*np.sin(2*np.pi*41*m))+.16*R.normal(size=k); pon(y,formantes(g,[(290,90,1.2),(880,170,.8),(2100,420,.25)])*env(k,.02,.07,.8),.02+i*sep+.03*R.normal(),.75+.3*R.random())
    return y
def duk():
    y=np.zeros(int(1.3*SR)); t=.02
    for i in range(8): d=.07; k=int(d*SR); m=np.arange(k)/SR; pon(y,formantes(glot(390*(1+.5*m/d)),[(620,120,1.),(1500,260,.5)])*np.sin(np.pi*m/d)**.8,t,.6+.4*np.sin(i)); t+=.105+.03*R.random()+(.13 if i==4 else 0)
    return y
def resoplo():
    n=int(1.1*SR); m=np.arange(n)/SR; x=R.normal(size=n); return banda(x,260,1500)*(np.exp(-((m-.28)/.13)**2)+.55*np.exp(-((m-.80)/.12)**2))
def pasos(dur=1.6,f=8.5):
    y=np.zeros(int(dur*SR)); t=.02; i=0
    while t<dur-.12: n=int(.05*SR); m=np.arange(n)/SR; k=np.sin(2*np.pi*(150*m-500*m*m))*np.exp(-m/.012)+.35*banda(R.normal(size=n),1600,4200)*np.exp(-m/.005); pon(y,k,t,.7+.4*R.random()); t+=(.045 if i%2 else 2/f-.045)*(1+.06*R.normal()); i+=1
    return sala(y,.10)
def cola(dur=1.5,f=4.4): # la cola golpea el piso
    y=np.zeros(int(dur*SR)); t=.03
    while t<dur-.15: n=int(.10*SR); m=np.arange(n)/SR; pon(y,np.sin(2*np.pi*(98*m-160*m*m))*np.exp(-m/.026)+.20*bajo(R.normal(size=n),900)*np.exp(-m/.008),t,.7+.4*R.random()); t+=1/f*(1+.05*R.normal())
    return sala(y,.16)
def choque():
    n=int(.5*SR); m=np.arange(n)/SR; y=banda(R.normal(size=n),700,3800)*np.exp(-m/.014); 
    for i,f in enumerate((1318.5,1760,2637)): pon(y,np.sin(2*np.pi*f*T(.38))*np.exp(-T(.38)/.12),.03+i*.055,.22*np.abs(y).max())
    return y
def trago(): m=T(.22); return np.sin(2*np.pi*(180*m+520*m*m))*np.sin(np.pi*m/.22)**2+.15*bajo(R.normal(size=len(m)),700)*np.sin(np.pi*m/.22)**2
# ---- musica del baile: tema propio, cumbia suave en Re, 100 pulsos por minuto
def nota(f,d,tipo='marimba'):
    m=T(d)
    if tipo=='marimba': return (np.sin(2*np.pi*f*m)+.34*np.sin(2*np.pi*f*3.93*m)*np.exp(-m/.045)+.10*np.sin(2*np.pi*f*9.2*m)*np.exp(-m/.018))*np.exp(-m/.23)*np.clip(m/.002,0,1)
    if tipo=='bajo': return (np.sin(2*np.pi*f*m)+.30*np.sin(4*np.pi*f*m)+.10*np.sin(6*np.pi*f*m))*np.exp(-m/.30)*np.clip(m/.006,0,1)*np.clip((d-m)/.02,0,1)
    k=np.arange(int(SR/f)); b=R.uniform(-1,1,len(k)); y=lfilter([1],np.r_[1,np.zeros(len(k)-1),-.497,-.497],np.r_[b,np.zeros(len(m)-len(b))]) ; return y*np.exp(-m/.5)
def baile():
    P=60/100; dur=P*16; y=np.zeros(int((dur+.6)*SR)); H=lambda n:440*2**((n-69)/12)
    for c in range(8): # guacharaca y tambor
        for q in(0,.5,.75): n=int(.07*SR); m=np.arange(n)/SR; pon(y,banda(R.normal(size=n),3800,9000)*np.exp(-m/(.030 if q==0 else .014)),(c*2+0+q)*P,.085); pon(y,banda(R.normal(size=n),3800,9000)*np.exp(-m/(.030 if q==0 else .014)),(c*2+1+q)*P,.085)
        for q,g in((.0,.9),(1.,.55),(1.5,.7)): m=T(.22); pon(y,np.sin(2*np.pi*(120*m*np.exp(-m*2)+0))*np.exp(-m/.07),(c*2+q)*P,.34*g)
    ac=[(50,62,66,69),(50,62,66,69),(55,62,67,71),(55,62,67,71),(57,61,64,69),(57,61,64,69),(50,62,66,69),(57,61,64,69)]
    for c,(b,*tr) in enumerate(ac):
        for q,n in((0,b-12),(1,b-12+7),(1.5,b)): pon(y,nota(H(n),.42,'bajo'),(c*2+q)*P,.34)
        for q in(.5,1.5):
            for k,n in enumerate(tr): pon(y,nota(H(n),.55,'cuerda'),(c*2+q)*P+k*.008,.060)
    mel=[(0,74,.5),(.5,78,.5),(1,81,1),(2,79,.5),(2.5,78,.5),(3,74,1),(4,76,.5),(4.5,79,.5),(5,83,.75),(5.75,81,.25),(6,79,1),(7,76,1),(8,73,.5),(8.5,76,.5),(9,81,.75),(9.75,79,.25),(10,78,.5),(10.5,76,.5),(11,73,1),(12,74,.5),(12.5,78,.5),(13,81,.5),(13.5,86,.5),(14,85,.5),(14.5,81,.5),(15,86,1)]
    for q,n,d in mel: pon(y,nota(H(n),.7),q*P,.36); pon(y,nota(H(n-12),.6),q*P,.10)
    return sala(y,.10,.30)
S=dict(ronroneo=(ronroneo,.62),gruñe=(gruñido,.6),tomar=(tomar,.6),oler=(oler,.5),lamer=(lamer,.55),mimo_conejo=(dientes,.45),mimo_cobayo=(cobayo,.5),mimo_hamster=(chillidos,.32),mimo_ave=(pajarito,.42),mimo_gallina=(gallina,.5),mimo_pato=(cuac,.45),mimo_paloma=(arrullo,.5),mimo_chancho=(gruñiditos,.6),mimo_huron=(duk,.5),mimo_tortuga=(resoplo,.45),mimo_erizo=(lambda:.75*bajo(ronroneo(2.0),3000)+.06*np.pad(oler(),(0,int(.5*SR)))[:int(2.0*SR)],.5),pasos=(pasos,.5),cola=(cola,.62),choque=(choque,.6),trago=(trago,.5),baile=(baile,.66))
if __name__=='__main__':
    os.makedirs('/tmp/son',exist_ok=True)
    for k,(f,v) in S.items():
        if len(sys.argv)<2 or k in sys.argv[1:]: guarda(k.replace('ñ','n'),f(),v,6 if k=='baile' else 5)
