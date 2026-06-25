-- Habilita o trace (10046) para uma sessao especifica.
-- Substitua :sid e :serial pelos valores obtidos em find_session.sql.

EXEC DBMS_MONITOR.SESSION_TRACE_ENABLE(session_id => :sid, serial_num => :serial);
