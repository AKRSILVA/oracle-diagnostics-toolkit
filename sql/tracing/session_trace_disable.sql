-- Desabilita o trace previamente habilitado para a sessao.
-- Substitua :sid e :serial pelos mesmos valores usados em session_trace_enable.sql.

EXEC DBMS_MONITOR.SESSION_TRACE_DISABLE(session_id => :sid, serial_num => :serial);
