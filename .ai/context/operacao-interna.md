---
name: operacao-interna
description: Papel da operação interna no ERP, sentido, modelo de configurações por assunto (custo e crédito de IBS/CBS), tabelas, como a NF-e, a NFC-e e a NFS-e obtêm a operação, cadastro no Next, operações padrão e limites com as regras fiscais e o CFOP.
---

# Operação interna

Consulte esta página ao alterar o cadastro de operações internas, suas configurações por assunto, a
forma como um documento fiscal obtém a operação ou os vínculos dela com empresas, tipos de venda e
regras fiscais. A página descreve o que existe no código e no esquema em 2026-12-30.

## Papel no ERP

A operação interna classifica o que a empresa faz em um documento: comprar para revenda, vender,
remeter, devolver. Nos documentos fiscais, o único uso em execução hoje é **direcionar o documento às
regras fiscais** de IBS, CBS e IS, que alimentam o motor de cálculo da reforma tributária.

A operação interna também registra o **sentido** (`OP_INTERNAS.SENTIDO`) e abriga a base de
**configurações por assunto**, inaugurada por `OP_INTERNAS_CUSTO` (permissão de crédito de IBS e CBS
no custo). A nota fiscal e o `CustoEntradaRtcService` **ainda não consomem** `OP_INTERNAS_CUSTO`, e
nenhuma nota é bloqueada pelo sentido da operação.

**Não confundir com a natureza de operação**, que é o CFOP (`NAT_OP`), nem com
`NOTAFISCAL.NATUREZA_NF`, que informa se a nota é de entrada (`E`) ou de saída (`S`).

## Tabelas

- **`OP_INTERNAS`**: `ID` (GUID), `SEQID` (código exibido ao usuário), `DESCRICAO`, `SENTIDO`
  (`SMALLINT` nulo, `CK_OP_INTERNAS_SENTIDO`), `ATIVO` e datas. Não tem empresa. Guarda
  identificação e classificação da operação.
- **`OP_INTERNAS_CUSTO`**: configurações de custo e crédito (relação 1:0..1). `OP_INTERNA_ID`
  (`CHAR(36)`) como PK (`PK_OP_INTERNAS_CUSTO`) e FK (`FK_OP_INTERNAS_CUSTO_OP`) para
  `OP_INTERNAS (ID)` com `ON UPDATE CASCADE ON DELETE CASCADE`, sem empresa nem vigência; colunas
  `CREDITO_REGULAR` (`CK_OP_INT_CUSTO_CRED_REG`), `CREDITO_MONOFASICO`
  (`CK_OP_INT_CUSTO_CRED_MONO`), `DATA_CADASTRO` e `DATA_ALTERACAO`.
- **`OP_INTERNAS_EMP`**: empresas da operação. Chave: operação e empresa.
- **`OP_INTERNAS_TPVENDAS`**: vínculo com `TIPO_VENDAS`. Chave: operação, `COD_TIPO` e `TIPO`.
- **`OP_FISCAIS_IBSCBS` e `OP_FISCAIS_IS`**: ligam a operação às regras fiscais. Têm vigência,
  grupo fiscal opcional, condições e empresas próprias, independentes de `OP_INTERNAS_EMP`.
- **Documentos**: `OP_INTERNA_ID`, opcional, em `NOTAFISCAL`, `NOTAFISCAL_ITEM`, `NFCE` e `NFSE`.

Na exclusão física de uma operação, as tabelas de vínculo, configurações e regras são excluídas em
cascata, e os documentos ficam com o campo nulo. O ERP não faz essa exclusão pelo cadastro: usa a
lixeira.

## Sentido da operação

`OP_INTERNAS.SENTIDO` classifica a operação em um único sentido (não existe "Ambos"):

| Valor no banco | Enum (`OperacaoInternaTypesUnit.pas`) | Rótulo |
|---|---|---|
| `NULL` | `soiNaoClassificada` | Não classificada |
| `1` | `soiEntrada` | Entrada |
| `2` | `soiSaida` | Saída |

- Na inclusão no Next, o usuário precisa escolher explicitamente uma das três opções
  (`soiNaoInformado` é recusado em `OperacaoInternaValidacaoFactoryUnit.pas`).
- Operação `Não classificada` pode ser classificada a qualquer momento.
- Depois de classificada (`Entrada` ou `Saída`) e referenciada em `NOTAFISCAL`, `NOTAFISCAL_ITEM`,
  `NFCE` ou `NFSE` (`OperacoesInternasRepository.PossuiUsoEmDocumentos`), o sentido não pode mais
  mudar nem voltar a `Não classificada`.

