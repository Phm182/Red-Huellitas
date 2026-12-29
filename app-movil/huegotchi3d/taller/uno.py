import sys; from perro import perro; from exporta import *; import formas,colores
D='/home/claude/g3d/demo/animales/'; os.makedirs(D,exist_ok=True)
for k in sys.argv[2].split(','):
    T_=getattr(formas,sys.argv[1]); b,pe=T_[k]; exportar(perro(b),pe,getattr(colores,sys.argv[1]+'C')[k],D+k+'.json')
