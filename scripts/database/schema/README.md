# Referência do esquema do HWDESKTOP

[Schema disponível](schema.sql). Última extração: 2026-12-10 07:49:43 -03:00.

## Origem

- Nome lógico: HWDESKTOP_REFERENCE; conexão física na configuração pessoal.
- Cliente isql: WI-V2.5.9.27139.
- Versão do ERP declarada na configuração: Não informada.
- Extração: charset WIN1252, arquivo final UTF-8 sem BOM e LF.
- Definições no arquivo: 843 tabelas e 129 views.

O responsável atualiza previamente essa base pelo ERP. Este comando não executa
migrações, não verifica os logs dessa atualização e não consulta registros de clientes.
A versão do cliente não comprova a versão do servidor.
As contagens são das declarações exportadas, não testes das rotinas.

## Comentários e uso

A exportação preserva os metadados retornados pelo Firebird, inclusive descrições
que ainda existirem na base. O responsável mantém a base sem os comentários antigos,
que foram informados como incompletos e desatualizados. Não há filtro automático
de COMMENT ON neste comando.

Leia somente os objetos pertinentes. Para criar uma base descartável para
validação, use uma cópia temporária do DDL com o destino de `CREATE DATABASE`
ajustado. Mantenha separadas as alterações pendentes da demanda.
[Procedimento de validação](../../../.ai/skills/database-migration/SKILL.md#disposable-database-validation).

[Procedimento](../README.md).
