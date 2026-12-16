unit ObterAtividadeSimplesEmitenteUseCaseUnit;

interface

uses
  StringNullableUnit,
  TipoComunsUnit,
  MarcoFiscalTypesUnit,
  ResolverRegimeDocumentoUseCaseUnit,
  ResolverRegraFiscalIbsCbsTypesUnit,
  ResolverRegraFiscalIbsCbsUseCaseUnit;

type
  IObterAtividadeSimplesEmitenteUseCase = interface
    ['{4E2CEE64-2C1E-4355-9EEA-AE00F30D7231}']
    // Nulo quando o regime do emitente não exige atividade ou a operação interna não a determina.
    function Executar(ACrt: Integer; const AAmbiente: AmbienteExecucao;
      const AFatosRegra: ResolverRegraFiscalIbsCbsInput): StringNullable;
  end;

  ObterAtividadeSimplesEmitenteUseCase = class(TInterfacedObject,
    IObterAtividadeSimplesEmitenteUseCase)
  private
    FResolverRegimeDocumento: IResolverRegimeDocumentoUseCase;
    FResolverRegraFiscal: IResolverRegraFiscalIbsCbsUseCase;
  public
    // Assume a posse de AResolverRegraFiscal.
    constructor Create(AResolverRegimeDocumento: IResolverRegimeDocumentoUseCase;
      AResolverRegraFiscal: IResolverRegraFiscalIbsCbsUseCase);
    destructor Destroy; override;
    function Executar(ACrt: Integer; const AAmbiente: AmbienteExecucao;
      const AFatosRegra: ResolverRegraFiscalIbsCbsInput): StringNullable;
  end;

implementation

uses
  SysUtils,
  RegimeSimplesTypesUnit;

constructor ObterAtividadeSimplesEmitenteUseCase.Create(
  AResolverRegimeDocumento: IResolverRegimeDocumentoUseCase;
  AResolverRegraFiscal: IResolverRegraFiscalIbsCbsUseCase);
begin
  inherited Create;
  FResolverRegimeDocumento := AResolverRegimeDocumento;
  FResolverRegraFiscal := AResolverRegraFiscal;
end;

destructor ObterAtividadeSimplesEmitenteUseCase.Destroy;
begin
  FResolverRegraFiscal.Free;
  inherited;
end;

function ObterAtividadeSimplesEmitenteUseCase.Executar(ACrt: Integer;
  const AAmbiente: AmbienteExecucao;
  const AFatosRegra: ResolverRegraFiscalIbsCbsInput): StringNullable;
var
  Regime: ResultadoRegimeDocumento;
  Regra: ResolverRegraFiscalIbsCbsResult;
begin
  Result := StringNullable.NullInstance;

  Regime := FResolverRegimeDocumento.Executar(AFatosRegra.EmpresaId, ACrt,
    AFatosRegra.Data, AAmbiente, True, trisNaoInformado, False);
  if (not Regime.ExigeAtividadeSimples) or
    (Trim(AFatosRegra.OperacaoInternaId) = '') then
    Exit;

  Regra := FResolverRegraFiscal.Executar(AFatosRegra);
  try
    if (Regra <> nil) and (Regra.Status = rrDeterminado) then
      Result := Regra.CAtivSN;
  finally
    Regra.Free;
  end;
end;

end.
