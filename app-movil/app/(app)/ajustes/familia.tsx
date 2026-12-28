import { useFocusEffect } from 'expo-router';
import React, { useCallback, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { ScrollView, StyleSheet, Text, View } from 'react-native';
import { familiaApi } from '../../../src/api/familiaApi';
import { AppButton } from '../../../src/components/AppButton';
import { AppInput } from '../../../src/components/AppInput';
import { SkeletonList } from '../../../src/components/ui/Skeleton';
import { centeredContent } from '../../../src/theme/layout';
import { useTheme } from '../../../src/theme/ThemeProvider';
import { ChatAutorizacion, PersonaMini, Tutela, TutelaListado } from '../../../src/types';
import { confirmar } from '../../../src/utils/confirmModal';

const nombreDe = (p: PersonaMini) => (p.usuario ? `${p.nombre} (@${p.usuario})` : p.nombre);

/**
 * Vínculo familiar: el menor de 13 y su adulto responsable se vinculan acá, y
 * el adulto decide con quién puede chatear.
 */
export default function FamiliaScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const [datos, setDatos] = useState<TutelaListado | null>(null);
  const [chats, setChats] = useState<ChatAutorizacion[]>([]);
  const [usuario, setUsuario] = useState('');
  const [busy, setBusy] = useState<string | null>(null);
  const [mensaje, setMensaje] = useState<{ texto: string; error: boolean } | null>(null);

  const cargar = useCallback(async () => {
    const [resT, resC] = await Promise.all([familiaApi.listar(), familiaApi.chats()]);
    if (resT.success && resT.data) setDatos(resT.data);
    else setMensaje({ texto: resT.message, error: true });
    if (resC.success && resC.data) setChats(resC.data.items);
  }, []);

  useFocusEffect(
    useCallback(() => {
      void cargar();
    }, [cargar])
  );

  const accion = async (clave: string, fn: () => Promise<{ success: boolean; message: string }>) => {
    setBusy(clave);
    setMensaje(null);
    const res = await fn();
    setBusy(null);
    setMensaje({ texto: res.message, error: !res.success });
    if (res.success) await cargar();
    return res.success;
  };

  if (!datos) {
    return mensaje ? (
      <Text style={{ color: colors.danger, padding: 20 }}>{mensaje.texto}</Text>
    ) : (
      <SkeletonList cantidad={3} />
    );
  }

  const { yo } = datos;
  const vigentes = datos.items.filter((i) => i.estado !== 'rechazada' && i.estado !== 'revocada');
  const muestraFormulario = !yo.esMenor || !vigentes.some((i) => i.soyMenor);

  const onSolicitar = async () => {
    const ok = await accion('solicitar', () => familiaApi.solicitar(usuario.trim(), yo.esMenor ? 'menor' : 'tutor'));
    if (ok) setUsuario('');
  };

  const onRevocar = async (tutela: Tutela) => {
    const seguro = await confirmar({
      titulo: t('familia.bajaTitulo'),
      mensaje: t('familia.bajaTexto'),
      textoConfirmar: t('familia.baja'),
      textoCancelar: t('common.cancel'),
      destructivo: true,
    });
    if (seguro) await accion(`t${tutela.tutelaId}`, () => familiaApi.revocar(tutela.tutelaId));
  };

  const tarjeta = [styles.tarjeta, { borderColor: colors.border, backgroundColor: colors.surface }];

  return (
    <ScrollView
      keyboardShouldPersistTaps="handled"
      contentContainerStyle={[styles.contenedor, centeredContent, { backgroundColor: colors.background }]}
    >
      <Text style={{ color: colors.textMuted, lineHeight: 20, marginBottom: 16 }}>
        {yo.esMenor ? t('familia.ayudaMenor') : t('familia.ayudaAdulto')}
      </Text>

      {mensaje ? (
        <Text style={{ color: mensaje.error ? colors.danger : colors.success, marginBottom: 12 }}>{mensaje.texto}</Text>
      ) : null}

      {vigentes.map((i) => (
        <View key={i.tutelaId} style={tarjeta}>
          <Text style={{ color: colors.textMuted, fontSize: 12 }}>
            {i.soyMenor ? t('familia.adulto') : t('familia.menor')}
          </Text>
          <Text style={{ color: colors.text, fontWeight: '700', marginTop: 2 }}>
            {nombreDe(i.soyMenor ? i.tutor : i.menor)}
          </Text>
          <Text style={{ color: i.estado === 'aceptada' ? colors.success : colors.warning, marginTop: 6 }}>
            {t(`familia.estado_${i.estado}`)}
          </Text>
          {i.puedoResolver ? (
            <View style={styles.acciones}>
              <AppButton
                label={t('familia.aceptar')}
                loading={busy === `t${i.tutelaId}`}
                onPress={() => void accion(`t${i.tutelaId}`, () => familiaApi.resolver(i.tutelaId, 'aceptar'))}
                style={{ flex: 1 }}
              />
              <AppButton
                label={t('familia.rechazar')}
                variant="secondary"
                disabled={busy !== null}
                onPress={() => void accion(`t${i.tutelaId}`, () => familiaApi.resolver(i.tutelaId, 'rechazar'))}
                style={{ flex: 1 }}
              />
            </View>
          ) : null}
          {i.estado === 'aceptada' || i.estado === 'en_revision' ? (
            <AppButton
              label={t('familia.baja')}
              variant="ghost"
              disabled={busy !== null}
              onPress={() => void onRevocar(i)}
              style={{ marginTop: 8 }}
            />
          ) : null}
        </View>
      ))}

      {muestraFormulario ? (
        <View style={tarjeta}>
          <Text style={{ color: colors.text, fontWeight: '700', marginBottom: 10 }}>
            {yo.esMenor ? t('familia.vincularAdulto') : t('familia.vincularMenor')}
          </Text>
          <AppInput
            value={usuario}
            onChangeText={setUsuario}
            placeholder={t('familia.placeholder')}
            autoCapitalize="none"
            autoCorrect={false}
          />
          <AppButton
            label={t('familia.enviar')}
            loading={busy === 'solicitar'}
            disabled={usuario.trim() === ''}
            onPress={() => void onSolicitar()}
            style={{ marginTop: 10 }}
          />
        </View>
      ) : null}

      {chats.length > 0 ? (
        <>
          <Text style={[styles.seccion, { color: colors.text }]}>{t('familia.chats')}</Text>
          {chats.map((c) => (
            <View key={`${c.conversacionId}-${c.menor.userId}`} style={tarjeta}>
              <Text style={{ color: colors.text }}>
                {t('familia.chatEntre', { menor: c.menor.nombre, otro: nombreDe(c.otro) })}
              </Text>
              <Text style={{ color: colors.textMuted, fontSize: 13, marginTop: 4 }}>
                {t(`familia.chat_${c.estado}`)}
              </Text>
              <View style={styles.acciones}>
                {c.estado !== 'autorizada' ? (
                  <AppButton
                    label={t('familia.autorizar')}
                    loading={busy === `c${c.conversacionId}`}
                    onPress={() =>
                      void accion(`c${c.conversacionId}`, () => familiaApi.resolverChat(c.conversacionId, 'autorizar'))
                    }
                    style={{ flex: 1 }}
                  />
                ) : null}
                {c.estado !== 'bloqueada' ? (
                  <AppButton
                    label={t('bloqueo.bloquear')}
                    variant="secondary"
                    disabled={busy !== null}
                    onPress={() =>
                      void accion(`c${c.conversacionId}`, () => familiaApi.resolverChat(c.conversacionId, 'bloquear'))
                    }
                    style={{ flex: 1 }}
                  />
                ) : null}
              </View>
            </View>
          ))}
        </>
      ) : null}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  contenedor: { flexGrow: 1, padding: 16, paddingBottom: 40 },
  tarjeta: { borderWidth: 1, borderRadius: 12, padding: 16, marginBottom: 12 },
  acciones: { flexDirection: 'row', gap: 10, marginTop: 12 },
  seccion: { fontWeight: '700', fontSize: 16, marginTop: 12, marginBottom: 10 },
});
