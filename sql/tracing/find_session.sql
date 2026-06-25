-- Lista as sessoes ativas no banco para identificar SID e SERIAL# da sessao
-- que se deseja rastrear (trace).
--
-- Uso: ajuste o WHERE conforme necessario (ex: filtrar por username, machine, etc).

SELECT
    sid,
    serial#,
    username,
    osuser,
    machine,
    program,
    module,
    action,
    status,
    logon_time
FROM
    v$session
WHERE
    type = 'USER'
ORDER BY
    logon_time DESC;
