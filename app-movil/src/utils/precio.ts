/**
 * "$1.500" o "$1.500,50": con centavos sólo si los hay, y siempre los dos.
 * Con toLocaleString() a secas 1500.5 se veía "1,500.5" o "1.500,5" según el
 * idioma del teléfono.
 */
export function formatoPesos(monto: number): string {
  const [entero, decimales] = Math.abs(monto).toFixed(2).split('.');
  const conMiles = entero!.replace(/\B(?=(\d{3})+(?!\d))/g, '.');
  return `${monto < 0 ? '−' : ''}$${conMiles}${decimales === '00' ? '' : `,${decimales}`}`;
}
