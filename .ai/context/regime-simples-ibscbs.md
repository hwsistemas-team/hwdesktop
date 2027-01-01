---
name: regime-simples-ibscbs
description: Regras que decidem os grupos gIBSCBS e gTribSN da NF-e e da NFC-e do emitente do Simples Nacional (NT 2026.005), o cadastro do regime do Simples e as fronteiras com a NFS-e e com o ACBr.
---

# Regime do Simples Nacional no IBS/CBS (NF-e e NFC-e)

Consulte esta página ao alterar a decisão dos grupos da reforma para emitentes CRT 1 ou 2,
o cadastro do regime do Simples ou a entrega desses grupos ao ACBr. A fonte normativa é a
NT 2026.005 (tabela "Como Preencher" e a página 2.1, que cria a tag C21a), que vale só para a
NF-e e a NFC-e.

## Vocabulário

- **CRT**: regime tributário do emitente (1 Simples, 2 Simples com excesso de sublimite,
  3 Regime Normal, 4 MEI). Na NF-e e na NFC-e vem gravado no documento. No cadastro do
  regime é derivado do texto de `EMPRESA.REGIME` por `CrtDoRegimeDaEmpresa`
  (`RegimeSimplesTypesUnit.pas`): "SIMPLES" dá 1, texto com "SIMPLES / EXCESSO" dá 2, outro dá 3.
- **`RegimeIbsCbsNFeNFCe`**: o regime do IBS e da CBS do Simples que a NF-e e a NFC-e usam;
  é o campo que a NT chama de tpRegimeIBSCBS. Valores: não informado; 1 = CRT 1 ou 2 que optaram
  pelo regime regular do IBS e da CBS; 2 e 3 = CRT 3 com pedido do Simples pendente pelo CRT 1 e
  pelo CRT 2, sem regime regular; 4 = CRT 3 pendente, com regime regular. O CRT 3 com valor 2, 3
  ou 4 é tratado como regime regular para os demais fins. No código é `TipoRegimeIbsCbsSimples`,
  na coluna `TP_REGIME_IBSCBS`; o motor `Fiscal.Calculos.SN` e a DEC-14 mantêm o nome da NT.
- **`RegimeIbsCbsNFSe`**: o regime do IBS e da CBS do Simples que a NFS-e usa, com os valores
  1 = IBS e CBS no DAS, 2 = CBS no DAS e IBS regular, 3 = IBS e CBS regulares. No código é
  `RegimeApuracaoSimples`, na coluna `REGIME` de `REGIME_IBS_CBS_SIMPLES`. **Não é o CRT** e não
  consta da NT.

Os dois campos moram na mesma linha do cadastro, mas cada documento lê o seu: a NF-e e a NFC-e
leem só o `RegimeIbsCbsNFeNFCe`, e a NFS-e, que a NT não atende, lê só o `RegimeIbsCbsNFSe`.

## Quem decide os grupos

A NF-e e a NFC-e decidem os grupos só por CRT e `RegimeIbsCbsNFeNFCe`
(`SituacaoSimplesDocumentoService.Determinar`). O `RegimeIbsCbsNFSe` não entra na decisão.

| Linha da NT | CRT | RegimeIbsCbsNFeNFCe | gIBSCBS | gIBSSN | gCBSSN | Situação |
|---|---|---|---|---|---|---|
| 1 e 2 | 1 ou 2 | 1 | sim | não | não | `ssdSnRegimeRegular` |
| 3 | 1 | não informado | não | sim | sim | `ssdSnPleno` |
| 4 | 2 | não informado | sim, CBS zerada | não | sim | `ssdSnSublimite` |
| 5 | 3 | 2 | sim | sim | sim | `ssdPendenteCrt1` |
| 6 | 3 | 3 | sim | não | sim | `ssdPendenteCrt2` |
| 7 | 3 | 4 | sim | não | não | `ssdPendenteRegimeRegular` |

