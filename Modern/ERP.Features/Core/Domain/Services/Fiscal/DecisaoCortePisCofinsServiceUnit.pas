unit DecisaoCortePisCofinsServiceUnit;

interface

uses
  SysUtils,
  TipoComunsUnit,
  DecisaoCortePisCofinsTypesUnit,
  IDecisaoCortePisCofinsServiceUnit,
  IMarcoFiscalVigenciaResolverUnit;

type
  DecisaoCortePisCofinsService = class(TInterfacedObject, IDecisaoCortePisCofinsService)
  private
    FResolver: IMarcoFiscalVigenciaResolver;
  public
    constructor Create(AResolver: IMarcoFiscalVigenciaResolver);
    function Decidir(
      const ADataFatoGerador: TDate;
      const ADataIndicio: TDate = 0
    ): TSituacaoCortePisCofins;
  end;

implementation

uses
  DateUtils,
  MarcoFiscalTypesUnit,
  MarcoFiscalConstantsUnit;

constructor DecisaoCortePisCofinsService.Create(AResolver: IMarcoFiscalVigenciaResolver);
begin
  inherited Create;
  FResolver := AResolver;
end;

function DecisaoCortePisCofinsService.Decidir(
  const ADataFatoGerador: TDate;
  const ADataIndicio: TDate
): TSituacaoCortePisCofins;
var
  Resultado: ResultadoVigenciaFiscal;
begin
  if ADataFatoGerador <= 0 then
    raise Exception.Create(
      'Data do fato gerador inválida para decidir o corte de PIS/Cofins.'
    );

  Resultado := FResolver.Resolver(
    ChaveMarcoFiscal.Create(CHAVE_PISCOFINS_EXTINCAO_CORTE),
    AmbienteExecucao.Producao,
    ADataFatoGerador
  );

  if not Resultado.Ativa then
  begin
    Result := scpAplica;
    Exit;
  end;

  if (ADataIndicio > 0) and (DateOf(ADataIndicio) < Resultado.DataMarco.Valor) then
  begin
    Result := scpIndicioArt408;
    Exit;
  end;

  Result := scpExtinto;
end;

end.
