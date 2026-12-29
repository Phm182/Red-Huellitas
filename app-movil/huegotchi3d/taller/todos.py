import sys,traceback; from bichos import hacer as perro; from exporta import *; import formas,colores
D='/home/claude/g3d/demo/animales/'; T_=getattr(formas,sys.argv[1]); C_=getattr(colores,sys.argv[1]+'C'); ks=sys.argv[2].split(',') if len(sys.argv)>2 else list(T_)
for k in ks:
    try: b,pe=T_[k]; exportar(perro(b),pe,C_[k],D+k+'.json')
    except Exception: print(k,'ERROR',traceback.format_exc()[-600:],flush=True)
print('FIN',flush=True)
