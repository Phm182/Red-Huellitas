import React from 'react';
import { PiezaQueSale } from '../comun/volumen';
import { FiguraAjedrez, TipoPieza } from './FiguraAjedrez';

type Props = {
  fila: number;
  col: number;
  lado: 1 | 2;
  tipo: TipoPieza;
  tamano: number;
  /** Se llama cuando termina de salir — recién ahí el caller la saca del árbol. */
  onTerminada: () => void;
};

/** Una pieza que se está comiendo. */
export function PiezaComida({ lado, tipo, tamano, ...resto }: Props) {
  return (
    <PiezaQueSale tamano={tamano} {...resto}>
      <FiguraAjedrez tipo={tipo} lado={lado} tamano={tamano * 0.94} />
    </PiezaQueSale>
  );
}
