unit ResolverTributosRtcItemInputUnit;

interface

uses
  SysUtils,
  TipoComunsUnit,
  StringNullableUnit,
  CurrencyNullableUnit,
  CalcularBaseCalculoModelUnit,
  CompraGovernamentalInputUnit,
  DFeTypesUnit,
  OperacaoFiscalCondicaoEtdUnit,
  TipoRegraTributoDFeEnumUnit,
  TributoDFeOrigemEnumUnit,
  TributoDFeContextEtdUnit,
  MarcoFiscalTypesUnit,
  RegimeSimplesTypesUnit;

type
  TipoEmissaoRtc = (
    terNormal,
    terComplemento,
    terAjuste,
    terDevolucao,
    terNfceComplementar
  );

  ResolverTributosRtcDocumentoInput = record
  private
    FModelo: Integer;
    FOrigem: TributoDFeOrigemEnum;
    FEmpresaId: Integer;
    FCrt: Integer;
    FTpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
    FDataDocumento: TDate;
    FAmbiente: AmbienteExecucao;
    FTipoEmissaoDocumento: TipoEmissaoRtc;
    FTipoEmissaoOcorrencia: TipoEmissaoOcorrencia;
    FNaturezaEmissao: NaturezaEmissaoOcorrencia;
    FTipoOrgaoPublico: TipoEnteGovEnum;
    FCMunFGIbs: Integer;
    FUF: string;
    FCompraGov: CompraGovernamentalInput;
  public
    class function Create(AModelo: Integer; AOrigem: TributoDFeOrigemEnum;
      AEmpresaId, ACrt: Integer; ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
      ADataDocumento: TDate; const AAmbiente: AmbienteExecucao;
      ATipoEmissaoDocumento: TipoEmissaoRtc;
      const ATipoEmissaoOcorrencia: TipoEmissaoOcorrencia;
      const ANaturezaEmissao: NaturezaEmissaoOcorrencia;
      ATipoOrgaoPublico: TipoEnteGovEnum; ACMunFGIbs: Integer;
      const AUF: string;
      const ACompraGov: CompraGovernamentalInput): ResolverTributosRtcDocumentoInput; static;
    property Modelo: Integer read FModelo;
    property Origem: TributoDFeOrigemEnum read FOrigem;
    property EmpresaId: Integer read FEmpresaId;
    property Crt: Integer read FCrt;
    property TpRegimeIbsCbs: TipoRegimeIbsCbsSimples read FTpRegimeIbsCbs;
    property DataDocumento: TDate read FDataDocumento;
    property Ambiente: AmbienteExecucao read FAmbiente;
    property TipoEmissaoDocumento: TipoEmissaoRtc read FTipoEmissaoDocumento;
    property TipoEmissaoOcorrencia: TipoEmissaoOcorrencia read FTipoEmissaoOcorrencia;
    property NaturezaEmissao: NaturezaEmissaoOcorrencia read FNaturezaEmissao;
    property TipoOrgaoPublico: TipoEnteGovEnum read FTipoOrgaoPublico;
    property CMunFGIbs: Integer read FCMunFGIbs;
    property UF: string read FUF;
    property CompraGov: CompraGovernamentalInput read FCompraGov;
  end;

  ResolverTributosRtcItemDadosInput = record
  private
    FNumero: Integer;
    FNcmOuNbs: string;
    FGrupoFiscalId: string;
    FBaseCalculo: BaseCalculoIbsCbsModel;
    FQuantidade: CurrencyNullable;
    FUnidade: string;
    FTipoRegra: TipoRegraTributoDFeEnum;
    FTipoRegraInformado: Boolean;
    FEmInclusao: Boolean;
    FRegraFiscalId: StringNullable;
    FCAtivSN: StringNullable;
    FIndDoacao: Boolean;
    FContextoId: string;
    FTributoPreservado: TributoDFeContextEtd;
  public
    class function Create(ANumero: Integer; const ANcmOuNbs: string;
      const AGrupoFiscalId: string;
      const ABaseCalculo: BaseCalculoIbsCbsModel;
      const AQuantidade: CurrencyNullable; const AUnidade: string;
      ATipoRegra: TipoRegraTributoDFeEnum;
      const ARegraFiscalId, ACAtivSN: StringNullable; AIndDoacao: Boolean;
      const AContextoId: string;
      ATributoPreservado: TributoDFeContextEtd): ResolverTributosRtcItemDadosInput; static;
    // Item sem IBS/CBS gravado: o tipo padrao so e definido depois de confirmada a existencia do tributo.
    class function CreateSemTipoRegra(ANumero: Integer; const ANcmOuNbs: string;
      const AGrupoFiscalId: string;
      const ABaseCalculo: BaseCalculoIbsCbsModel;
      const AQuantidade: CurrencyNullable; const AUnidade: string;
      AEmInclusao: Boolean; const AContextoId: string;
      ATributoPreservado: TributoDFeContextEtd): ResolverTributosRtcItemDadosInput; static;
    property Numero: Integer read FNumero;
    property NcmOuNbs: string read FNcmOuNbs;
    property GrupoFiscalId: string read FGrupoFiscalId;
    property BaseCalculo: BaseCalculoIbsCbsModel read FBaseCalculo;
    property Quantidade: CurrencyNullable read FQuantidade;
    property Unidade: string read FUnidade;
    property TipoRegra: TipoRegraTributoDFeEnum read FTipoRegra;
    property TipoRegraInformado: Boolean read FTipoRegraInformado;
    property EmInclusao: Boolean read FEmInclusao;
    property RegraFiscalId: StringNullable read FRegraFiscalId;
    property CAtivSN: StringNullable read FCAtivSN;
    property IndDoacao: Boolean read FIndDoacao;
    property ContextoId: string read FContextoId;
    property TributoPreservado: TributoDFeContextEtd read FTributoPreservado;
  end;

  ResolverTributosRtcItemInput = record
  private
    FDocumento: ResolverTributosRtcDocumentoInput;
    FOperacaoInternaId: string;
    FItem: ResolverTributosRtcItemDadosInput;
  public
    class function Create(const ADocumento: ResolverTributosRtcDocumentoInput;
      const AOperacaoInternaId: string;
      const AItem: ResolverTributosRtcItemDadosInput): ResolverTributosRtcItemInput; static;
    property Documento: ResolverTributosRtcDocumentoInput read FDocumento;
    property OperacaoInternaId: string read FOperacaoInternaId;
    property Item: ResolverTributosRtcItemDadosInput read FItem;
  end;

