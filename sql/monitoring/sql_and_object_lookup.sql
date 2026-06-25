-- Consultas auxiliares para investigar os resultados de active_sessions_realtime.sql.

-- Texto completo de um SQL a partir do sql_id.
SELECT sql_fulltext
FROM v$sqlarea
WHERE sql_id = :sql_id;

-- Nome do objeto (procedure/package/etc) a partir do object_id.
SELECT object_name
FROM dba_objects
WHERE object_id = :object_id;
