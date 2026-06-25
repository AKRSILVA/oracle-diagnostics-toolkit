-- Lista sessoes (RAC-wide) com numero elevado de cursores abertos por sql_id,
-- util para identificar leaks de cursores (ex: aplicacao nao fechando cursores).
-- Ajuste o limite de HAVING/FETCH conforme necessario.

SELECT
    a.inst_id,
    a.sid,
    a.user_name,
    b.osuser,
    b.program,
    b.machine,
    b.module,
    b.action,
    a.sql_id,
    count(1) AS count_per_session_and_sql,
    count(1) OVER (PARTITION BY a.inst_id, a.sid) AS total_per_session
FROM
    gv$open_cursor a
JOIN
    gv$session b ON (a.inst_id = b.inst_id AND a.sid = b.sid)
WHERE
    a.cursor_type LIKE '%OPEN%'
GROUP BY
    a.inst_id,
    a.sid,
    a.user_name,
    b.osuser,
    b.program,
    b.machine,
    b.module,
    b.action,
    a.sql_id
HAVING
    count(1) > 100
ORDER BY
    total_per_session DESC,
    count_per_session_and_sql DESC
FETCH FIRST 30 ROWS ONLY;