## Modelo de configurações por assunto

- `OP_INTERNAS` guarda identificação e classificação; o comportamento fica em tabelas filhas 1:0..1
  por assunto, com `OP_INTERNA_ID` como PK e FK em cascata, sem empresa nem vigência (quem define
  empresas é `OP_INTERNAS_EMP`).
- Operação sem linha na filha, ou com coluna nula, usa o padrão daquela configuração no domínio.
- Configuração nova de assunto existente vira coluna na filha desse assunto; nova tabela filha só é
  criada para assunto novo com uso definido.

### Custo e crédito (`OP_INTERNAS_CUSTO`)

`CREDITO_REGULAR` (IBS e CBS do regime regular) e `CREDITO_MONOFASICO` (IBS e CBS da monofasia)
usam `PermissaoCreditoOperacaoInterna` (`OperacaoInternaTypesUnit.pas`):

| Valor no banco | Enum | Rótulo |
|---|---|---|
| `0` | `pcoNaoPermite` | Não permite crédito |
| `1` | `pcoPermite` | Permite crédito |
| `2` | `pcoNecessitaAvaliacao` | Necessita de avaliação |

- `Necessita de avaliação` é preservado como estado próprio, sem conversão para permitir ou bloquear.
- Padrões únicos em `OperacaoInternaTypesUnit.pas`: `CREDITO_REGULAR_OP_INTERNA_PADRAO = pcoPermite`
  (`1`) e `CREDITO_MONOFASICO_OP_INTERNA_PADRAO = pcoNaoPermite` (`0`).
- Em operações de `Saída`, os créditos ficam ocultos no editor e não são gravados; ao salvar como
  `Saída`, `SalvarOperacaoInternaUseCase` limpa `ConfiguracaoCusto` e o repositório remove eventual
  linha em `OP_INTERNAS_CUSTO`.

## Como cada documento obtém a operação

- **NF-e pela tela**: o usuário escolhe no cabeçalho (`uCadNF.pas`, `edPickerOpInterna`).
- **NF-e a partir de pedido ou OS**: vem do tipo de venda, por
  `THw_notafiscal_class.AtualizarOperacaoInternaIdPorTipoVenda` (`faturamento_hw_class.pas`).
- **NF-e, item**: `NOTAFISCAL_ITEM` aceita operação própria, e o cálculo dá preferência a ela sobre a do
  cabeçalho. Não foi encontrado, na tela da NF-e, um ponto que preencha a do item.
- **NFC-e**: usa a operação padrão da empresa quando o campo está vazio. A NFC-e complementar tem uma
  operação padrão própria.
- **NFS-e**: usa a operação da configuração da NFS-e, guardada por município. Se estiver vazia, usa a
  operação padrão da NFC-e (`ConfiguracaoNFSeServiceUnit.pas`).
- **Ajuste de estoque e restituição/complemento de ICMS-ST**: usam a operação padrão de cada processo.

### Escolha pelo tipo de venda

`ListarPorVenda` (`OpInternasComTpVendasRepositoryUnit.pas`) busca as operações vinculadas ao tipo de
venda e à empresa, e o faturamento usa **a primeira em ordem alfabética de descrição**. Atenção:

- a coluna `PADRAO` do vínculo não participa da escolha, e a gravação sempre a inclui com zero;
- a consulta não filtra `ATIVO`, então uma operação na lixeira ainda pode ser escolhida;
- sem vínculo para a empresa, a nota fica sem operação.

### Seleção nas telas

A lista de NF-e, NFC-e e NFS-e traz todas as operações ativas, mais a atual do documento
(`ListCurrentAndActives`). **Ela não filtra por empresa.** A empresa só restringe a escolha pelo tipo
de venda.

## Operações padrão

Ficam em `CONFIG_SISTEMA`, por empresa. As chaves estão em `TipoOperacaoInternaPadraoEnumUnit.pas`:

| Uso | Chave |
|---|---|
| NFC-e | `nfc_op_internad_default` |
| NFC-e complementar | `nfc_complementar_op_interna_default` |
| Restituição e complemento de ICMS-ST | `nf_restituicao_icmsst_op_interna_default` |
| Ajuste de estoque | `nf_ajuste_estoque_op_interna_default` |

- A grafia `internad` é mantida por compatibilidade. Não corrigir.
- O registro é gravado com `ATIVO = 0`, seguindo o legado. Isso não significa que o padrão esteja
  desligado.

**Três configurações atendem entrada e saída com a mesma operação**: ajuste de estoque, restituição e
complemento de ICMS-ST, e NFS-e de serviço prestado e tomado. Qualquer mudança que limite a operação a
um sentido precisa tratar esses casos.

