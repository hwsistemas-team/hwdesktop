unit ParametrizacaoSimplesNacionalUnit;

// Java: sem classe correspondente; agregado das linhas da carga (Port A)

interface

uses
  TipoReceitaBrutaSimplesUnit,
  RegimeApuracaoSimplesUnit,
  EnquadramentoRegimeSimplesUnit,
  TipoDfeCalculoSimplesUnit,
  AtividadeSimplesNacionalUnit,
  TipoDfeAtividadeSimplesNacionalUnit,
  TransicaoAliquotaCompraGovSimplesUnit;

const
  // Versao da carga exigida pelo motor; o adaptador a compara por igualdade estrita.
  // Ao subir a versão: o CHECK CK_RTC_ERSN_TPREGIMEIBSCBS (scripts/versoes/029.sql)
  // aceita NULL, 1 e 2, os valores que o motor oficial enquadra hoje. O ERP emula a
  // linha 6 da NT no item (TpRegimeMotorSimples), por isso não precisa de enquadramento
  // com 3 ou 4. Se a carga nova trouxer enquadramento com 3 ou 4, ela é recusada:
  // afrouxar o CHECK, mantendo o NULL, e rever a emulação.
  VERSAO_CARGA_SIMPLES_SUPORTADA = 73;

type
  ParametrizacaoSimplesNacional = record
  private
    FVersaoCarga: Integer;
    FTiposReceita: TipoReceitaBrutaSimplesArray;
    FRegimes: RegimeApuracaoSimplesArray;
    FEnquadramentos: EnquadramentoRegimeSimplesArray;
    FTiposDfeCalculo: TipoDfeCalculoSimplesArray;
    FAtividades: AtividadeSimplesNacionalArray;
    FTiposDfeAtividade: TipoDfeAtividadeSimplesNacionalArray;
    FTransicoes: TransicaoAliquotaCompraGovSimplesArray;
  public
    class function Create(AVersaoCarga: Integer;
      const ATiposReceita: TipoReceitaBrutaSimplesArray;
      const ARegimes: RegimeApuracaoSimplesArray;
      const AEnquadramentos: EnquadramentoRegimeSimplesArray;
      const ATiposDfeCalculo: TipoDfeCalculoSimplesArray;
      const AAtividades: AtividadeSimplesNacionalArray;
      const ATiposDfeAtividade: TipoDfeAtividadeSimplesNacionalArray;
      const ATransicoes: TransicaoAliquotaCompraGovSimplesArray):
      ParametrizacaoSimplesNacional; static;
    property VersaoCarga: Integer read FVersaoCarga;
    property TiposReceita: TipoReceitaBrutaSimplesArray read FTiposReceita;
    property Regimes: RegimeApuracaoSimplesArray read FRegimes;
    property Enquadramentos: EnquadramentoRegimeSimplesArray
      read FEnquadramentos;
    property TiposDfeCalculo: TipoDfeCalculoSimplesArray read FTiposDfeCalculo;
    property Atividades: AtividadeSimplesNacionalArray read FAtividades;
    property TiposDfeAtividade: TipoDfeAtividadeSimplesNacionalArray
      read FTiposDfeAtividade;
    property Transicoes: TransicaoAliquotaCompraGovSimplesArray
      read FTransicoes;
  end;

implementation

class function ParametrizacaoSimplesNacional.Create(AVersaoCarga: Integer;
  const ATiposReceita: TipoReceitaBrutaSimplesArray;
  const ARegimes: RegimeApuracaoSimplesArray;
  const AEnquadramentos: EnquadramentoRegimeSimplesArray;
  const ATiposDfeCalculo: TipoDfeCalculoSimplesArray;
  const AAtividades: AtividadeSimplesNacionalArray;
  const ATiposDfeAtividade: TipoDfeAtividadeSimplesNacionalArray;
  const ATransicoes: TransicaoAliquotaCompraGovSimplesArray):
  ParametrizacaoSimplesNacional;
begin
  Result.FVersaoCarga := AVersaoCarga;
  Result.FTiposReceita := ATiposReceita;
  Result.FRegimes := ARegimes;
  Result.FEnquadramentos := AEnquadramentos;
  Result.FTiposDfeCalculo := ATiposDfeCalculo;
  Result.FAtividades := AAtividades;
  Result.FTiposDfeAtividade := ATiposDfeAtividade;
  Result.FTransicoes := ATransicoes;
end;

end.
