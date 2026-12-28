import { Ionicons, MaterialCommunityIcons } from '@expo/vector-icons';
import { Image } from 'expo-image';
import { router, useFocusEffect, useLocalSearchParams } from 'expo-router';
import React, { useCallback, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { ActivityIndicator, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { hueplayApi } from '../../../src/api/hueplayApi';
import { useAuth } from '../../../src/auth/AuthProvider';
import { BotonFavorito } from '../../../src/components/hueplay/BotonFavorito';
import { EmptyState } from '../../../src/components/ui/EmptyState';
import { esJuegoDuelo, JUEGOS_CATALOGO, ordenarJuegos } from '../../../src/juego/hueplay/catalogo';
import { rutaDelDesafio } from '../../../src/juego/hueplay/rutas';
import { variantePorJuegoCodigo } from '../../../src/juego/huedoku/motor';
import { HuePlayDesafio, HuePlayDesafiosBandeja } from '../../../src/types/hueplay';
import { radii } from '../../../src/theme/elevation';
import { centeredContent } from '../../../src/theme/layout';
import { fonts, type } from '../../../src/theme/typography';
import { useTheme } from '../../../src/theme/ThemeProvider';
import { hapticLeve, hapticMedio } from '../../../src/utils/haptics';
import { rhAvatarUrl } from '../../../src/utils/media';

/**
 * Bandeja de duelos.
 *
 * Se ordena por lo que hay que hacer, no por fecha: primero los que esperan que
 * juegues, después los que esperan al rival y al final el historial. Una lista
 * cronológica dejaría lo accionable mezclado con lo terminado.
 */
/** Juegos de tablero por turnos: no tienen modo solo, sólo duelo. */
const JUEGOS_SIN_SOLO = ['hueconecta', 'huedamas', 'hueajedrez', 'huereversi', 'huetateti', 'huesoccer', 'huepool'];

export default function DesafiosScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const { user } = useAuth();
  const yoId = user?.userId ?? 0;
  // Se puede llegar con `?juego=X` desde la tarjeta de un juego puntual en
  // el hub de HuePlay — así, entrar a un juego muestra de una tus duelos
  // activos de ESE juego (antes se saltaba directo a "retar", sin mostrar
  // nada de lo que ya tenías en curso).
  const params = useLocalSearchParams<{ juego?: string }>();
  const juegoFijoInicial = JUEGOS_CATALOGO.some((j) => j.codigo === params.juego) ? (params.juego as string) : null;
  const [bandeja, setBandeja] = useState<HuePlayDesafiosBandeja | null>(null);
  const [loading, setLoading] = useState(true);
  const [juegoElegido, setJuegoElegido] = useState<string | null>(juegoFijoInicial);
  // Si se llegó desde la tarjeta de un juego puntual (no desde "Multiplayer
  // / Desafíos" a secas), no tiene sentido mostrar la grilla de los 13
  // juegos para elegir de nuevo — tocar "HueSoccer" en el hub tiene que ir
  // directo a HueSoccer. La grilla queda un toque atrás, por si de verdad
  // quiere cambiar de juego desde acá.
  const [mostrarPicker, setMostrarPicker] = useState(!juegoFijoInicial);
  const [favoritos, setFavoritos] = useState<string[]>([]);

  const cargar = useCallback(() => {
    hueplayApi.desafios().then((res) => {
      if (res.success && res.data) setBandeja(res.data);
      setLoading(false);
    });
    hueplayApi.perfil().then((res) => {
      if (res.success && res.data) setFavoritos(res.data.favoritos ?? []);
    });
  }, []);

  useFocusEffect(useCallback(() => cargar(), [cargar]));

  const onFavoritoCambiar = useCallback((codigo: string, favorito: boolean) => {
    setFavoritos((prev) => {
      if (favorito) return prev.includes(codigo) ? prev : [...prev, codigo];
      return prev.filter((c) => c !== codigo);
    });
  }, []);

  const juegosCatalogoOrdenados = ordenarJuegos(JUEGOS_CATALOGO, favoritos, (j) => j.codigo, (j) => j.titulo);

  const rechazar = async (d: HuePlayDesafio) => {
    hapticMedio();
    const res = await hueplayApi.rechazarDesafio(d.desafioId);
    if (res.success) cargar();
  };

  const jugar = (d: HuePlayDesafio) => {
    hapticLeve();
    router.push(rutaDelDesafio(d) as never);
  };

  /** Practicar solo, sin desafío — sólo los juegos que no están en `JUEGOS_SIN_SOLO`. */
  const jugarSolo = (codigo: string) => {
    hapticLeve();
    const varianteDoku = variantePorJuegoCodigo(codigo);
    if (varianteDoku) {
      router.push({ pathname: '/(app)/hueplay/huedoku', params: { variante: varianteDoku } });
      return;
    }
    const rutas: Record<string, string> = {
      huematch: '/(app)/hueplay/huematch',
      huememo: '/(app)/hueplay/huememo',
      huetrivia: '/(app)/hueplay/huetrivia',
      huezip: '/(app)/hueplay/huezip',
      huepacman: '/(app)/hueplay/huepacman',
      huetetris: '/(app)/hueplay/huetetris',
      huecolumns: '/(app)/hueplay/huecolumns',
    };
    router.push((rutas[codigo] ?? '/(app)/hueplay/huematch') as never);
  };

  /** Con un juego elegido, sólo se muestran SUS duelos — es la lista que pidió ver quien entra a un juego puntual. */
  const filtrar = <T extends { juegoCodigo: string }>(lista: T[]): T[] =>
    juegoElegido ? lista.filter((d) => d.juegoCodigo === juegoElegido) : lista;

  /** Nombre visible del juego, para no mostrar el código crudo. */
  const nombreJuego = (codigo: string) =>
    ({
      huematch: 'HueCrush',
      hueconecta: 'HueConecta',
      huememo: 'HueMemo',
      huetrivia: 'HueTrivia',
      huezip: 'HueZip',
      huedamas: 'HueDamas',
      hueajedrez: 'HueAjedrez',
      huereversi: 'HueReversi',
      huetateti: 'HueTaTeTi',
      huepool: 'HuePool',
      huesoccer: 'HueSoccer',
      huedoku6: 'HueDoku 6x6',
      huedoku9facil: 'HueDoku 9x9 Fácil',
      huedoku9dificil: 'HueDoku 9x9 Difícil',
    })[codigo] ?? codigo;

  /** "Vence en 3h" — sólo tiene sentido en duelos abiertos, no contra la IA. */
  const textoVence = (d: HuePlayDesafio): string | null => {
    if (d.esRivalIA) return null;
    const msRestantes = new Date(d.expiraEn.replace(' ', 'T')).getTime() - Date.now();
    if (msRestantes <= 0) return null;
    const minutos = Math.floor(msRestantes / 60000);
    const texto =
      minutos < 60 ? `${minutos}m` : minutos < 1440 ? `${Math.floor(minutos / 60)}h` : `${Math.floor(minutos / 1440)}d`;
    return t('hueplay.venceEn', { texto });
  };

  const Avatar = ({ d }: { d: HuePlayDesafio }) =>
    d.otro.avatarPath ? (
      <Image source={{ uri: rhAvatarUrl(d.otro.avatarPath) }} style={styles.avatar} contentFit="cover" />
    ) : (
      <View style={[styles.avatar, styles.avatarVacio, { backgroundColor: colors.primarySoft }]}>
        <Ionicons name="person" size={18} color={colors.primary} />
      </View>
    );

  const nombre = (d: HuePlayDesafio) => (d.otro.username ? `@${d.otro.username}` : d.otro.nombreCompleto);

  const miTurno = filtrar(bandeja?.miTurno ?? []);
  const esperando = filtrar(bandeja?.esperando ?? []);
  const terminados = filtrar(bandeja?.terminados ?? []);

  return (
    <ScrollView
      style={{ backgroundColor: colors.background }}
      contentContainerStyle={[styles.contenido, centeredContent]}
    >
      {!mostrarPicker && juegoElegido ? (
        (() => {
          const j = JUEGOS_CATALOGO.find((g) => g.codigo === juegoElegido);
          if (!j) return null;
          return (
            <Pressable
              onPress={() => {
                hapticLeve();
                setMostrarPicker(true);
              }}
              style={[styles.headerJuegoFijo, { borderColor: colors.border, backgroundColor: colors.surface }]}
            >
              <View style={[styles.headerJuegoIcono, { backgroundColor: `${j.color}22` }]}>
                <MaterialCommunityIcons name={j.icono} size={22} color={j.color} />
              </View>
              <Text style={[type.titleSm, { color: colors.text, flex: 1 }]}>{j.titulo}</Text>
              <Text style={{ color: colors.textMuted, fontSize: 12 }}>{t('hueplay.cambiarJuego')}</Text>
            </Pressable>
          );
        })()
      ) : (
        <>
          {/* Elegir juego primero, después qué hacer con él — antes eran 6
              botones angostos en una sola fila (con HueLudo/HueRummy aparte,
              ni entraban) y todos con el mismo ícono de rayo genérico en vez
              del propio de cada juego: con seis nombres largos ahí
              apretados, texto e ícono se superponían. Ahora es una grilla
              que hace wrap, con el mismo ícono/color que ya usa la lista
              principal de HuePlay. */}
          <Text style={[styles.seccion, { color: colors.textMuted, marginTop: 0 }]}>
            {t('hueplay.seleccionarJuego')}
          </Text>
          <View style={styles.juegosGrilla}>
            {juegosCatalogoOrdenados.map((j) => {
              const activo = juegoElegido === j.codigo;
              return (
                <Pressable
                  key={j.codigo}
                  onPress={() => {
                    hapticLeve();
                    setJuegoElegido((cur) => (cur === j.codigo ? null : j.codigo));
                    setMostrarPicker(false);
                  }}
                  style={[
                    styles.juegoBoton,
                    {
                      backgroundColor: activo ? j.color : colors.surface,
                      borderColor: activo ? j.color : colors.border,
                    },
                  ]}
                >
                  <MaterialCommunityIcons name={j.icono} size={16} color={activo ? '#FFFFFF' : j.color} />
                  <Text
                    numberOfLines={1}
                    style={{
                      color: activo ? '#FFFFFF' : colors.text,
                      fontFamily: fonts.bodySemi,
                      fontSize: 12,
                      flexShrink: 1,
                    }}
                  >
                    {j.titulo}
                  </Text>
                  <BotonFavorito
                    juegoCodigo={j.codigo}
                    esFavorito={favoritos.includes(j.codigo)}
                    onCambiar={onFavoritoCambiar}
                    size={14}
                  />
                </Pressable>
              );
            })}
          </View>
        </>
      )}

      {juegoElegido ? (
        (() => {
          const j = JUEGOS_CATALOGO.find((g) => g.codigo === juegoElegido)!;
          return j.esSala ? (
            <View style={styles.accionesFila}>
              <Pressable
                onPress={() => {
                  hapticLeve();
                  router.push(`/(app)/hueplay/sala-crear?juego=${j.codigo}` as never);
                }}
                style={[styles.botonAccion, { backgroundColor: colors.primary }]}
              >
                <Ionicons name="add-circle" size={16} color={colors.primaryText} />
                <Text style={{ color: colors.primaryText, fontFamily: fonts.bodySemi, fontSize: 13 }}>
                  {t('hueplay.sala.crearSala')}
                </Text>
              </Pressable>
              <Pressable
                onPress={() => {
                  hapticLeve();
                  router.push('/(app)/hueplay/sala-unirse' as never);
                }}
                style={[styles.botonAccion, styles.botonAccionOutline, { borderColor: colors.border }]}
              >
                <Ionicons name="key-outline" size={16} color={colors.text} />
                <Text style={{ color: colors.text, fontFamily: fonts.bodySemi, fontSize: 13 }}>
                  {t('hueplay.sala.tenesCodigo')}
                </Text>
              </Pressable>
              <Pressable
                onPress={() => {
                  hapticLeve();
                  router.push(`/(app)/hueplay/salas?juego=${j.codigo}` as never);
                }}
                style={styles.verSalasLink}
              >
                <Text style={{ color: colors.textMuted, fontSize: 12 }}>{t('hueplay.sala.verSalas')}</Text>
              </Pressable>
            </View>
          ) : (
            <View style={styles.accionesFila}>
              <Pressable
                onPress={() => {
                  hapticLeve();
                  router.push({ pathname: '/(app)/hueplay/retar', params: { juego: j.codigo } });
                }}
                style={[styles.botonAccion, { backgroundColor: colors.primary }]}
              >
                <Ionicons name="flash" size={16} color={colors.primaryText} />
                <Text style={{ color: colors.primaryText, fontFamily: fonts.bodySemi, fontSize: 13 }}>
                  {t('hueplay.retar')}
                </Text>
              </Pressable>
              {esJuegoDuelo(j.codigo) ? (
                <>
                  <Pressable
                    onPress={() => {
                      hapticLeve();
                      router.push(`/(app)/hueplay/sala-crear?juego=${j.codigo}` as never);
                    }}
                    style={[styles.botonAccion, styles.botonAccionOutline, { borderColor: colors.border }]}
                  >
                    <Ionicons name="people" size={16} color={colors.text} />
                    <Text style={{ color: colors.text, fontFamily: fonts.bodySemi, fontSize: 13 }}>
                      {t('hueplay.sala.crearSala')}
                    </Text>
                  </Pressable>
                  <Pressable
                    onPress={() => {
                      hapticLeve();
                      router.push(`/(app)/hueplay/torneo-crear?juego=${j.codigo}` as never);
                    }}
                    style={[styles.botonAccion, styles.botonAccionOutline, { borderColor: colors.border }]}
                  >
                    <Ionicons name="trophy-outline" size={16} color={colors.text} />
                    <Text style={{ color: colors.text, fontFamily: fonts.bodySemi, fontSize: 13 }}>
                      {t('hueplay.torneo.crear')}
                    </Text>
                  </Pressable>
                </>
              ) : null}
              {!JUEGOS_SIN_SOLO.includes(j.codigo) ? (
                <Pressable
                  onPress={() => jugarSolo(j.codigo)}
                  style={[styles.botonAccion, styles.botonAccionOutline, { borderColor: colors.border }]}
                >
                  <Ionicons name="play" size={16} color={colors.text} />
                  <Text style={{ color: colors.text, fontFamily: fonts.bodySemi, fontSize: 13 }}>
                    {t('hueplay.match.empezar')}
                  </Text>
                </Pressable>
              ) : null}
              {j.codigo === 'huesoccer' ? (
                <Pressable
                  onPress={() => {
                    hapticLeve();
                    router.push('/(app)/ajustes/huesoccer-skins' as never);
                  }}
                  style={[styles.botonAccion, styles.botonAccionOutline, { borderColor: colors.border }]}
                >
                  <Ionicons name="color-palette-outline" size={16} color={colors.text} />
                  <Text style={{ color: colors.text, fontFamily: fonts.bodySemi, fontSize: 13 }}>
                    {t('hueplay.soccer.skinsTitulo')}
                  </Text>
                </Pressable>
              ) : null}
            </View>
          );
        })()
      ) : null}

      {loading ? (
        <ActivityIndicator color={colors.primary} style={{ marginTop: 30 }} />
      ) : !bandeja || (miTurno.length === 0 && esperando.length === 0 && terminados.length === 0) ? (
        <EmptyState
          icon="flash-outline"
          titulo={t('hueplay.sinDesafios')}
          descripcion={t('hueplay.sinDesafiosDesc')}
        />
      ) : (
        <>
          {miTurno.length > 0 ? (
            <>
              <Text style={[styles.seccion, { color: colors.primary }]}>{t('hueplay.teToca')}</Text>
              {miTurno.map((d) => (
                <View
                  key={d.desafioId}
                  style={[styles.fila, { backgroundColor: colors.surface, borderColor: colors.primary }]}
                >
                  <Avatar d={d} />
                  <View style={{ flex: 1, minWidth: 0 }}>
                    <Text style={{ color: colors.text, fontFamily: fonts.bodySemi }} numberOfLines={1}>
                      {nombre(d)}
                    </Text>
                    <Text style={{ color: colors.textMuted, fontSize: 12 }}>
                      {nombreJuego(d.juegoCodigo)} ·{' '}
                      {d.modo === 'turnos'
                        ? d.movimientos === 0
                          ? t('hueplay.empezasVos')
                          : t('hueplay.conecta.tuTurno')
                        : d.rivalYaJugo
                          ? t('hueplay.yaJugoRival')
                          : t('hueplay.teRetaron')}
                      {textoVence(d) ? ` · ${textoVence(d)}` : ''}
                    </Text>
                  </View>
                  {!d.soyRetador ? (
                    <Pressable accessibilityRole="button" accessibilityLabel={t('common.close')} onPress={() => rechazar(d)} hitSlop={8} style={styles.iconoBoton}>
                      <Ionicons name="close" size={20} color={colors.textMuted} />
                    </Pressable>
                  ) : null}
                  <Pressable onPress={() => jugar(d)} style={[styles.jugar, { backgroundColor: colors.primary }]}>
                    <Text style={{ color: colors.primaryText, fontFamily: fonts.bodySemi, fontSize: 13 }}>
                      {t('hueplay.jugar')}
                    </Text>
                  </Pressable>
                </View>
              ))}
            </>
          ) : null}

          {esperando.length > 0 ? (
            <>
              <Text style={[styles.seccion, { color: colors.textMuted }]}>{t('hueplay.esperando')}</Text>
              {esperando.map((d) => (
                <View
                  key={d.desafioId}
                  style={[styles.fila, { backgroundColor: colors.surface, borderColor: colors.border }]}
                >
                  <Avatar d={d} />
                  <View style={{ flex: 1, minWidth: 0 }}>
                    <Text style={{ color: colors.text, fontFamily: fonts.bodySemi }} numberOfLines={1}>
                      {nombre(d)}
                    </Text>
                    <Text style={{ color: colors.textMuted, fontSize: 12 }}>
                      {nombreJuego(d.juegoCodigo)} ·{' '}
                      {d.modo === 'turnos'
                        ? t('hueplay.conecta.turnoDelRival')
                        : t('hueplay.hicisteN', { n: d.misPuntos ?? 0 })}
                      {textoVence(d) ? ` · ${textoVence(d)}` : ''}
                    </Text>
                  </View>
                  <Ionicons name="hourglass-outline" size={18} color={colors.textMuted} />
                </View>
              ))}
            </>
          ) : null}

          {terminados.length > 0 ? (
            <>
              <Text style={[styles.seccion, { color: colors.textMuted }]}>{t('hueplay.historial')}</Text>
              {terminados.map((d) => {
                const vencido = d.estado === 'expirado';

                // En turnos no hay puntajes que comparar: el resultado sale de
                // `ganadorUserId`, y null con el duelo terminado es empate.
                const gane =
                  d.modo === 'turnos'
                    ? d.ganadorUserId === null
                      ? null
                      : d.ganadorUserId === yoId
                    : d.misPuntos !== null && d.susPuntos !== null
                      ? d.misPuntos === d.susPuntos
                        ? null
                        : d.misPuntos > d.susPuntos
                      : null;
                return (
                  <View
                    key={d.desafioId}
                    style={[styles.fila, { backgroundColor: colors.surface, borderColor: colors.border }]}
                  >
                    <Avatar d={d} />
                    <View style={{ flex: 1, minWidth: 0 }}>
                      <Text style={{ color: colors.text, fontFamily: fonts.bodySemi }} numberOfLines={1}>
                        {nombre(d)}
                      </Text>
                      <Text style={{ color: colors.textMuted, fontSize: 12 }}>
                        {nombreJuego(d.juegoCodigo)} ·{' '}
                        {vencido
                          ? t('hueplay.vencido')
                          : d.modo === 'turnos'
                            ? t('hueplay.conecta.jugadas', { n: d.movimientos })
                            : `${d.misPuntos ?? 0} - ${d.susPuntos ?? 0}`}
                      </Text>
                    </View>
                    {vencido ? null : (
                      <View
                        style={[
                          styles.resultado,
                          {
                            backgroundColor:
                              gane === null ? colors.border : gane ? colors.success : colors.danger,
                          },
                        ]}
                      >
                        <Text style={styles.resultadoTexto}>
                          {gane === null ? '=' : gane ? t('hueplay.g') : t('hueplay.p')}
                        </Text>
                      </View>
                    )}
                  </View>
                );
              })}
            </>
          ) : null}
        </>
      )}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  contenido: { padding: 16, paddingBottom: 32, flexGrow: 1 },
  seccion: { fontSize: 12, fontFamily: fonts.bodySemi, marginTop: 20, marginBottom: 8, textTransform: 'uppercase' },
  // Grilla, no una fila fija: con 8 juegos (6 duelos + Ludo + Rummy) uno
  // solo hace wrap sin achicar el texto ni superponer el ícono.
  juegosGrilla: { flexDirection: 'row', flexWrap: 'wrap', gap: 8, marginBottom: 4 },
  headerJuegoFijo: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    borderWidth: 1,
    borderRadius: radii.lg,
    padding: 12,
    marginBottom: 4,
  },
  headerJuegoIcono: { width: 40, height: 40, borderRadius: 20, alignItems: 'center', justifyContent: 'center' },
  juegoBoton: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    borderWidth: 1,
    borderRadius: radii.pill,
    paddingVertical: 10,
    paddingHorizontal: 14,
    minWidth: '31%',
    justifyContent: 'center',
  },
  accionesFila: { flexDirection: 'row', alignItems: 'center', gap: 10, marginTop: 12, flexWrap: 'wrap' },
  botonAccion: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 6,
    borderRadius: radii.pill,
    paddingVertical: 12,
    paddingHorizontal: 18,
  },
  botonAccionOutline: { backgroundColor: 'transparent', borderWidth: 1 },
  verSalasLink: { paddingVertical: 8, paddingHorizontal: 4 },
  fila: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    borderWidth: 1,
    borderRadius: radii.lg,
    padding: 12,
    marginBottom: 8,
  },
  avatar: { width: 40, height: 40, borderRadius: 20 },
  avatarVacio: { alignItems: 'center', justifyContent: 'center' },
  jugar: { borderRadius: radii.pill, paddingHorizontal: 16, paddingVertical: 8 },
  iconoBoton: { padding: 4 },
  resultado: { width: 26, height: 26, borderRadius: 13, alignItems: 'center', justifyContent: 'center' },
  resultadoTexto: { color: '#fff', fontFamily: fonts.bodyBold, fontSize: 12 },
});