CRT 3 sem `RegimeIbsCbsNFeNFCe` é Regime Normal (`ssdRegimeNormal`); CRT 4 não leva os grupos.
O teste de conformidade com a tabela é `Test_ResolverTributosRtcItemTabelaNt.pas`.

## Existência do tributo e tipo de regra

- São duas decisões separadas. O regime e o marco fiscal dizem se o tributo existe no documento
  (`ResolverRegimeDocumentoUseCase`, `LevaRtc`). O tipo de regra do item (Automática, Manual ou
  Nenhuma) só diz como calcular um tributo que existe.
- O item da NF-e sem registro não informa tipo de regra (`CreateSemTipoRegra`). O
  `ResolverTributosRtcItemUseCase` confere a existência e só então aplica o padrão do
  `TipoRegraInclusaoService`: emissão própria é Automática, exceto a devolução fora da inclusão;
  terceiro é Automática só na inclusão com operação interna. Veículo e despesa não têm regra própria.
- O registro em Nenhuma de terceiro ou de devolução própria é preservado antes dessas decisões,
  inclusive o que tem só Imposto Seletivo.
- **Documento de terceiro** usa o CRT e o `RegimeIbsCbsNFeNFCe` do cabeçalho da nota e nunca bloqueia
  por regime. Antes de 2026 e no CRT 4 o tributo não existe. No CRT 1 ou 2 sem regime regular (valor
  1), só existe a partir do marco da reforma. Nota sem CRT é tratada como Regime Normal.

## Marcos e linha de regime

- O marco do Simples é a chave `CHAVE_NFE_NT2026005_SN` (`MarcoFiscalConstantsUnit.pas`), com
  padrão de código em `MarcoFiscalPadraoRegistryUnit.pas`; um valor gravado em `MARCO_FISCAL`
  prevalece sobre o padrão. O marco da reforma é `CHAVE_RTC_IBSCBS_VIGENCIA`, lido por
  `InicioVigenciaRtc`.
- **Com linha de regime vigente** (a adesão voluntária do emitente), os grupos valem desde o início
  da vigência da linha, sem consultar os marcos; o piso é 01/01/2026. **Sem linha**, CRT 1 e 2 só
  entram depois dos dois marcos e o CRT 3 fica em Regime Normal. Motivo: nenhuma versão pode obrigar
  o cliente a cadastrar regras fiscais antes do marco da reforma, e quem optar pelos grupos da NT não
  pode depender da mudança de um marco que afeta os demais clientes.
- A carga oficial do motor do Simples começa em 01/01/2027. Nota com linha vigente e data anterior é
  recusada nas linhas 3 a 6. Para começar em 2027, a vigência da linha deve iniciar em 01/01/2027.
- A linha funciona como chave: com ela, todo documento automático da empresa exige a atividade
  (cAtivSN) e as regras fiscais, e as alíquotas efetivas são exigidas quando o motor do Simples
  roda (linhas 3 a 6). Faltando algo, a emissão é bloqueada.

## Cadastro do regime (`REGIME_IBS_CBS_SIMPLES`)

- Uma vigência aberta por empresa. Vigências já iniciadas (ativas ou encerradas) podem ser
  editadas e excluídas mesmo quando já existam documentos fiscais emitidos no período.
- A exclusão é estritamente sequencial: só é permitido excluir a vigência com maior
  `DATA_INI_VIGENCIA` da empresa. Ao excluir a vigência mais recente que estava aberta, o
  predecessor adjacente (`DATA_FIM_VIGENCIA = DATA_INI_VIGENCIA - 1`) é reaberto automaticamente;
  quando a vigência excluída já estava encerrada, o predecessor não é reaberto.
- O editor permite encerrar manualmente uma vigência (informando `DATA_FIM_VIGENCIA` válida e
  sem sobreposição, auditado via `CFSN005`) e remover a data final de uma vigência encerrada
  (permitido apenas quando não houver vigência posterior nem outra aberta, auditado via `CFSN012`).
