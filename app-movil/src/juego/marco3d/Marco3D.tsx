import { router, useFocusEffect } from 'expo-router';
import { StatusBar } from 'expo-status-bar';
import React, { useCallback, useEffect, useRef, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { BackHandler, StyleSheet, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { WebView, type WebViewMessageEvent } from 'react-native-webview';
import { apiBaseUrl } from '../../api/client';
import { EmptyState } from '../../components/ui/EmptyState';
import { esPedido, type MarcoProps, resolver } from './puente';

const ESPERA_MS = 30000;

/** Un juego 3D del sitio a pantalla completa. Se publica al lado de /inc. */
export function Marco3D(props: MarcoProps) {
  const { juego, mascotaId } = props;
  const { t } = useTranslation();
  const insets = useSafeAreaInsets();
  const web = useRef<WebView>(null);
  const [falla, setFalla] = useState(false);
  const [claro, setClaro] = useState(false);
  const [vuelta, setVuelta] = useState(0);
  const arranco = useRef(false);
  const caidas = useRef(0);
  const url = `${apiBaseUrl().replace(/\/inc$/, '')}/${juego}/index.html`;
  const origen = url.match(/^https?:\/\/[^/]+/)?.[0] ?? url;

  const mandar = useCallback(
    (m: object) => {
      web.current?.injectJavaScript(`window.${juego}Recibir&&window.${juego}Recibir(${JSON.stringify(m)});true;`);
    },
    [juego]
  );
  const avisar = useCallback((que: string) => mandar({ [juego]: 1, que }), [juego, mandar]);

  const onMessage = async (e: WebViewMessageEvent) => {
    if (e.nativeEvent.url && !e.nativeEvent.url.startsWith(origen)) return;
    let m: unknown;
    try {
      m = JSON.parse(e.nativeEvent.data);
    } catch {
      return;
    }
    if (!esPedido(juego, m)) return;
    arranco.current = true;
    const r = await resolver(props, m, {
      mascotaId,
      arriba: insets.top,
      abajo: insets.bottom,
      volver: () => router.back(),
      falla: () => setFalla(true),
      barra: setClaro,
    });
    if (r) mandar(r);
  };

  // El botón de atrás del teléfono primero cierra lo que esté abierto en el juego.
  // Y si se abre otra pantalla encima, el juego descansa hasta que se vuelve.
  useFocusEffect(
    useCallback(() => {
      if (arranco.current) avisar('foco');
      const sub = BackHandler.addEventListener('hardwareBackPress', () => {
        if (falla || !arranco.current) return false;
        avisar('atras');
        return true;
      });
      return () => {
        sub.remove();
        if (arranco.current) avisar('pausa');
      };
    }, [avisar, falla])
  );

  // Si en un rato no dio señales, no hay red o algo se cortó: mejor avisar que dejar la pantalla vacía.
  useEffect(() => {
    if (falla) return;
    const reloj = setTimeout(() => {
      if (!arranco.current) setFalla(true);
    }, ESPERA_MS);
    return () => clearTimeout(reloj);
  }, [falla, vuelta]);

  const reintentar = () => {
    arranco.current = false;
    setClaro(false);
    setFalla(false);
    setVuelta((v) => v + 1);
  };

  // El sistema puede cerrar el WebView si al teléfono le falta memoria: se reabre, pero no para siempre.
  const seCayo = () => {
    caidas.current += 1;
    if (caidas.current > 2) setFalla(true);
    else reintentar();
  };

  if (falla) {
    return (
      <View style={styles.centro}>
        <EmptyState
          icon="cloud-offline-outline"
          titulo={t('juego.sinConexion')}
          accionLabel={t('common.retry')}
          onAccion={reintentar}
        />
      </View>
    );
  }

  return (
    <>
      <StatusBar style={claro ? 'light' : 'dark'} />
      <WebView
        key={vuelta}
        ref={web}
        source={{ uri: url }}
        originWhitelist={[origen]}
        onMessage={onMessage}
        onError={() => setFalla(true)}
        onHttpError={(e) => {
          if (e.nativeEvent.url.startsWith(url)) setFalla(true);
        }}
        onRenderProcessGone={seCayo}
        onContentProcessDidTerminate={seCayo}
        mediaPlaybackRequiresUserAction={false}
        allowsInlineMediaPlayback
        domStorageEnabled
        setSupportMultipleWindows={false}
        overScrollMode="never"
        bounces={false}
        textZoom={100}
        style={styles.web}
      />
    </>
  );
}

const styles = StyleSheet.create({
  web: { flex: 1, backgroundColor: '#fffaf2' },
  centro: { flex: 1, justifyContent: 'center' },
});
