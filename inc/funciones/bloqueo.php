<?php
/**
 * Bloqueo entre usuarios (tabla UsuarioBloqueo, migración 077).
 *
 * El bloqueo vale para los dos lados: ninguno ve el contenido del otro, ni le
 * puede escribir, seguir, retar o responder. Sólo quien bloqueó desbloquea.
 */

function rh_hay_bloqueo(mysqli $conn, int $a, int $b): bool
{
    if ($a === $b) {
        return false;
    }
    $stmt = $conn->prepare(
        'SELECT 1 FROM UsuarioBloqueo
          WHERE (UserIdBloqueador = ? AND UserIdBloqueado = ?)
             OR (UserIdBloqueador = ? AND UserIdBloqueado = ?) LIMIT 1'
    );
    $stmt->bind_param('iiii', $a, $b, $b, $a);
    $stmt->execute();
    $hay = (bool) $stmt->get_result()->fetch_assoc();
    $stmt->close();
    return $hay;
}

/** ¿$yo bloqueé a $otro? (para mostrar "Desbloquear" en su perfil) */
function rh_lo_bloquee(mysqli $conn, int $yo, int $otro): bool
{
    $stmt = $conn->prepare('SELECT 1 FROM UsuarioBloqueo WHERE UserIdBloqueador = ? AND UserIdBloqueado = ?');
    $stmt->bind_param('ii', $yo, $otro);
    $stmt->execute();
    $hay = (bool) $stmt->get_result()->fetch_assoc();
    $stmt->close();
    return $hay;
}

/**
 * Pedazo de WHERE que saca de un listado a la gente bloqueada (en cualquiera de
 * los dos sentidos). $columna la fija el endpoint, nunca viene del request; el
 * id va casteado a int, así que no hace falta sumarlo a los parámetros.
 */
function rh_sql_sin_bloqueados(string $columna, int $yo): string
{
    return " AND $columna NOT IN (
        SELECT UserIdBloqueado FROM UsuarioBloqueo WHERE UserIdBloqueador = $yo
        UNION SELECT UserIdBloqueador FROM UsuarioBloqueo WHERE UserIdBloqueado = $yo)";
}

/** Corta con 403 si hay un bloqueo entre los dos. No dice quién bloqueó a quién. */
function rh_require_sin_bloqueo(mysqli $conn, int $yo, int $otro): void
{
    if (rh_hay_bloqueo($conn, $yo, $otro)) {
        json_error('No podés interactuar con esta cuenta', 403);
    }
}