implementation

class function ResolverTributosRtcDocumentoInput.Create(AModelo: Integer;
  AOrigem: TributoDFeOrigemEnum; AEmpresaId, ACrt: Integer;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples; ADataDocumento: TDate;
  const AAmbiente: AmbienteExecucao;
  ATipoEmissaoDocumento: TipoEmissaoRtc;
  const ATipoEmissaoOcorrencia: TipoEmissaoOcorrencia;
  const ANaturezaEmissao: NaturezaEmissaoOcorrencia;
  ATipoOrgaoPublico: TipoEnteGovEnum; ACMunFGIbs: Integer;
  const AUF: string;
  const ACompraGov: CompraGovernamentalInput): ResolverTributosRtcDocumentoInput;
begin
  Result.FModelo := AModelo;
  Result.FOrigem := AOrigem;
  Result.FEmpresaId := AEmpresaId;
  Result.FCrt := ACrt;
  Result.FTpRegimeIbsCbs := ATpRegimeIbsCbs;
  Result.FDataDocumento := ADataDocumento;
  Result.FAmbiente := AAmbiente;
  Result.FTipoEmissaoDocumento := ATipoEmissaoDocumento;
  Result.FTipoEmissaoOcorrencia := ATipoEmissaoOcorrencia;
  Result.FNaturezaEmissao := ANaturezaEmissao;
  Result.FTipoOrgaoPublico := ATipoOrgaoPublico;
  Result.FCMunFGIbs := ACMunFGIbs;
  Result.FUF := AUF;
  Result.FCompraGov := ACompraGov;
end;

class function ResolverTributosRtcItemDadosInput.Create(ANumero: Integer;
  const ANcmOuNbs, AGrupoFiscalId: string;
  const ABaseCalculo: BaseCalculoIbsCbsModel;
  const AQuantidade: CurrencyNullable; const AUnidade: string;
  ATipoRegra: TipoRegraTributoDFeEnum;
  const ARegraFiscalId, ACAtivSN: StringNullable; AIndDoacao: Boolean;
  const AContextoId: string;
  ATributoPreservado: TributoDFeContextEtd): ResolverTributosRtcItemDadosInput;
begin
  Result.FNumero := ANumero;
  Result.FNcmOuNbs := ANcmOuNbs;
  Result.FGrupoFiscalId := AGrupoFiscalId;
  Result.FBaseCalculo := ABaseCalculo;
  Result.FQuantidade := AQuantidade;
  Result.FUnidade := AUnidade;
  Result.FTipoRegra := ATipoRegra;
  Result.FTipoRegraInformado := True;
  Result.FEmInclusao := False;
  Result.FRegraFiscalId := ARegraFiscalId;
  Result.FCAtivSN := ACAtivSN;
  Result.FIndDoacao := AIndDoacao;
  Result.FContextoId := AContextoId;
  Result.FTributoPreservado := ATributoPreservado;
end;

class function ResolverTributosRtcItemDadosInput.CreateSemTipoRegra(ANumero: Integer;
  const ANcmOuNbs, AGrupoFiscalId: string;
  const ABaseCalculo: BaseCalculoIbsCbsModel;
  const AQuantidade: CurrencyNullable; const AUnidade: string;
  AEmInclusao: Boolean; const AContextoId: string;
  ATributoPreservado: TributoDFeContextEtd): ResolverTributosRtcItemDadosInput;
begin
  Result := ResolverTributosRtcItemDadosInput.Create(ANumero, ANcmOuNbs,
    AGrupoFiscalId, ABaseCalculo, AQuantidade, AUnidade, tctNenhuma,
    StringNullable.NullInstance, StringNullable.NullInstance, False,
    AContextoId, ATributoPreservado);
  Result.FTipoRegraInformado := False;
  Result.FEmInclusao := AEmInclusao;
end;

class function ResolverTributosRtcItemInput.Create(
  const ADocumento: ResolverTributosRtcDocumentoInput;
  const AOperacaoInternaId: string;
  const AItem: ResolverTributosRtcItemDadosInput): ResolverTributosRtcItemInput;
begin
  Result.FDocumento := ADocumento;
  Result.FOperacaoInternaId := AOperacaoInternaId;
  Result.FItem := AItem;
end;

end.
