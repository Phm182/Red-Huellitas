<?php
/**
 * HueTrivia: preguntas de animales que se arman en el momento.
 *
 * Tres cosas que definen el diseño:
 *
 * 1. **No hay preguntas guardadas.** Cada partida combina los hechos de
 *    `trivia_datos.php` (gestaciones, razas, alimentos, plantas, afirmaciones).
 *    La semilla decide todo, así que en un duelo los dos reciben lo mismo,
 *    cada uno en su idioma, sin guardar nada.
 *
 * 2. **No se adivina por la forma.** Las cuatro opciones son siempre del mismo
 *    tipo (cuatro números, cuatro razas, cuatro frases de largo parecido) y
 *    entre valores cercanos, no uno razonable y tres absurdos.
 *
 * 3. **La respuesta correcta nunca sale del servidor** hasta corregir: el
 *    cliente manda la posición que tocó y corrige `trivia_responder`.
 */
require_once __DIR__ . '/trivia_datos.php';

/** Preguntas por partida. */
const RH_TRIVIA_PREGUNTAS = 10;

/** Segundos por pregunta. */
const RH_TRIVIA_SEGUNDOS = 15;

/** Idioma efectivo: el pedido si está cargado, si no español. */
function rh_trivia_idioma(mysqli $conn, string $pedido): string
{
    $pedido = strtolower(substr($pedido, 0, 2));
    return in_array($pedido, RH_TRIVIA_IDIOMAS, true) ? $pedido : 'es';
}

/**
 * Azar repetible: la misma semilla da siempre la misma secuencia, en cualquier
 * versión de PHP (por eso no `mt_srand`, que además es global).
 */
final class RhTriviaAzar
{
    private int $n = 0;

    public function __construct(private int $semilla)
    {
    }

    /** Entero entre 0 y $tope - 1. */
    public function hasta(int $tope): int
    {
        return hexdec(substr(md5($this->semilla . '#' . $this->n++), 0, 12)) % $tope;
    }

    public function de(array $lista): mixed
    {
        return $lista[$this->hasta(count($lista))];
    }

    public function mezclar(array $lista): array
    {
        $lista = array_values($lista);
        for ($i = count($lista) - 1; $i > 0; $i--) {
            $j = $this->hasta($i + 1);
            [$lista[$i], $lista[$j]] = [$lista[$j], $lista[$i]];
        }
        return $lista;
    }

    /** $n elementos distintos. */
    public function varios(array $lista, int $n): array
    {
        return array_slice($this->mezclar($lista), 0, $n);
    }
}

/** El texto de una fila en un idioma. */
function rh_trivia_t(string $fila, int $idioma): string
{
    return explode('|', $fila)[$idioma];
}

function rh_trivia_num(float $v, int $idioma, int $decimales = -1): string
{
    if ($decimales < 0) {
        $decimales = $v >= 10 || floor($v) === $v ? 0 : ($v < 1 ? 2 : 1);
    }
    // El punto decimal sólo lo usan inglés, japonés, coreano y chino.
    $coma = in_array(RH_TRIVIA_IDIOMAS[$idioma], ['en', 'ja', 'ko', 'zh'], true) ? '.' : ',';
    $n = number_format($v, $decimales, $coma, '');
    return $decimales === 2 ? rtrim(rtrim($n, '0'), '.,') : $n;
}

function rh_trivia_valor(string $medida, float $v, int $idioma): string
{
    $unidad = rh_trivia_t(RH_TRIVIA_MEDIDAS[$medida][1], $idioma);
    return trim(rh_trivia_num($v, $idioma) . ' ' . $unidad);
}

/**
 * Tres valores equivocados pero creíbles. La correcta puede quedar primera,
 * segunda, tercera o cuarta al ordenarlas: si siempre fuera la del medio, se
 * adivinaría sin saber.
 */
