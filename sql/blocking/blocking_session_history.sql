-- Busca no historico (AWR) a atividade da sessao bloqueadora identificada em
-- blocked_session_history.sql (use o blocking_session / blocking_session_serial#
-- retornados ali como :sid / :serial aqui).
--
-- Parametros:
--   :sid / :serial -- sid e serial# da sessao bloqueadora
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
    AND a.sample_time BETWEEN to_date(:dt_inicial, 'dd/mm/yyyy hh24:mi:ss')
                          AND to_date(:dt_final, 'dd/mm/yyyy hh24:mi:ss');
