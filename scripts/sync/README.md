# Banco SQLite de nuvem `hwdesktop-sync`

Banco com os dados que a HW publica para o ERP baixar. É servido pelo Datasette
(`https://data.hwsistemasti.com.br`), o ERP apenas lê, e cada instalação mantém a sua
cópia no Firebird local.

[`schema.sql`](schema.sql) descreve a estrutura atual do banco. Ele não guarda dados:
não tem `INSERT`, `UPDATE` nem `DELETE`. Os scripts de cada demanda ficam em
`scripts/database/changes/<demanda>/NNN-nome.sqlite.sql` e entram no `schema.sql` na
incorporação, pela skill
[database-migration](../../.ai/skills/database-migration/SKILL.md#cloud-sync-database-sqlite).

## Tabelas publicadas

| Tabela na nuvem | Chave | Tabela no ERP | Operação Next |
|---|---|---|---|
| `marco_fiscal` | `chave` | `MARCO_FISCAL` | `marco.fiscal.sincronizar` |
| `aliquota_nominal` | `id` | `ALIQUOTA_NOMINAL` | `aliquota.nominal.sincronizar` |

## Regras de uma tabela sincronizada

- **Chave estável.** A linha é reconhecida no ERP pela chave. Ela não muda e é
  comparada diferenciando maiúsculas de minúsculas.
- **`relogio_logico` é obrigatório e indexado.** É o cursor da sincronização: o ERP
  pede apenas o que tem relógio maior que o último recebido. Vai de `1` a `32767`
  (`0` é o cursor local "nunca sincronizado"). A sequência é por tabela, nunca é
  reutilizada e avança em **toda** alteração de linha, inclusive correções para
  valores ou datas menores. Antes de chegar ao teto é preciso definir como reiniciar.
- **Alterações em várias linhas** são publicadas juntas. O ERP aplica o lote em uma
  transação e só avança o cursor quando o lote inteiro é aceito.
- **Não apagar linhas.** A leitura por cursor não propaga exclusão: a linha apagada na
  nuvem continua no ERP. Para retirar um registro, a tabela precisa de uma coluna de
  situação (`ativo`, como em `aliquota_nominal`).
- **Datas** são `TEXT` no formato `yyyy-mm-dd`.
- **`atualizado_em`** é `TEXT` no formato `yyyy-mm-dd hh:nn:ss`, em horário local, sem
  `T` e sem `Z`. É informativo, não é cursor.
- Colunas que só existem no ERP (origem, revisão etc.) não são publicadas.

## Leitura pelo ERP

```text
{rtc_api_url}/hwdesktop-sync/<tabela>.json?relogio_logico__gt=<cursor>&_sort=relogio_logico&_size=1000&_shape=objects
```

- Autenticação por `Authorization: Bearer <token>`.
- `rtc_api_url` e `rtc_api_token` vêm da configuração do ERP; o token é gravado
  criptografado. Sem URL configurada, vale `https://data.hwsistemasti.com.br`.
- Somente `https`, inclusive no `next_url`, que precisa ter o mesmo host e porta.
- A resposta precisa ter `ok: true`, `rows` como lista e `truncated` diferente de
  `true`. O ERP segue o `next_url` até ele vir nulo.
- Uma linha inválida rejeita o lote inteiro e o cursor não avança.

## Implementar uma nova sincronização

Use `aliquota_nominal` como referência; ela segue o mesmo desenho de `marco_fiscal`.

1. **Nuvem:** criar o script `.sqlite.sql` da demanda, com a tabela, o
   `relogio_logico` e o índice sobre ele, usando `CREATE ... IF NOT EXISTS`.
2. **Firebird:** criar a migração da tabela local com `REL_LOGICO` e `ATUALIZADO_EM`.
   O cursor, o lease e o resultado ficam em `SINCRONIZACAO_ROTINA`, que já existe:
   a nova rotina usa apenas uma `CHAVE` nova. Se a migração gravar dados iniciais que
   também estarão na nuvem, use a mesma chave e o mesmo `relogio_logico`, para a
   primeira sincronização não os tratar como novidade.
3. **ERP (`Modern/ERP.Features`):**
   - constantes: chave da rotina, banco, tabela, frequência, lease, timeouts e página;
   - porta e leitor da API (`AliquotaNominalApiReaderUnit`), código Delphi Rio;
   - configuração da rotina (`AliquotaNominalSincronizacaoConfiguracaoUnit`);
   - use case que implementa `ISincronizacao`
     (`SincronizarAliquotasNominaisUseCaseUnit`): valida as linhas, grava em uma
     transação somente o que tem relógio mais novo e registra o cursor com o lease;
   - o que o ERP consulta em Delphi 2006 (entidade, repositório) também entra no
     `pkModern`.
4. **Next:** composição própria (`AliquotasNominaisComposition`), com configuração,
   use case e executor **registrados com nome** e cliente HTTP próprio. O
   `IExecutorSincronizacao` sem nome pertence ao Marco Fiscal. Registrar também a
   chamada (`NextCallAliquotaNominal`, versão 1, parâmetro `modo` = `programado` ou
   `direto`), incluir a composição em `NextFeaturesComposition` e as units em
   `hw.next.dpr`.
5. **Host:** chamar a operação em modo `programado` em
   `timerProcessamentosTimer` (`Automacao Bpl/fonte/uPrincipalS.pas`). A execução
   manual, quando houver tela, usa o modo `direto`.
6. **Testes:** leitor, use case e chamada Next.

O executor compartilhado (`ExecutorSincronizacaoUnit`) já cuida da cadência e de
impedir duas instâncias ao mesmo tempo. As rotinas atuais usam 60 minutos após
sucesso, 15 após falha e lease de 10 minutos.

## Publicação no Datasette

A publicação é um passo do desenvolvedor.

> **O upload substitui o banco inteiro pelo nome do arquivo.** Como o `schema.sql` não
> tem dados, um banco criado só a partir dele apaga o que já está publicado. Para
> mudar um banco existente, parta de uma cópia do banco publicado.

1. Em uma cópia do banco publicado, chamada `hwdesktop-sync.db` e mantida fora do
   checkout, aplicar o script da demanda e conferir:

   ```bat
   sqlite3 <pasta>\hwdesktop-sync.db ".read scripts/database/changes/<demanda>/001-nome.sqlite.sql"
   sqlite3 <pasta>\hwdesktop-sync.db ".schema <tabela>"
   ```

   `CREATE TABLE IF NOT EXISTS` não altera uma tabela que já existe: mudança de coluna
   exige `ALTER TABLE`.
2. Enviar o arquivo pelo upload do serviço (`datasette-upload-dbs`, diretório `/data`,
   limite de 250 MB). O ator precisa da permissão `upload-dbs`.
3. Para tabela nova, conceder ao **ator do token de leitura do ERP** `view-instance`,
   `view-database` e `view-table`. Permissão apenas para `admin` ou `pipeline` não
   habilita o ERP. A configuração fica no repositório `datasette-service`, fora deste.
4. Confirmar a leitura autenticada pela URL da seção anterior, com `cursor` = `0`.
