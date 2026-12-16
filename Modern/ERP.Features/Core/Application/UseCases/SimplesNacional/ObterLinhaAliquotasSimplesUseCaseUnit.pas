unit ObterLinhaAliquotasSimplesUseCaseUnit;

interface

uses
  TipoComunsUnit,
  IAliquotasEfetivasSimplesRepositoryUnit,
  ResolverRegimeSimplesUseCaseUnit,
  RegimeSimplesTypesUnit,
  AliquotasEfetivasSimplesEtdUnit,
  LinhaAliquotasSimplesModelUnit;

type
  IObterLinhaAliquotasSimplesUseCase = interface
    ['{8A4776A2-D18B-4D50-8A0D-E9AABBB060EC}']
    function Executar(AEmpresaId: Integer; ADataFiscal: TDate): LinhaAliquotasSimplesModel;
    // A apuracao ja foi determinada pelo documento na data real; a busca nao
    // reavalia o regime vigente na data de referencia do calculo.
    function ExecutarComApuracao(AEmpresaId: Integer; ADataFiscal: TDate;
      AApuracao: RegimeApuracaoSimples): LinhaAliquotasSimplesModel;
  end;

  ObterLinhaAliquotasSimplesUseCase = class(TInterfacedObject, IObterLinhaAliquotasSimplesUseCase)
  private
    FAliquotasRepo: IAliquotasEfetivasSimplesRepository;
    FResolverRegimeSimples: IResolverRegimeSimplesUseCase;
    function CalcularAvisos(ARegime: RegimeApuracaoSimples;
      const AAliquotas: AliquotasEfetivasSimplesEtd): TArrayString;
    function MontarLinha(AEmpresaId: Integer; ADataFiscal: TDate;
      AApuracao: RegimeApuracaoSimples): LinhaAliquotasSimplesModel;
  public
    constructor Create(AAliquotasRepo: IAliquotasEfetivasSimplesRepository;
      AResolverRegimeSimples: IResolverRegimeSimplesUseCase);
    destructor Destroy; override;
    function Executar(AEmpresaId: Integer; ADataFiscal: TDate): LinhaAliquotasSimplesModel;
    function ExecutarComApuracao(AEmpresaId: Integer; ADataFiscal: TDate;
      AApuracao: RegimeApuracaoSimples): LinhaAliquotasSimplesModel;
  end;

implementation

uses
  SysUtils,
  RegimeSimplesServiceUnit,
  DateTimeServiceUnit,
  AliquotasSimplesTypesUnit;

function TemAlgumIbs(const AAliquotas: AliquotasEfetivasSimplesEtd): Boolean;
begin
  Result := AAliquotas.AnexoI.PIBS.HasValue or AAliquotas.AnexoII.PIBS.HasValue or
    AAliquotas.AnexoIII.PIBS.HasValue or AAliquotas.AnexoIIISemRedistribuicao.PIBS.HasValue or
    AAliquotas.AnexoIV.PIBS.HasValue or AAliquotas.AnexoIVSemRedistribuicao.PIBS.HasValue or
    AAliquotas.AnexoV.PIBS.HasValue or AAliquotas.AnexoVSemRedistribuicao.PIBS.HasValue;
end;

{ ObterLinhaAliquotasSimplesUseCase }

constructor ObterLinhaAliquotasSimplesUseCase.Create(
  AAliquotasRepo: IAliquotasEfetivasSimplesRepository;
  AResolverRegimeSimples: IResolverRegimeSimplesUseCase);
begin
  FAliquotasRepo := AAliquotasRepo;
  FResolverRegimeSimples := AResolverRegimeSimples;
end;

destructor ObterLinhaAliquotasSimplesUseCase.Destroy;
begin
  FResolverRegimeSimples := nil;
  inherited;
end;

function ObterLinhaAliquotasSimplesUseCase.CalcularAvisos(ARegime: RegimeApuracaoSimples;
  const AAliquotas: AliquotasEfetivasSimplesEtd): TArrayString;
begin
  SetLength(Result, 0);

  if (ARegime = rasCbsNoDASIbsRegular) and TemAlgumIbs(AAliquotas) then
  begin
    SetLength(Result, 1);
    Result[0] := AvisoIbsComRegimeRegular(PeriodoSimplesExibicao(AAliquotas.Periodo));
  end;
end;

function ObterLinhaAliquotasSimplesUseCase.MontarLinha(AEmpresaId: Integer;
  ADataFiscal: TDate; AApuracao: RegimeApuracaoSimples): LinhaAliquotasSimplesModel;
var
  periodo: string;
  aliquotas: AliquotasEfetivasSimplesEtd;
  avisos: TArrayString;
  empresaTexto: string;
  mensagem: string;
begin
  empresaTexto := RegimeSimplesService.TextoEmpresa(AEmpresaId, '');
  periodo := FormatDateTime('yyyymm', ADataFiscal);
  aliquotas := FAliquotasRepo.ObterPorPeriodo(AEmpresaId, periodo);

  if aliquotas = nil then
  begin
    mensagem := 'Empresa ' + empresaTexto + ': não há linha de alíquotas efetivas do Simples Nacional ' +
      'para o período ' + PeriodoSimplesExibicao(periodo) + '.';
    Result := LinhaAliquotasSimplesModel.CriarAusente(AEmpresaId, ADataFiscal,
      AApuracao, periodo, mensagem);
    Exit;
  end;

  try
    avisos := CalcularAvisos(AApuracao, aliquotas);
    Result := LinhaAliquotasSimplesModel.CriarEncontrada(AEmpresaId, ADataFiscal,
      aliquotas, AApuracao, avisos);
  finally
    aliquotas.Free();
  end;
end;

function ObterLinhaAliquotasSimplesUseCase.Executar(AEmpresaId: Integer;
  ADataFiscal: TDate): LinhaAliquotasSimplesModel;
var
  resultado: ResultadoRegimeSimples;
  empresaTexto: string;
  mensagem: string;
begin
  resultado := FResolverRegimeSimples.Executar(AEmpresaId, ADataFiscal);

  if resultado.Situacao = srsErro then
  begin
    Result := LinhaAliquotasSimplesModel.CriarErro(AEmpresaId, ADataFiscal, resultado.Mensagem);
    Exit;
  end;

  if resultado.Situacao = srsDesligado then
  begin
    Result := LinhaAliquotasSimplesModel.CriarNaoSeAplica(AEmpresaId, ADataFiscal,
      resultado.Regime, resultado.Mensagem);
    Exit;
  end;

  if resultado.Regime = rasAmbosRegulares then
  begin
    empresaTexto := RegimeSimplesService.TextoEmpresa(AEmpresaId, '');
    mensagem := 'Empresa ' + empresaTexto + ': o regime IBS/CBS do Simples Nacional é IBS e CBS no regime ' +
      'regular em ' + DateService.ParseLocal(ADataFiscal) + '; a linha de alíquotas não se aplica.';
    Result := LinhaAliquotasSimplesModel.CriarNaoSeAplica(AEmpresaId, ADataFiscal,
      resultado.Regime, mensagem);
    Exit;
  end;

  Result := MontarLinha(AEmpresaId, ADataFiscal, resultado.Regime);
end;

function ObterLinhaAliquotasSimplesUseCase.ExecutarComApuracao(
  AEmpresaId: Integer; ADataFiscal: TDate;
  AApuracao: RegimeApuracaoSimples): LinhaAliquotasSimplesModel;
begin
  Result := MontarLinha(AEmpresaId, ADataFiscal, AApuracao);
end;
end.
