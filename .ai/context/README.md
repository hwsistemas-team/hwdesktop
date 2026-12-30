# Contexto do ERP

Use este índice para localizar o contexto pertinente à demanda. Cada entrada
indica quando consultar a página.

## Como o ERP funciona

- Visão geral do HWDESKTOP, incluindo os limites entre Legado, Modern e as
  DLLs de emissão. [Visão geral do ERP](hwdesktop-overview.md)
- Emissão de NF-e e NFC-e por emitente do Simples Nacional na reforma tributária: quais grupos
  do IBS e da CBS gerar (NT 2026.005), cadastro do regime do Simples e limites com a NFS-e e o
  ACBr. [Regime do Simples no IBS/CBS](regime-simples-ibscbs.md)
- Custo das mercadorias das entradas de compra com IBS, CBS e IS a partir de 2027, importação
  própria e as decisões que delimitam o cálculo. [Custo das entradas com RTC](custo-entradas-rtc.md)
- Papel da operação interna, sentido (`OP_INTERNAS.SENTIDO`), modelo de configurações por assunto
  (custo e crédito de IBS/CBS em `OP_INTERNAS_CUSTO`), como a NF-e, a NFC-e e a NFS-e obtêm a
  operação, operações padrão, vínculos com empresas e tipos de venda, cadastro no Next e limites com
  as regras fiscais e o CFOP. [Operação interna](operacao-interna.md)

## Referências técnicas por módulo

### Modern

- Arquitetura, fronteiras entre camadas e organização dos módulos. [Arquitetura](../../Modern/.ai/context/project-architecture.md) · [Estrutura](../../Modern/.ai/context/project-structure.md)
- Compiladores, acesso ao banco e tecnologia usada nos projetos. [Stack](../../Modern/.ai/context/technology-stack.md)
- Sessão do usuário, empresa ativa, permissões, aprovação gerencial e auditoria. [Segurança](../../Modern/.ai/context/security-architecture.md) · [Autorização e auditoria](../../Modern/.ai/context/authorization-auditing.md)
- Fluxos de leitura e gravação de dados de fontes externas. [Sincronização de dados](../../Modern/.ai/context/data-synchronization.md)
- Formulários VCL, datasets, filtros e integração visual com o legado. [Integração da UI](../../Modern/.ai/context/ui-integration.md)
- Escolha do projeto de testes, isolamento e execução. [Estratégia de testes](../../Modern/.ai/context/testing-strategy.md)
- Conformidade da calculadora com o Java oficial, correspondência de tipos e
  regras, decisões e dados de teste. [Contexto de Fiscal.Calculos](../../Modern/.ai/context/fiscal-calculos-context.md) · [Mapeamento Java → Delphi](../../Modern/.ai/context/fiscal-calculos-java-mapping.md) · [FAQ](../../Modern/.ai/context/fiscal-calculos-faq.md) · [Decisões](../../Modern/.ai/context/fiscal-calculos-decisions.md) · [Dados de teste](../../Modern/.ai/context/fiscal-calculos-test-data.md)
