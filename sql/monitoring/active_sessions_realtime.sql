-- Monitora em tempo real as sessoes ativas do usuario atual, mostrando
-- o SQL em execucao, o SQL anterior e o objeto PL/SQL relacionado.
-- Util para capturar o SID/SERIAL# no momento exato em que a sessao trava
-- ou demora, antes de habilitar o trace.

SELECT
    sysdate AS data_atual,
    v.logon_time,
    v.sid,
    v.serial#,
    v.sql_id,
    v.last_call_et AS seg_ativo,
    (
        SELECT a.sql_fulltext
        FROM v$sqlarea a
        WHERE v.sql_id = a.sql_id
    ) sql_fulltext,
    v.sql_exec_id,
    v.prev_sql_id,
    (
        SELECT b.sql_fulltext
        FROM v$sqlarea b
        WHERE b.sql_id = v.prev_sql_id
    ) prev_sql_fulltext,
    (
        SELECT
            object_id || ' - ' || object_type || ' - ' || object_name
        FROM user_objects
        WHERE object_id = coalesce(v.plsql_entry_object_id, v.plsql_object_id)
    ) desc_object,
    v.prev_exec_id,
    v.program,
    v.osuser,
    v.machine,
    v.terminal,
    v.module,
    v.action,
    v.client_info,
    v.event,
    v.seconds_in_wait,
    v.state,
    v.final_blocking_session_status,
    v.final_blocking_session
FROM
    v$session v
WHERE
        v.last_call_et > 5
    AND v.username = user
    AND v.status = 'ACTIVE'
ORDER BY
    v.last_call_et DESC;
