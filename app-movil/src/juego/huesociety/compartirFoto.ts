import { File, Paths } from 'expo-file-system';
import * as Sharing from 'expo-sharing';

/**
 * Abre el menú de compartir del teléfono con la foto que sacó el juego: desde
 * ahí se guarda o se manda. `foto` es una imagen JPEG en `data:…;base64,`.
 */
export async function compartirFoto(foto: string, nombre: string): Promise<{ ok: boolean }> {
  const base64 = foto.match(/^data:image\/jpeg;base64,([A-Za-z0-9+/=]+)$/)?.[1];
  if (!base64 || !(await Sharing.isAvailableAsync())) return { ok: false };
  const limpio = nombre.replace(/[^\w-]+/g, '-').replace(/-?jpg$/, '').slice(0, 60) || 'foto';
  try {
    const archivo = new File(Paths.cache, `${limpio}.jpg`);
    archivo.create({ overwrite: true });
    archivo.write(base64, { encoding: 'base64' });
    await Sharing.shareAsync(archivo.uri, { mimeType: 'image/jpeg', UTI: 'public.jpeg', dialogTitle: nombre });
    return { ok: true };
  } catch {
    return { ok: false };
  }
}