function rh_trivia_cercanos(RhTriviaAzar $az, float $real, float $paso, bool $pares = false): array
{
    $abajo = $az->hasta(4);
    $salida = [];
    $v = $real;
    for ($i = 0; $i < $abajo; $i++) {
        $v /= $paso + $az->hasta(20) / 100;
        $salida[] = $v;
    }
    $v = $real;
    for ($i = $abajo; $i < 3; $i++) {
        $v *= $paso + $az->hasta(20) / 100;
        $salida[] = $v;
    }
    return array_map(static fn ($x) => $pares ? 2 * round($x / 2) : round($x), $salida);
}

/** Animales que tienen esa medida, de menor a mayor. */
function rh_trivia_con_medida(string $medida): array
{
    $lista = array_values(array_filter(RH_TRIVIA_ANIMALES, static fn ($a) => isset($a[3][$medida])));
    usort($lista, static fn ($a, $b) => $a[3][$medida] <=> $b[3][$medida]);
    return $lista;
}

/** Hasta $n vecinos en la escala, para comparar cosas parecidas. */
function rh_trivia_vecinos(RhTriviaAzar $az, array $lista, int $n, int $ventana): array
{
    $desde = $az->hasta(max(1, count($lista) - $ventana + 1));
    return $az->varios(array_slice($lista, $desde, $ventana), $n);
}

/**
 * Arma una pregunta del tipo pedido, o null si ese sorteo no sirvió (por
 * ejemplo, dos animales empatados).
 *
 * @return array{texto:string,opciones:string[],explicacion:string}|null
 *         la primera opción es siempre la correcta; se mezclan después.
 */
