import { router, useFocusEffect } from 'expo-router';
import React, { useCallback, useEffect, useRef, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { apiBaseUrl } from '../../api/client';
import { EmptyState } from '../../components/ui/EmptyState';
import { esPedido, type MarcoProps, resolver } from './puente';

const ESPERA_MS = 30000;

/** Versión web: el mismo juego en un iframe que ocupa toda la columna. */
export function Marco3D(props: MarcoProps) {
  const { juego, titulo } = props;
  const { t } = useTranslation();
  const marco = useRef<HTMLIFrameElement>(null);
  const arranco = useRef(false);
  const [falla, setFalla] = useState(false);
  const url = `${apiBaseUrl().replace(/\/inc$/, '')}/${juego}/index.html`;
  const ultimo = useRef(props);
  ultimo.current = props;

  useEffect(() => {
    if (falla) return;
    const origen = new URL(url, window.location.href).origin;
    arranco.current = false;
    const oir = async (e: MessageEvent) => {
      if (e.source !== marco.current?.contentWindow || e.origin !== origen || !esPedido(juego, e.data)) return;
      arranco.current = true;
      const r = await resolver(ultimo.current, e.data, {
        mascotaId: ultimo.current.mascotaId,
        arriba: 0,
        abajo: 0,
        volver: () => (router.canGoBack() ? router.back() : router.replace('/(app)/hueplay' as never)),
        falla: () => setFalla(true),
      });
      if (r) marco.current?.contentWindow?.postMessage(r, origen);
    };
    const reloj = setTimeout(() => {
      if (!arranco.current) setFalla(true);
    }, ESPERA_MS);
    window.addEventListener('message', oir);
    return () => {
      clearTimeout(reloj);
      window.removeEventListener('message', oir);
    };
  }, [falla, juego, url]);

  // Si se abre otra pantalla encima, el juego descansa hasta que se vuelve.
  useFocusEffect(
    useCallback(() => {
      const avisar = (que: string) => {
        if (arranco.current) marco.current?.contentWindow?.postMessage({ [juego]: 1, que }, new URL(url, window.location.href).origin);
      };
      avisar('foco');
      return () => avisar('pausa');
    }, [juego, url])
  );

  if (falla) {
    return (
      <EmptyState
        icon="cloud-offline-outline"
        titulo={t('juego.sinConexion')}
        accionLabel={t('common.retry')}
        onAccion={() => setFalla(false)}
      />
    );
  }

  return (
    <iframe
      ref={marco}
      src={url}
      title={titulo}
      allow="autoplay"
      style={{ flex: 1, width: '100%', height: '100%', border: 0, display: 'block', background: '#fffaf2' }}
    />
  );
}