- O início da vigência é sempre 1º de janeiro (`01/01`) ou 1º de julho (`01/07`), e o fim da
  vigência é sempre a véspera (`31/12` ou `30/06`).
- `RegimeSimplesValidacaoFactory` aplica duas regras separadas:
  1. **Regra da NT**, CRT × `RegimeIbsCbsNFeNFCe`: CRT 1 e 2 aceitam não informado ou 1; CRT 3
     aceita 2, 3 ou 4; CRT fora de 1 a 3 é recusado.
  2. **Coerência interna**, sem CRT, entre `RegimeIbsCbsNFSe` e `RegimeIbsCbsNFeNFCe`: não informado
     aceita 1 ou 2 (o 2 é o excesso de sublimite do CRT 2: IBS regular e CBS no DAS); valor 1 aceita
     2 ou 3; valor 2 aceita 1; valor 3 aceita 1; valor 4 aceita 2 ou 3.
- A regra 2 não consulta o CRT porque o `RegimeIbsCbsNFSe` é da NFS-e, que não tem o
  `RegimeIbsCbsNFeNFCe`. A NF-e e a NFC-e não leem, não validam e não bloqueiam por
  `RegimeIbsCbsNFSe`; a NFS-e continua desacoplada (nenhum código dela consome o Resolver do regime).

## Os dois motores

- O gIBSCBS vem do motor regular e o gTribSN, do motor do Simples (`Fiscal.Calculos.SN`). O item
  só chama o motor do Simples quando a situação pede gTribSN (linhas 3 a 6) e o CST não é 620.
  O contêiner do item nasce do motor regular, por isso a linha 3 o chama e descarta o gIBSCBS.
- Linha 6: o motor oficial recusa o valor 3 do regime; o ERP emula o pedido no item. Ver DEC-14 em
  `Modern/.ai/context/fiscal-calculos-decisions.md`.

## ACBr e XML

- A NF-e (`hw.nfe.classes.dx.pas`) e a NFC-e (`uDLL_ClassesNFC.pas`) usam
  `GerargIBSCBSEgTribSN := fggPelasRegrasNT`, modo em que o ACBr decide os grupos pela tabela da
  NT. O ERP repete essa regra em `acbr_regras_ibscbs`.
- **Devolução e retorno por recusa**: a tabela "Como Preencher" vale para o fornecimento (seção
  2.3). Na devolução, na nota de crédito com `tpNFCredito` 03 ou 06 e na nota de débito com
  `tpNFDebito` 09, o grupo IBSCBS do item espelha o item da nota de origem (seção 2.4). O gTribSN
  fica dentro desse grupo: só vai se o item de origem o tiver, qualquer que seja o CRT do emitente.
  É a leitura do ERP para o texto da NT; não há orientação oficial específica (dezembro de 2026).
- Exceção da NF-e (`acbr_usar_somenteg_ibscbs`): nessas notas, a DLL usa `fggSomentegIBSCBS` para
  CRT 1 e 2 sem `RegimeIbsCbsNFeNFCe` e para CRT 3 com valor 2 ou 3, se todos os itens que geram
  gIBSCBS o tiverem. No CRT 2 e no CRT 3, um item com gTribSN mantém os dois grupos na nota.
  As colunas são `TPNFCREDITO` e `TPNFDEBITO` de `NOTAFISCAL` (`scripts/versoes/027.sql`).
- O ACBr escolhe os grupos por nota, não por item. Na prática, emitentes e destinatários fazem uma
  devolução por nota de compra. Se a devolução de várias compras precisar de tratamento, ele fica no
  Editor da NF, não na DLL, que só transmite.
- A NF-e transmite o XML já assinado e gravado, por `WebServices.Envia`. O `Enviar` do ACBr gera o
  XML de novo com a configuração global e perde a exceção acima.