function rh_trivia_armar(RhTriviaAzar $az, string $tipo, int $l): ?array
{
    $t = static fn (string $clave, array $datos = []) => strtr(rh_trivia_t(RH_TRIVIA_TEXTOS[$clave], $l), $datos);
    $n = static fn (string $fila) => rh_trivia_t($fila, $l);
    $dosPuntos = RH_TRIVIA_IDIOMAS[$l] === 'fr' ? ' : ' : ': ';

    switch ($tipo) {
        case 'valor_gest':
        case 'valor_incub':
        case 'valor_dien':
            $m = substr($tipo, 6);
            $a = $az->de(rh_trivia_con_medida($m));
            $real = $a[3][$m];
            $paso = ['gest' => 1.35, 'incub' => 1.3, 'dien' => 1.2][$m];
            $valores = array_merge([$real], rh_trivia_cercanos($az, $real, $paso, $m === 'dien'));
            $dato = rh_trivia_valor($m, $real, $l);
            return [
                'texto' => $t('valor', ['{A}' => $n($a[0]), '{M}' => $n(RH_TRIVIA_MEDIDAS[$m][0])]),
                'opciones' => array_map(static fn ($v) => rh_trivia_valor($m, $v, $l), $valores),
                'explicacion' => $n($a[0]) . $dosPuntos . $dato . '.',
            ];

        case 'mayor':
        case 'menor':
        case 'orden':
            $m = $az->de(array_keys(RH_TRIVIA_MEDIDAS));
            [$medida, , $dif] = RH_TRIVIA_MEDIDAS[$m];
            $elegidos = rh_trivia_vecinos($az, rh_trivia_con_medida($m), $tipo === 'orden' ? 3 : 4, 9);
            usort($elegidos, static fn ($a, $b) => $a[3][$m] <=> $b[3][$m]);
            $v = array_map(static fn ($a) => $a[3][$m], $elegidos);
            $explicacion = implode(' · ', array_map(
                static fn ($a) => $n($a[0]) . $dosPuntos . rh_trivia_valor($m, $a[3][$m], $l),
                $elegidos
            ));
            if ($tipo === 'orden') {
                if ($v[1] < $v[0] * $dif || $v[2] < $v[1] * $dif) {
                    return null;
                }
                $nombres = array_map(static fn ($a) => $n($a[0]), $elegidos);
                $otros = $az->varios([[0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]], 3);
                $opciones = array_map(
                    static fn ($o) => implode(' → ', array_map(static fn ($i) => $nombres[$i], $o)),
                    array_merge([[0, 1, 2]], $otros)
                );
            } else {
                // Sólo importa que el ganador le saque diferencia al que sigue.
                if ($tipo === 'mayor' ? $v[3] < $v[2] * $dif : $v[1] < $v[0] * $dif) {
                    return null;
                }
                $orden = $tipo === 'mayor' ? array_reverse($elegidos) : $elegidos;
                $opciones = array_map(static fn ($a) => $n($a[0]), $orden);
            }
            return ['texto' => $t($tipo, ['{M}' => $n($medida)]), 'opciones' => $opciones, 'explicacion' => $explicacion . '.'];

        case 'clase':
        case 'dieta':
            $grupos = $tipo === 'clase' ? RH_TRIVIA_CLASES : RH_TRIVIA_DIETAS;
            $campo = $tipo === 'clase' ? 1 : 2;
            $g = $az->de(array_keys($grupos));
            // Para el grupo se usan los que confunden (delfín, murciélago, anguila…):
            // son los que casi no tienen medidas cargadas. Una cabra sería regalada.
            $lista = $tipo === 'clase'
                ? array_filter(RH_TRIVIA_ANIMALES, static fn ($a) => count($a[3]) <= 3)
                : RH_TRIVIA_ANIMALES;
            $si = array_filter($lista, static fn ($a) => $a[$campo] === $g);
            $no = array_filter($lista, static fn ($a) => $a[$campo] !== $g && $a[$campo] !== '');
            $elegidos = array_merge([$az->de(array_values($si))], $az->varios($no, 3));
            return [
                'texto' => $t($tipo, ['{X}' => $n($grupos[$g])]),
                'opciones' => array_map(static fn ($a) => $n($a[0]), $elegidos),
                'explicacion' => implode(' · ', array_map(
                    static fn ($a) => $n($a[0]) . $dosPuntos . $n($grupos[$a[$campo]]),
                    $elegidos
                )) . '.',
            ];

        case 'toxico':
        case 'apto':
        case 'planta':
            if ($tipo === 'planta') {
                [$malos, $buenos] = [RH_TRIVIA_PLANTAS_TOXICAS, RH_TRIVIA_PLANTAS_APTAS];
                $buscaMalo = $az->hasta(2) === 0;
                $clave = $buscaMalo ? 'plantaTox' : 'plantaApta';
            } else {
                $gato = $tipo === 'toxico' && $az->hasta(2) === 0;
                $malos = array_column(array_filter(RH_TRIVIA_TOXICOS, static fn ($x) => !$gato || $x[1]), 0);
                $buenos = RH_TRIVIA_APTOS;
                $buscaMalo = $tipo === 'toxico';
                $clave = $gato ? 'toxGato' : ($buscaMalo ? 'toxPerro' : 'aptoPerro');
            }
            $elegidos = $buscaMalo
                ? array_merge([$az->de($malos)], $az->varios($buenos, 3))
                : array_merge([$az->de($buenos)], $az->varios($malos, 3));
            $peligrosos = $buscaMalo ? [$elegidos[0]] : array_slice($elegidos, 1);
            return [
                'texto' => $t($clave),
                'opciones' => array_map($n, $elegidos),
                'explicacion' => $t('toxicos') . $dosPuntos . implode(', ', array_map($n, $peligrosos)) . '.',
            ];

        case 'origen':
        case 'raza':
            [$pais, $raza] = $az->de(RH_TRIVIA_RAZAS);
            if ($tipo === 'origen') {
                $otros = $az->varios(array_diff(array_keys(RH_TRIVIA_PAISES), [$pais]), 3);
                $opciones = array_map(static fn ($p) => $n(RH_TRIVIA_PAISES[$p]), array_merge([$pais], $otros));
                $explicacion = $n($raza) . $dosPuntos . $opciones[0];
            } else {
                $otras = $az->varios(array_filter(RH_TRIVIA_RAZAS, static fn ($r) => $r[0] !== $pais), 3);
                $elegidas = array_merge([[$pais, $raza]], $otras);
                $opciones = array_map(static fn ($r) => $n($r[1]), $elegidas);
                $explicacion = implode(' · ', array_map(
                    static fn ($r) => $n($r[1]) . $dosPuntos . $n(RH_TRIVIA_PAISES[$r[0]]),
                    $elegidas
                ));
            }
            return [
                'texto' => $t($tipo, ['{X}' => $n($tipo === 'origen' ? $raza : RH_TRIVIA_PAISES[$pais])]),
                'opciones' => $opciones,
                'explicacion' => $explicacion . '.',
            ];

        case 'temp':
            // [animal, desde, hasta] en décimas de grado.
            [$i, $desde, $hasta] = $az->de([[0, 383, 392], [1, 381, 392], [9, 375, 385]]);
            $real = $desde + $az->hasta($hasta - $desde + 1);
            // Las otras quedan bien afuera del rango: hipotermia o fiebre alta.
            $malas = $az->varios([
                $desde - 14 - $az->hasta(4), $desde - 22 - $az->hasta(5),
                $hasta + 12 + $az->hasta(4), $hasta + 20 + $az->hasta(5),
            ], 3);
            $g = static fn (int $d) => rh_trivia_num($d / 10, $l, 1) . ' °C';
            $animal = $n(RH_TRIVIA_ANIMALES[$i][0]);
            return [
                'texto' => $t('temp', ['{A}' => $animal]),
                'opciones' => array_map($g, array_merge([$real], $malas)),
                'explicacion' => $animal . ' · ' . $t('normal') . $dosPuntos . $g($desde) . ' – ' . $g($hasta) . '.',
            ];

        case 'agua':
            $kg = 3 + $az->hasta(43);
            $porKilo = array_merge([50], $az->varios([20, 30, 40, 60, 70, 80], 3));
            $ml = static fn (int $x) => $x * $kg . ' ' . (RH_TRIVIA_IDIOMAS[$l] === 'ru' ? 'мл' : 'ml');
            return [
                'texto' => $t('agua', ['{X}' => (string) $kg]),
                'opciones' => array_map($ml, $porKilo),
                'explicacion' => "50 × $kg = " . $ml(50) . '.',
            ];

        case 'cierta':
        case 'falsa':
            $pares = $az->varios(RH_TRIVIA_AFIRMACIONES, 4);
            $buena = $tipo === 'cierta' ? 0 : 1;
            $opciones = [];
            $reales = [];
            foreach ($pares as $k => $par) {
                $cual = $k === 0 ? $buena : 1 - $buena;
                $opciones[] = $n($par[$cual]);
                if ($cual === 1) {
                    $reales[] = $n($par[0]);
                }
            }
            return [
                'texto' => $t($tipo),
                'opciones' => $opciones,
                'explicacion' => $t('enRealidad') . $dosPuntos . implode(' · ', $reales) . '.',
            ];
    }
    return null;
}

