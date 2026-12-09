-- 1. Quantidade de reservas por sala.
SELECT
    s.id_sala,
    s.nome,
    s.tipo,
    COUNT(r.id_reserva) AS quantidade_reservas
FROM sala AS s
LEFT JOIN reserva AS r ON r.id_sala = s.id_sala
GROUP BY s.id_sala, s.nome, s.tipo
ORDER BY quantidade_reservas DESC, s.id_sala;

-- 2. Usuarios com quantidade de reservas acima da media.
SELECT
    u.id_usuario,
    u.nome,
    COUNT(r.id_reserva) AS quantidade_reservas
FROM usuario AS u
JOIN reserva AS r ON r.id_usuario = u.id_usuario
GROUP BY u.id_usuario, u.nome
HAVING COUNT(r.id_reserva) > (
    SELECT AVG(reservas_por_usuario.quantidade_reservas)
    FROM (
        SELECT COUNT(*) AS quantidade_reservas
        FROM reserva
        GROUP BY id_usuario
    ) AS reservas_por_usuario
)
ORDER BY quantidade_reservas DESC, u.nome;

-- 3. Taxa media de ocupacao por tipo de espaco e mes.
WITH ocupacao_por_tipo AS (
    SELECT
        s.tipo,
        m.mes,
        AVG(m.taxa_percentual) AS taxa_media
    FROM mv_ocupacao_mensal AS m
    JOIN sala AS s ON s.id_sala = m.id_sala
    GROUP BY s.tipo, m.mes
)
SELECT
    tipo,
    mes,
    ROUND(taxa_media, 2) AS taxa_media
FROM ocupacao_por_tipo
ORDER BY mes, tipo;

-- 4. Ranking das salas mais utilizadas.
SELECT
    s.id_sala,
    s.nome,
    COUNT(r.id_reserva) AS quantidade_reservas,
    RANK() OVER (ORDER BY COUNT(r.id_reserva) DESC) AS posicao
FROM sala AS s
LEFT JOIN reserva AS r ON r.id_sala = s.id_sala
GROUP BY s.id_sala, s.nome
ORDER BY posicao, s.id_sala;

-- 5. Meses com maior quantidade de reservas.
SELECT
    DATE_TRUNC('month', lower(r.periodo))::DATE AS mes,
    COUNT(*) AS quantidade_reservas,
    SUM(r.quantidade_pessoas) AS pessoas_solicitadas
FROM reserva AS r
GROUP BY DATE_TRUNC('month', lower(r.periodo))::DATE
HAVING COUNT(*) > (
    SELECT AVG(reservas_por_mes.quantidade_reservas)
    FROM (
        SELECT COUNT(*) AS quantidade_reservas
        FROM reserva
        GROUP BY DATE_TRUNC('month', lower(periodo))::DATE
    ) AS reservas_por_mes
)
ORDER BY quantidade_reservas DESC, mes;