## Ligação com as regras fiscais

A regra é procurada pela operação interna, pelo grupo fiscal, pela empresa e pela data do documento. As
condições consideram também emissão própria ou de terceiros, entrada ou saída e tipo de órgão público.
O sentido vem do documento, não da operação:

- NF-e: `NATUREZA_NF`;
- NFC-e: sempre saída;
- NFS-e: emissão própria é saída; de terceiros, entrada.

Sem operação interna, a regra automática não é determinada. A NFC-e que leva os tributos da reforma é
barrada na validação, exceto a complementar. Em documento de terceiro, a operação também participa do
tipo de regra padrão: ver [Regime do Simples no IBS/CBS](regime-simples-ibscbs.md).

## Cadastro

- **Tela em uso**: a do Next, view `operacoes.internas`, aberta pelo menu em `uPrincipalS.pas`. O
  vínculo também abre pelo cadastro de tipos de venda, com `operacoes.internas.vincular_tipo_venda`.
- **Editor Next** (`OperacaoInternaCadastroFrame.pas`): duas abas — `Cadastro` (código, indicador de
  padrão, descrição obrigatória de 2 a 128 caracteres e empresas) e `Configurações` (sentido e grupo
  de crédito no custo, visível em `Entrada` e `Não classificada`, exibindo os padrões pré-selecionados
  quando nulo).
- **Consulta Next** (`OperacoesInternasQueryDefinition.pas`): exibe a coluna `Sentido` (`Não
  classificada` para nulo) e oferece filtro múltiplo por sentido (`SENTIDO_FILTRO`, com `0` para
  nulo) e filtro rápido na grade.
- **Tela antiga**: `UCadOperacoesInternas`, do Modern, ainda é compilada no `pkModern` e exportada por
  `PackageSetuptUnit.pas`. Não foi encontrada chamada a ela.
- **Domínio, validação e persistência**: `OperacaoInternaTypesUnit.pas`, `OperacaoInternaEtdUnit.pas`,
  `OperacaoInternaMetadataUnit.pas`, `OperacaoInternaValidacaoFactoryUnit.pas`,
  `SalvarOperacaoInternaUseCaseUnit.pas` e `OperacoesInternasRepositoryUnit.pas`. `Post` e `Put`
  gravam `OP_INTERNAS`, `OP_INTERNAS_EMP` e `OP_INTERNAS_CUSTO` na mesma transação.
- **Lixeira**: `RemoverOperacaoInternaUseCase` carrega a operação via `GetById` (preservando sentido
  e configurações), muda `ATIVO` e chama `Put`. Não verifica se ela é padrão de algum processo, se
  tem vínculos ou se está em documentos. A restauração é feita ao editar um registro da lixeira.
- **Processos de autorização**: `MOD001` consulta, `MOD002` inclusão, `MOD003` alteração, `MOD004`
  gravação, `MOD005` lixeira, `MOD006` restauração, `MOD007` vínculo com tipos de venda e `MOD031`
  definição de padrão.

O código de `Modern/ERP.Features` é compartilhado entre o `pkModern` (Delphi 2006) e a `hw.next.dll`
(Delphi Rio). `OperacaoInternaEtd` carregada por `ListCurrentAndActives` ou por
`OpInternasComTpVendasRepository` vem com `ConfiguracoesCarregadas = False` (sem `OP_INTERNAS_CUSTO`
e, no segundo caso, sem empresas) e é recusada na gravação.

## Limite com o CFOP

O comportamento da nota continua configurado no CFOP, em `NAT_OP`: alterar estoque (`ALT_EST`),
calcular custo (`CALC_CUSTO`), compra, faturamento, devolução e outros. A operação interna não
participa dessas decisões.

O item da NF-e grava uma cópia do que o CFOP definiu para custo e estoque (`ALTERA_CUSTO_CFOP` e
`ALTERA_ESTOQUE_CFOP`), e as rotinas de custo do banco leem a de custo. Por isso, mudar o cadastro do
CFOP não altera notas já gravadas.

O crédito de IBS e CBS no custo ainda não depende de `OP_INTERNAS_CUSTO`: ver
[Custo das entradas com RTC](custo-entradas-rtc.md).

## A complementar

Esta página não cobre, por falta de verificação completa:

- a ordem de escolha entre regras fiscais candidatas, os conflitos e a análise de vigência;
- os cadastros de regras fiscais, grupos fiscais e operações fiscais de IBS/CBS e IS;
- os motivos das decisões originais desses cadastros.