/**
 * La partida completa, con la respuesta adentro. Es para uso del servidor: lo
 * que se manda al cliente sale de `rh_trivia_preguntas`.
 *
 * @return array<int, array{clave:string,texto:string,opciones:string[],correcta:int,explicacion:string}>
 */
function rh_trivia_generar(int $semilla, string $idioma): array
{
    $l = (int) array_search($idioma, RH_TRIVIA_IDIOMAS, true);
    $az = new RhTriviaAzar($semilla);

    // Siempre hay cuidado animal de verdad (las cinco primeras); el resto varía.
    $tipos = $az->mezclar(array_merge(
        ['cierta', 'falsa', 'toxico', 'planta', $az->de(['apto', 'temp', 'agua'])],
        $az->varios(['valor_gest', 'valor_incub', 'valor_dien', 'mayor', 'menor', 'orden', 'clase', 'dieta', 'origen', 'raza'], RH_TRIVIA_PREGUNTAS - 5)
    ));

    $salida = [];
    foreach ($tipos as $i => $tipo) {
        do {
            $p = rh_trivia_armar($az, $tipo, $l);
        } while ($p === null || count(array_unique($p['opciones'])) < 4);

        $orden = $az->mezclar([0, 1, 2, 3]);
        $salida[] = [
            'clave' => 'p' . ($i + 1),
            'texto' => $p['texto'],
            'opciones' => array_map(static fn ($o) => $p['opciones'][$o], $orden),
            'correcta' => (int) array_search(0, $orden, true),
            'explicacion' => $p['explicacion'],
        ];
    }
    return $salida;
}

