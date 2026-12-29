# Tres temas propios en bucle para HueSociety: casa, villa y carrera. Salen un poco mas largos que la vuelta para que el corte no se note.
import sys; sys.argv=['x','__nada__']; sys.path.insert(0,'/home/claude/g3d/taller'); from sonidos import *
H=lambda n:440*2**((n-69)/12)
def silbido(f,d):
    m=np.arange(int(SR*d))/SR; v=1+.006*np.sin(2*np.pi*5.4*m)*np.clip((m-.12)/.2,0,1); y=np.sin(2*np.pi*np.cumsum(f*v)/SR)+.10*np.sin(4*np.pi*np.cumsum(f*v)/SR); return y*np.clip(m/.045,0,1)*np.clip((d-m)/.09,0,1)*(.85+.15*np.sin(2*np.pi*5.4*m))
def bombo(): m=np.arange(int(.22*SR))/SR; return np.sin(2*np.pi*(52*m+18*(1-np.exp(-m/.022))))*np.exp(-m/.075)
def escob(d=.05): m=np.arange(int(.12*SR))/SR; return banda(R.normal(size=len(m)),2500,9500)*np.exp(-m/d)
def tema(P,n,acordes,mel,bajo_,ras,bat,voz_='marimba',vm=.34,va=.055):
    dur=P*n; y=np.zeros(int((dur+1.6)*SR))
    for c,(b,*tr) in enumerate(acordes):
        L=n/len(acordes); t0=c*L
        for q,k in bajo_: 
            if q<L: pon(y,nota(H(b-12+k),.5,'bajo'),(t0+q)*P,.32)
        for q in ras:
            if q<L:
                for k,m in enumerate(tr if (q*2)%2==0 else tr[::-1]): pon(y,nota(H(m),.6,'cuerda'),(t0+q)*P+k*.010,va*(1 if q%1==0 else .72))
    for q,m,d in mel: pon(y,silbido(H(m),max(.12,d*P*.94)) if voz_=='silbido' else nota(H(m),.7),q*P,vm*(.42 if voz_=='silbido' else 1)); pon(y,nota(H(m-12),.5),q*P,vm*.20)
    for q,k in bat: 
        for v in range(int(n//4)): pon(y,bombo() if k=='b' else escob(.05 if k=='s' else .016),(v*4+q)*P,.42 if k=='b' else .10 if k=='s' else .055)
    N=int(dur*SR); y[:len(y)-N]+=y[N:]; y=y[:N]; y=np.r_[y,y[:int(.5*SR)]]; return y/np.abs(y).max()*.8,dur
F,C_,G,Am,Dm,Bb,D_,A_,Bm,Em=(53,60,65,69,72),(48,60,64,67,72),(55,59,62,67,71),(57,60,64,69,72),(50,62,65,69,74),(58,58,62,65,70),(50,62,66,69,74),(57,61,64,69,73),(59,62,66,71,74),(52,59,64,67,71)
casa=tema(60/82,32,[F,Dm,Bb,C_,F,Am,Bb,C_],[(0,72,1),(1.5,74,.5),(2,77,1.5),(4,76,.5),(4.5,74,.5),(5,72,2),(8,70,1),(9.5,72,.5),(10,74,1.5),(12,72,3),(16,77,1),(17.5,76,.5),(18,74,1),(19,72,1),(20,76,1),(21,72,2),(24,74,.5),(24.5,77,.5),(25,81,1.5),(26.5,79,.5),(27,77,1),(28,79,1.5),(29.5,76,.5),(30,72,2)],[(0,0),(2,7)],[0,1.5,2,3,3.5],[(0,'h'),(1,'h'),(2,'h'),(3,'h')],vm=.30,va=.050)
villa=tema(60/116,32,[C_,F,C_,G,Am,F,G,C_],[(0,76,.75),(.75,79,.25),(1,84,1),(2,83,.5),(2.5,79,.5),(3,81,1),(4,81,.5),(4.5,77,.5),(5,72,1),(6,77,1),(7,81,1),(8,79,.75),(8.75,76,.25),(9,72,1),(10,76,.5),(10.5,79,.5),(11,76,1),(12,74,1.5),(13.5,76,.5),(14,79,2),(16,81,.75),(16.75,84,.25),(17,88,1),(18,86,.5),(18.5,84,.5),(19,81,1),(20,84,.5),(20.5,81,.5),(21,77,1),(22,81,1),(23,84,1),(24,83,.5),(24.5,86,.5),(25,83,.5),(25.5,79,.5),(26,81,.5),(26.5,83,.5),(27,86,1),(28,84,1.5),(29.5,79,.5),(30,84,1.5)],[(0,0),(1,7),(2,0),(3,7)],[.5,1.5,2.5,3.5],[(0,'b'),(2,'b'),(1,'s'),(3,'s'),(.5,'h'),(1.5,'h'),(2.5,'h'),(3.5,'h')],'silbido',vm=.40)
car=tema(60/148,32,[D_,D_,G,A_,Bm,G,A_,D_],[(0,74,.5),(.5,78,.5),(1,81,.5),(1.5,78,.5),(2,86,1),(3,81,.5),(3.5,83,.5),(4,81,.5),(4.5,78,.5),(5,74,1),(6,76,.5),(6.5,78,.5),(7,81,1),(8,83,.5),(8.5,79,.5),(9,74,.5),(9.5,79,.5),(10,83,1),(11,86,1),(12,85,.5),(12.5,81,.5),(13,76,.5),(13.5,81,.5),(14,85,1.5),(16,86,.5),(16.5,83,.5),(17,78,.5),(17.5,83,.5),(18,86,.5),(18.5,90,.5),(19,86,1),(20,88,.5),(20.5,86,.5),(21,83,.5),(21.5,79,.5),(22,83,1),(23,86,1),(24,85,.5),(24.5,88,.5),(25,85,.5),(25.5,81,.5),(26,79,.5),(26.5,78,.5),(27,76,1),(28,74,.5),(28.5,78,.5),(29,81,.5),(29.5,86,.5),(30,86,1.5)],[(q/2,0 if q%4<2 else (7 if q%4==2 else 12)) for q in range(8)],[.5,1.5,2.5,3.5],[(0,'b'),(1,'s'),(2,'b'),(2.5,'b'),(3,'s')]+[(q/2,'h') for q in range(8)],vm=.32)
import os; os.makedirs('/tmp/son',exist_ok=True)
for n,(y,d) in(('t_casa',casa),('t_villa',villa),('t_carrera',car)):
    import wave,subprocess; f=f'/tmp/son/{n}.wav'; w=wave.open(f,'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(sala(y,.10,.22)[:len(y)],-1,1)*32000).astype('<i2').tobytes()); w.close(); o=f'/home/claude/g3d/soc_son/{n}.mp3'; os.makedirs('/home/claude/g3d/soc_son',exist_ok=True); subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f,'-c:a','libmp3lame','-q:a','6',o],check=True); print(n,'vuelta',round(d,4),'s',os.path.getsize(o)//1024,'KB pico',round(float(np.abs(y).max()),2))
