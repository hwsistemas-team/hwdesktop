unit DecisaoCortePisCofinsServiceUnit;

interface

uses
  SysUtils,
  TipoComunsUnit,
  MarcoFiscalTypesUnit,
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
      const AOrigemData: string;
      const ADataIndicio: TDate
    ): DecisaoCortePisCofins;
  end;

implementation

uses
  DateUtils,
  MarcoFiscalConstantsUnit;

function FormatarData(const AData: TDate): string;
begin
  if AData > 0 then
    Result := FormatDateTime('dd/mm/yyyy', AData)
  else
    Result := 'ausente';
end;

function DescricaoFonte(const AFonte: TFonteMarcoFiscal): string;
begin
  case AFonte of
    fmfLocal: Result := 'marco fiscal local';
    fmfPadraoFonte: Result := 'padrão de fonte do marco fiscal';
    fmfNenhuma: Result := 'sem fonte';
  else
    Result := 'fonte desconhecida';
  end;
end;

function FormatarMarco(const ADataMarco: DataVigencia): string;
begin
  if ADataMarco.HasValue then
    Result := FormatarData(ADataMarco.Valor)
  else
    Result := 'indisponível';
end;

function DescricaoSituacao(
  const ASituacao: TSituacaoCortePisCofins;
  const ADataIndicio: TDate
): string;
begin
  case ASituacao of
    scpAplica: Result := 'Fato gerador anterior ao marco; PIS/Cofins próprios aplicam-se.';
    scpExtinto: Result := 'Fato gerador a partir do marco; PIS/Cofins próprios extintos.';
    scpIndicioArt408: Result := 'Indício do art. 408 pela nota substituída de '
      + FormatarData(ADataIndicio) + '.';
    scpDataAusente: Result := 'Sem data do fato gerador; marco não consultado.';
    scpMarcoIndisponivel: Result := 'Sem marco fiscal disponível para a chave.';
  else
    Result := '';
  end;
end;

function CriarFundamento(
  const ASituacao: TSituacaoCortePisCofins;
  const ADataFatoGerador: TDate;
  const AOrigemData: string;
  const AFonteMarco: TFonteMarcoFiscal;
  const ADataMarco: DataVigencia;
  const ADataIndicio: TDate
): string;
begin
  Result := 'Data: ' + FormatarData(ADataFatoGerador)
    + '; origem: ' + AOrigemData
    + '; fonte: ' + DescricaoFonte(AFonteMarco)
    + '; marco: ' + FormatarMarco(ADataMarco) + '. '
    + DescricaoSituacao(ASituacao, ADataIndicio);
end;

constructor DecisaoCortePisCofinsService.Create(AResolver: IMarcoFiscalVigenciaResolver);
begin
  inherited Create;
  FResolver := AResolver;
end;

function DecisaoCortePisCofinsService.Decidir(
  const ADataFatoGerador: TDate;
  const AOrigemData: string;
  const ADataIndicio: TDate
): DecisaoCortePisCofins;
var
  Resultado: ResultadoVigenciaFiscal;
  Fonte: TFonteMarcoFiscal;
  DataMarco: DataVigencia;
begin
  if ADataFatoGerador <= 0 then
  begin
    Result := DecisaoCortePisCofins.Create(
      scpDataAusente, ADataFatoGerador, AOrigemData, fmfNenhuma,
      DataVigencia.NullInstance,
      CriarFundamento(scpDataAusente, ADataFatoGerador, AOrigemData,
        fmfNenhuma, DataVigencia.NullInstance, ADataIndicio)
    );
    Exit;
  end;

  Resultado := FResolver.Resolver(
    ChaveMarcoFiscal.Create(CHAVE_PISCOFINS_EXTINCAO_CORTE),
    AmbienteExecucao.Producao,
    ADataFatoGerador
  );

  Fonte := Resultado.Fonte;
  DataMarco := Resultado.DataMarco;

  if Resultado.SemFonte then
  begin
    Result := DecisaoCortePisCofins.Create(
      scpMarcoIndisponivel, ADataFatoGerador, AOrigemData, Fonte, DataMarco,
      CriarFundamento(scpMarcoIndisponivel, ADataFatoGerador, AOrigemData,
        Fonte, DataMarco, ADataIndicio)
    );
    Exit;
  end;

  if not Resultado.Ativa then
  begin
    Result := DecisaoCortePisCofins.Create(
      scpAplica, ADataFatoGerador, AOrigemData, Fonte, DataMarco,
      CriarFundamento(scpAplica, ADataFatoGerador, AOrigemData,
        Fonte, DataMarco, ADataIndicio)
    );
    Exit;
  end;

  if (ADataIndicio > 0) and (DateOf(ADataIndicio) < DataMarco.Valor) then
  begin
    Result := DecisaoCortePisCofins.Create(
      scpIndicioArt408, ADataFatoGerador, AOrigemData, Fonte, DataMarco,
      CriarFundamento(scpIndicioArt408, ADataFatoGerador, AOrigemData,
        Fonte, DataMarco, ADataIndicio)
    );
    Exit;
  end;

  Result := DecisaoCortePisCofins.Create(
    scpExtinto, ADataFatoGerador, AOrigemData, Fonte, DataMarco,
    CriarFundamento(scpExtinto, ADataFatoGerador, AOrigemData,
      Fonte, DataMarco, ADataIndicio)
  );
end;

end.
