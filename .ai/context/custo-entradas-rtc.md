---
name: custo-entradas-rtc
description: Como o custo das mercadorias das entradas de compra (NOTAFISCAL natureza E, tipo P) passa a incluir IBS, CBS e IS a partir de 2027, a parcela da importação própria e as decisões que delimitam o cálculo.
---

# Custo das entradas com IBS, CBS e IS (2027)

Consulte esta página ao alterar o custo de reposição, o custo contábil ou o `PR_CUSC_PROD` das
compras que movimentam estoque, ao mexer em `TNFCab.CalcularCustoDosProdutos` ou em
`CustoEntradaRtcService`, ou ao tratar despesas aduaneiras e IOF no custo. O regime do
adquirente do Simples é o mesmo da saída: ver [Regime do Simples no IBS/CBS](regime-simples-ibscbs.md).

## Onde fica

- Regra pura (Modern): `CustoEntradaRtcService` (`Calcular`, `PreencherTributos`, `PrecisaApuracao`,
  `ApuracaoDaSituacao`) e tipos em `CustoEntradaRtcTypesUnit.pas`. Não acessa banco nem relógio.
- Adaptador no legado: bloco logo após o crédito de PIS/COFINS e antes de `vItem.dataSet.Edit`, em
  `TNFCab.CalcularCustoDosProdutos` (`Automacao Bpl\fonte\uClassesNotasFiscais.pas`), mais o auxiliar
  `ResolverApuracaoCustoRtc`. Só lê o contexto já gravado em `DFE_TRIB_ID`; não calcula tributo.
- Testes: `Test_CustoEntradaRtcService.pas` (fixture `TTestCustoEntradaRtcService`).
- Vale para itens `TIPO_ITEM = 'P'` de entradas que movimentam estoque. A competência é
  `data_contabil` do **cabeçalho** da nota (`NOTAFISCAL_ITEM` não tem essa coluna).

## Regra do custo

O marco é `InicioCustoRtcEntradas`, que vem de `InicioVigenciaRtc.DataIbsCbs` (2027-01-01). Antes do
marco, ou sem data, não há acréscimo nem crédito de RTC. Valores negativos contam como zero.
Quantidade zero ou negativa zera tudo.

- **Acréscimo**: IBS + CBS "por fora" entram uma vez no custo; somam-se os totais monofásicos da
  operação (`vTotIBSMonoItem`, `vTotCBSMonoItem`) e o IS (`vIS`). O IS fica no custo, sem crédito.
- **Crédito**: dedução por tributo, só quando o adquirente apura aquele tributo pelo regime regular.
  O crédito regular cobre IBS e CBS do grupo normal mais o valor do Simples do fornecedor
  (`vIBSSN`, `vCBSSN`), que já está embutido no preço e só abate pela parcela recuperável.
  O crédito do monofásico é parte à parte e, por padrão, **nunca** é concedido.
- Padrões de `EntradaCustoRtc.Nova`: crédito regular permitido, monofásico não permitido, apuração
  regular. O que faz a regra pura recusar crédito é a apuração `matSemCredito` do tributo.
- **Arredondamento**: uma única vez por saída (acréscimo, crédito e importação), por quantidade,
  em 4 casas, preservando empates decimais (`Arredondar4`, privado). O auxiliar compartilhado
  `NumberService.RoundHalfUpTo4` **não** é usado porque arredonda empates decimais para baixo.
  Limite documentado: com saídas a partir de R$ 1.000.000, um valor logo abaixo do empate pode
  subir 0,0001 por unidade.

### Como o adaptador acumula

| Custo | Fórmula somada depois do crédito de PIS/COFINS |
|---|---|
| Reposição | + acréscimo + ajuste de importação (sem deduzir crédito, como o crédito de ICMS) |
| Contábil | + acréscimo + ajuste de importação − crédito |
| `PR_CUSC_PROD` | + acréscimo + ajuste de importação − crédito |

## Regime do adquirente

- CRT 3 (`CrtDoRegimeEmpresa`): IBS e CBS regulares, **sem consulta** ao regime do Simples.
- CRT 1 ou 2: uma consulta por chamada de custo, preguiçosa, só se alguma linha precisa de apuração
  (`PrecisaApuracao`), por `ResolverRegimeDocumentoUseCase` com a competência `data_contabil` e o
  ambiente da empresa (`vDadosIni.vEmp.vNfe.webServiceAmbiente = 'Produção'`). `ApuracaoDaSituacao`
  mapeia a situação: sem RTC ou grupo regular descartado vira `matSemCredito` nos dois tributos;
  CBS zerada vira `matSemCredito` só na CBS.
- Sem linha de regime, linha inválida, marco inativo etc.: o custo trata como sem crédito. **O custo
  nunca valida, bloqueia nem calcula tributos.** Não há `try/except` local: a exceção segue para o
  tratamento já existente da rotina.

## Importação própria

O ajuste é `Arredondar4(max(DespesasAduaneiras, 0) + max(Iof, 0), Quantidade)`, lido de
`valor_despadu_ii` e `valor_iof_ii` **de cada linha de produto**, sem olhar o cabeçalho. Vale
também antes de 2027 (sem portão de data) e entra nos três custos. Não há desconto da DI e o
**AFRMM está fora do cálculo**. Despesas e IOF devem ser digitados só no item, não repetidos em
rateios. Exemplo: quantidade 4, despesas R$ 40 e IOF R$ 20 dão + R$ 15,0000 por unidade.

## Decisões do desenvolvedor que não mudam sem ele

- O custo nunca bloqueia nem faz try/except local.
- CRT 3 não consulta o regime; CRT 1/2 usam o mesmo caminho da nota de saída.
- Reposição leva o acréscimo bruto, sem dedução de crédito.
- Monofásico entra uma vez e nunca gera crédito, qualquer que seja a destinação da compra, até a
  nota fiscal passar a consumir `OP_INTERNAS_CUSTO`. O cadastro de permissão de crédito por operação
  interna (`CREDITO_REGULAR` e `CREDITO_MONOFASICO`, incluindo `Necessita de avaliação`, ver
  [Operação interna](operacao-interna.md)) não é consumido pela nota fiscal nem por
  `CustoEntradaRtcService`; permanecem valendo os padrões atuais do cálculo.
- Importação sem portão de data, sem desconto de DI, sem AFRMM; despesas e IOF lidos de todo item.

## Base do monofásico

Os campos monofásicos são exclusivos de combustíveis e derivados (MOC, layout da NF-e).
`vIBSMonoRet` e `vCBSMonoRet` indicam valores já cobrados no preço e podem ser base de dedução
quando houver direito a crédito; a destinação da compra decide esse direito.
