import { MaterialCommunityIcons } from '@expo/vector-icons';
import React from 'react';
import { StyleSheet, View } from 'react-native';
import { SimboloLudoRoyal } from '../../types/hueplay';
import { DadoQueRueda } from '../comun/DadoQueRueda';

type Props = {
  simbolo: SimboloLudoRoyal | null;
  tirando: boolean;
  tamano?: number;
  color: string;
};

/** Corona en dorado, pluma en celeste — cada símbolo con su propio color de
 * cara en vez del mismo ícono monocromo del color del jugador: así se
 * distinguen de un vistazo, como las caras pintadas del dado físico. */
const TEMA: Record<'corona' | 'pluma', { icono: 'crown' | 'feather'; tinte: string; halo: string }> = {
  corona: { icono: 'crown', tinte: '#B8860B', halo: 'rgba(255,215,0,0.28)' },
  pluma: { icono: 'feather', tinte: '#2E7D9A', halo: 'rgba(94,196,224,0.28)' },
};

const CARAS: SimboloLudoRoyal[] = ['corona', 'pluma', 'vacio'];

/** El dado de símbolos: rueda igual que el de números, con corona, pluma o blanco. */
export function DadoSimbolo({ simbolo, tirando, tamano = 56, color }: Props) {
  return (
    <DadoQueRueda
      tirando={tirando}
      tamano={tamano}
      color={color}
      cara={(rueda) => {
        const s = rueda !== null ? CARAS[rueda % 3] : simbolo;
        const tema = s === 'corona' || s === 'pluma' ? TEMA[s] : null;
        return tema ? (
          <View style={[styles.halo, { width: tamano * 0.68, height: tamano * 0.68, borderRadius: tamano, backgroundColor: tema.halo }]}>
            <MaterialCommunityIcons name={tema.icono} size={tamano * 0.48} color={tema.tinte} />
          </View>
        ) : null;
      }}
    />
  );
}

const styles = StyleSheet.create({
  halo: { alignItems: 'center', justifyContent: 'center' },
});