/** Las preguntas para mandar al cliente: sin la correcta ni la explicación. */
function rh_trivia_preguntas(mysqli $conn, int $semilla, string $idioma): array
{
    return array_map(static fn ($p) => [
        'clave' => $p['clave'],
        'texto' => $p['texto'],
        'opciones' => array_map(static fn ($pos, $texto) => ['id' => $pos, 'texto' => $texto], array_keys($p['opciones']), $p['opciones']),
    ], rh_trivia_generar($semilla, $idioma));
}

/**
 * Corrige las respuestas y devuelve el detalle.
 *
 * @param array $respuestas  ['clave' => 0..3|null]  null = sin responder
 */
function rh_trivia_corregir(mysqli $conn, int $semilla, string $idioma, array $respuestas): array
{
    $detalle = [];
    $aciertos = 0;
    foreach (rh_trivia_generar($semilla, $idioma) as $p) {
        $pos = $respuestas[$p['clave']] ?? null;
        $valida = (is_int($pos) || (is_string($pos) && ctype_digit($pos))) && (int) $pos >= 0 && (int) $pos <= 3;
        $elegida = $valida ? (int) $pos : null;
        $ok = $elegida === $p['correcta'];
        $aciertos += $ok ? 1 : 0;
        $detalle[] = [
            'clave' => $p['clave'],
            'acerto' => $ok,
            'elegidaPos' => $elegida,
            'correctaPos' => $p['correcta'],
            'textoCorrecto' => $p['opciones'][$p['correcta']],
            'explicacion' => $p['explicacion'],
        ];
    }

    return ['detalle' => $detalle, 'aciertos' => $aciertos, 'total' => count($detalle)];
}

/**
 * Anota que el usuario ya vio las respuestas de esta semilla. Devuelve false si
 * ya las había visto: sin esto se podía repetir la misma partida con las
 * respuestas en la mano y sacar 10 de 10 siempre.
 */
function rh_trivia_marcar_jugada(mysqli $conn, int $userId, int $semilla): bool
{
    $stmt = $conn->prepare('INSERT IGNORE INTO TriviaJugada (UserId, Semilla) VALUES (?, ?)');
    $stmt->bind_param('ii', $userId, $semilla);
    $stmt->execute();
    $nueva = $stmt->affected_rows > 0;
    $stmt->close();
    return $nueva;
}

/**
 * Puntaje de una partida de trivia.
 *
 * 100 por acierto más un bono por responder rápido. El bono se calcula sobre el
 * tiempo total y no por pregunta para no castigar al que se toma unos segundos
 * en una difícil y compensa en las fáciles.
 */
function rh_trivia_puntos(int $aciertos, int $total, int $segundosUsados): int
{
    $base = $aciertos * 100;
    if ($aciertos === 0) {
        return 0;
    }

    $tope = $total * RH_TRIVIA_SEGUNDOS;
    $sobrante = max(0, $tope - $segundosUsados);

    // El bono de velocidad se escala por el acierto: correr sin saber no paga.
    $bono = (int) round($sobrante * 2 * ($aciertos / max(1, $total)));

    return $base + $bono;
}
