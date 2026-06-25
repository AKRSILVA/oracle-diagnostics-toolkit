-- Busca no historico (AWR) os momentos em que uma sessao especifica ficou
-- bloqueada, executando um objeto (procedure/package) especifico.
-- Util para confirmar qual sessao bloqueou outra durante um intervalo de tempo.
--
-- Parametros:
--   :sid          -- session_id da sessao bloqueada
--   :serial       -- session_serial# da sessao bloqueada
--   :owner        -- owner/schema do objeto PL/SQL em execucao
--   :object_name  -- nome do objeto (procedure/package) em execucao
--   :dt_inicial / :dt_final -- intervalo no formato dd/mm/yyyy hh24:mi:ss

SELECT
    a.sample_time,
    a.instance_number,
    a.sql_opname,
    a.sql_id,
    a.top_level_sql_id,
    a.program,
    a.action,
    a.module,
    a.machine,
    a.blocking_inst_id,
    a.blocking_session,
    a.blocking_session_serial#
FROM
    dba_hist_active_sess_history a
WHERE
        a.session_id = :sid
    AND a.session_serial# = :serial
    AND nvl(a.plsql_entry_object_id, a.plsql_object_id) = (
        SELECT object_id
        FROM dba_objects
        WHERE object_name = :object_name
          AND owner = :owner
    )
    AND a.sample_time BETWEEN to_date(:dt_inicial, 'dd/mm/yyyy hh24:mi:ss')
                          AND to_date(:dt_final, 'dd/mm/yyyy hh24:mi:ss')
    AND a.blocking_session IS NOT NULL;
