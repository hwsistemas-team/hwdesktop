unit SituacaoSimplesDocumentoTypesUnit;

interface

uses
  SysUtils,
  TipoComunsUnit,
  RegimeSimplesTypesUnit;

type
  SituacaoSimplesDocumento = (
    ssdSemRtc,
    ssdSnRegimeRegular,
    ssdSnPleno,
    ssdSnSublimite,
    ssdPendenteCrt1,
    ssdPendenteCrt2,
    ssdPendenteRegimeRegular,
    ssdRegimeNormal
  );

  ResultadoSituacaoSimplesDocumento = record
  private
    FSituacao: SituacaoSimplesDocumento;
    FTpRegimeIbsCbsEsperado: TipoRegimeIbsCbsSimples;
  public
    class function Create(ASituacao: SituacaoSimplesDocumento;
      ATpRegimeIbsCbsEsperado: TipoRegimeIbsCbsSimples): ResultadoSituacaoSimplesDocumento; static;
    function LevaRtc: Boolean;
    function ExigeAtividadeSimples: Boolean;
    function UsaMotorSimples: Boolean;
    function DescartaGrupoIbsCbsRegular: Boolean;
    function ZeraCbsRegular: Boolean;
    function InformaIbsNoGrupoSimples: Boolean;
    property Situacao: SituacaoSimplesDocumento read FSituacao;
    property TpRegimeIbsCbsEsperado: TipoRegimeIbsCbsSimples read FTpRegimeIbsCbsEsperado;
  end;

function InicioRtcRegimeNormal: TDate;
function InicioTributacaoSnRtc: TDate;
function SituacaoSimplesDocumentoDescricao(ASituacao: SituacaoSimplesDocumento): string;

implementation

uses
  InicioVigenciaRtcUnit;

function InicioRtcRegimeNormal: TDate;
begin
  Result := EncodeDate(2026, 1, 1);
end;

function InicioTributacaoSnRtc: TDate;
begin
  Result := InicioVigenciaRtc.DataIbsCbs;
end;

function SituacaoSimplesDocumentoDescricao(
  ASituacao: SituacaoSimplesDocumento): string;
begin
  case ASituacao of
    ssdSemRtc:
      Result := 'sem RTC';
    ssdSnRegimeRegular:
      Result := 'Simples Nacional com regime regular do IBS e da CBS';
    ssdSnPleno:
      Result := 'Simples Nacional sem regime regular do IBS e da CBS';
    ssdSnSublimite:
      Result := 'Simples Nacional com excesso de sublimite sem regime regular do IBS e da CBS';
    ssdPendenteCrt1:
      Result := 'Regime Normal com opção pendente pelo CRT 1';
    ssdPendenteCrt2:
      Result := 'Regime Normal com opção pendente pelo CRT 2';
    ssdPendenteRegimeRegular:
      Result := 'Regime Normal com opção pendente e regime regular do IBS e da CBS';
    ssdRegimeNormal:
      Result := 'Regime Normal';
  end;
end;

{ ResultadoSituacaoSimplesDocumento }

class function ResultadoSituacaoSimplesDocumento.Create(
  ASituacao: SituacaoSimplesDocumento;
  ATpRegimeIbsCbsEsperado: TipoRegimeIbsCbsSimples): ResultadoSituacaoSimplesDocumento;
begin
  Result.FSituacao := ASituacao;
  Result.FTpRegimeIbsCbsEsperado := ATpRegimeIbsCbsEsperado;
end;

function ResultadoSituacaoSimplesDocumento.LevaRtc: Boolean;
begin
  Result := FSituacao <> ssdSemRtc;
end;

function ResultadoSituacaoSimplesDocumento.ExigeAtividadeSimples: Boolean;
begin
  Result := FSituacao in [ssdSnRegimeRegular, ssdSnPleno, ssdSnSublimite,
    ssdPendenteCrt1, ssdPendenteCrt2, ssdPendenteRegimeRegular];
end;

function ResultadoSituacaoSimplesDocumento.UsaMotorSimples: Boolean;
begin
  Result := FSituacao in [ssdSnPleno, ssdSnSublimite, ssdPendenteCrt1,
    ssdPendenteCrt2];
end;

function ResultadoSituacaoSimplesDocumento.DescartaGrupoIbsCbsRegular: Boolean;
begin
  Result := FSituacao = ssdSnPleno;
end;

function ResultadoSituacaoSimplesDocumento.ZeraCbsRegular: Boolean;
begin
  Result := FSituacao = ssdSnSublimite;
end;

function ResultadoSituacaoSimplesDocumento.InformaIbsNoGrupoSimples: Boolean;
begin
  Result := FSituacao in [ssdSnPleno, ssdPendenteCrt1];
end;

end.
