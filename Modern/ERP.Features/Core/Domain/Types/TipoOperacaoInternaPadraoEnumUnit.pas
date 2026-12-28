unit TipoOperacaoInternaPadraoEnumUnit;

interface

type
  TipoOperacaoInternaPadraoEnum = (
    toipNFCe,
    toipAjusteICMSST,
    toipAjusteEstoque,
    toipNFCeComplementar
  );

  TipoOperacaoInternaPadraoSet = set of TipoOperacaoInternaPadraoEnum;

const
  // A grafia nfc_op_internad_default é preservada por compatibilidade com CONFIG_SISTEMA.
  CHAVES_OP_INTERNA_PADRAO: array[TipoOperacaoInternaPadraoEnum] of string = (
    'nfc_op_internad_default',
    'nf_restituicao_icmsst_op_interna_default',
    'nf_ajuste_estoque_op_interna_default',
    'nfc_complementar_op_interna_default'
  );

implementation

end.
