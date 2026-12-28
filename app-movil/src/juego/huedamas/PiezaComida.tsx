import React from 'react';
import { Disco, PiezaQueSale } from '../comun/volumen';
import { COLOR_FICHA_DAMAS } from './PiezaDamas';

type Props = {
  fila: number;
  col: number;
  lado: 1 | 2;
  tamano: number;
  /** Se llama cuando termina de salir — recién ahí el caller la saca del árbol. */
  onTerminada: () => void;
};

/** Una ficha que se está comiendo. */
export function PiezaComida({ lado, tamano, ...resto }: Props) {
  return (
    <PiezaQueSale tamano={tamano} {...resto}>
      <Disco color={COLOR_FICHA_DAMAS[lado]} tamano={tamano} />
    </PiezaQueSale>
  );
}
