# Oracle Diagnostics Toolkit

Coleção de scripts SQL para diagnóstico de performance e bloqueios em banco de dados Oracle. São scripts manuais, pensados para uso direto por um DBA/desenvolvedor durante uma investigação (trace de sessão, sessões ativas, bloqueios, leak de cursores), e não uma aplicação ou automação.

## Pré-requisitos

- Acesso a uma conta com privilégios para consultar as views `v$session`, `v$sqlarea`, `gv$open_cursor`, `gv$session`, `dba_objects` e `dba_hist_active_sess_history` (a última requer licença Diagnostics Pack / acesso a AWR).
- Para habilitar/desabilitar trace via `DBMS_MONITOR`, privilégio `EXECUTE` no pacote (geralmente concedido via `GRANT EXECUTE ON DBMS_MONITOR`) e o `EXECUTE_CATALOG_ROLE` ou privilégio equivalente.

## Estrutura

```
sql/
  tracing/      -- habilitar/desabilitar trace (10046) em uma sessão
  monitoring/   -- ver sessões ativas, SQL em execução, objetos relacionados
  blocking/     -- investigar bloqueios via histórico (AWR)
  cursors/      -- identificar leak de cursores abertos
```

### tracing/

1. `find_session.sql` — lista sessões ativas para identificar `SID` e `SERIAL#` da sessão que você quer rastrear.
2. `session_trace_enable.sql` — habilita o trace (10046) para a sessão (`:sid`, `:serial`).
3. Reproduza o problema na aplicação.
4. `session_trace_disable.sql` — desabilita o trace ao final. O arquivo de trace é gerado no `diagnostic_dest` do banco (pasta `trace` do ADR) e pode ser formatado com `tkprof`.

### monitoring/

- `active_sessions_realtime.sql` — mostra, em tempo real, as sessões ativas do usuário atual com mais de 5 segundos de execução, incluindo o SQL atual, o SQL anterior e o objeto PL/SQL relacionado. Útil para flagrar o `SID`/`SERIAL#` no momento em que uma sessão está lenta/travada, antes de habilitar o trace.
- `sql_and_object_lookup.sql` — consultas auxiliares para resolver `sql_id` em texto completo e `object_id` em nome do objeto.

### blocking/

- `blocked_session_history.sql` — busca no AWR os momentos em que uma sessão (identificada por `SID`/`SERIAL#`) executando um objeto específico (`:owner`/`:object_name`) ficou bloqueada, retornando a sessão bloqueadora (`blocking_session`/`blocking_session_serial#`).
- `blocking_session_history.sql` — usa o `blocking_session`/`blocking_session_serial#` obtido acima para investigar o que a sessão bloqueadora estava fazendo no mesmo intervalo de tempo.

### cursors/

- `open_cursors_per_session.sql` — lista, em todo o cluster RAC, sessões com mais de 100 cursores abertos para o mesmo `sql_id`, útil para identificar leak de cursores na aplicação.

## Observações de segurança

Os scripts não contêm credenciais, nomes de schema/empresa ou dados de produção — todos os identificadores específicos (schema, nome de objeto, SID/SERIAL#, datas) foram substituídos por bind variables (`:sid`, `:owner`, `:object_name`, etc.) que devem ser preenchidas antes da execução.
