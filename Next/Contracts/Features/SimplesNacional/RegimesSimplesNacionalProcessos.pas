unit RegimesSimplesNacionalProcessos;

interface

uses
  ISessionContextUnit, DateAndTimeNullableUnit, RegimeSimplesTypesUnit;

const
  ProcessoPesquisarRegime = 'CFSN001';
  ProcessoIncluirRegime = 'CFSN002';
  ProcessoAlterarRegime = 'CFSN003';
  ProcessoSalvarRegime = 'CFSN004';
  ProcessoEncerrarVigenciaRegime = 'CFSN005';
  ProcessoExcluirRegime = 'CFSN006';
  ProcessoRemoverFimVigenciaRegime = 'CFSN012';
  TabelaRegimesSimples = 'REGIME_IBS_CBS_SIMPLES';

function EmpresaTextoRegime(const ASession: ISessionContext): string;
function ChaveNegocioRegime(const ASession: ISessionContext; ARegime: RegimeApuracaoSimples;
  AInicio: TDate; const AFim: DateNullable): string;

implementation

uses
  System.SysUtils, RegimeSimplesServiceUnit;

function EmpresaTextoRegime(const ASession: ISessionContext): string;
begin
  Result := RegimeSimplesService.TextoEmpresa(ASession.EmpresaId, ASession.EmpresaNome);
end;

function ChaveNegocioRegime(const ASession: ISessionContext; ARegime: RegimeApuracaoSimples;
  AInicio: TDate; const AFim: DateNullable): string;
begin
  Result := 'Regime: empresa ' + EmpresaTextoRegime(ASession) + ' / regime ' +
    IntToStr(RegimeApuracaoSimplesCodigo(ARegime));

  if AInicio > 0 then
    Result := Result + ' / ' + RegimeSimplesService.DescreverPeriodo(AInicio, AFim)
  else
    Result := Result + ' / início não informado';
end;

end.
