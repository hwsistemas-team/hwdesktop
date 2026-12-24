unit ResolverRegimeDocumentoUseCaseUnit;

interface

uses
  SysUtils,
  TipoComunsUnit,
  ResolverRegimeSimplesUseCaseUnit,
  IMarcoFiscalVigenciaResolverUnit,
  MarcoFiscalTypesUnit,
  RegimeSimplesTypesUnit,
  ValidacaoOutputUnit,
  SituacaoSimplesDocumentoTypesUnit;

type
  ResultadoRegimeDocumento = record
  private
    FSituacao: SituacaoSimplesDocumento;
    FTpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
    FValidacoes: ValidacaoOutput;
    FMensagem: string;
  public
    class function Create(ASituacao: SituacaoSimplesDocumento;
      ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
      const AValidacoes: ValidacaoOutput): ResultadoRegimeDocumento; static;
    function LevaRtc: Boolean;
    function ExigeAtividadeSimples: Boolean;
    function UsaMotorSimples: Boolean;
    function InformaIbsNoGrupoSimples: Boolean;
    property Situacao: SituacaoSimplesDocumento read FSituacao;
    property TpRegimeIbsCbs: TipoRegimeIbsCbsSimples read FTpRegimeIbsCbs;
    property Validacoes: ValidacaoOutput read FValidacoes;
    property Mensagem: string read FMensagem;
  end;

  IResolverRegimeDocumentoUseCase = interface
    ['{D9B1C4A7-3E52-4F60-8B1D-5A7C9E2F4B83}']
    function Executar(AEmpresaId: Integer; ACrt: Integer; ADataDocumento: TDate;
      const AAmbiente: AmbienteExecucao; ARegimeSimplesAplicavel: Boolean;
      ATpRegimeDocumento: TipoRegimeIbsCbsSimples;
      AValidarTpGravado: Boolean): ResultadoRegimeDocumento;
  end;

  ResolverRegimeDocumentoUseCase = class(TInterfacedObject,
    IResolverRegimeDocumentoUseCase)
  private
    FResolverRegimeSimples: IResolverRegimeSimplesUseCase;
    FMarcoFiscal: IMarcoFiscalVigenciaResolver;
  public
    constructor Create(AResolverRegimeSimples: IResolverRegimeSimplesUseCase;
      AMarcoFiscal: IMarcoFiscalVigenciaResolver);
    destructor Destroy; override;
    function Executar(AEmpresaId: Integer; ACrt: Integer; ADataDocumento: TDate;
      const AAmbiente: AmbienteExecucao; ARegimeSimplesAplicavel: Boolean;
      ATpRegimeDocumento: TipoRegimeIbsCbsSimples;
      AValidarTpGravado: Boolean): ResultadoRegimeDocumento;
  end;

implementation

uses
  DateTimeServiceUnit,
  MarcoFiscalConstantsUnit,
  RegimeSimplesValidacaoFactoryUnit,
  SituacaoSimplesDocumentoServiceUnit;

function DescricaoCurtaTipoRegime(ATipo: TipoRegimeIbsCbsSimples): string;
begin
  case ATipo of
    trisSnRegimeRegular:
      Result := '1 - regime regular do IBS e da CBS';
    trisPendenteCrt1:
      Result := '2 - opção pendente pelo CRT 1';
    trisPendenteCrt2:
      Result := '3 - opção pendente pelo CRT 2';
    trisPendenteRegimeRegular:
      Result := '4 - opção pendente com regime regular do IBS e da CBS';
  else
    Result := 'não informado';
  end;
end;

function MensagemValidacoes(const AValidacoes: ValidacaoOutput): string;
var
  I: Integer;
begin
  Result := '';
  for I := Low(AValidacoes.Validacoes) to High(AValidacoes.Validacoes) do
  begin
    if Result <> '' then
      Result := Result + sLineBreak;
    Result := Result + AValidacoes.Validacoes[I].Detalhe;
  end;
end;

{ ResultadoRegimeDocumento }

class function ResultadoRegimeDocumento.Create(ASituacao: SituacaoSimplesDocumento;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
  const AValidacoes: ValidacaoOutput): ResultadoRegimeDocumento;
begin
  Result.FSituacao := ASituacao;
  Result.FTpRegimeIbsCbs := ATpRegimeIbsCbs;
  Result.FValidacoes := AValidacoes;
  Result.FMensagem := MensagemValidacoes(AValidacoes);
end;

function ResultadoRegimeDocumento.LevaRtc: Boolean;
begin
  Result := FSituacao <> ssdSemRtc;
end;

function ResultadoRegimeDocumento.ExigeAtividadeSimples: Boolean;
begin
  Result := FSituacao in [ssdSnRegimeRegular, ssdSnPleno, ssdSnSublimite,
    ssdPendenteCrt1, ssdPendenteCrt2, ssdPendenteRegimeRegular];
end;

function ResultadoRegimeDocumento.UsaMotorSimples: Boolean;
begin
  Result := FSituacao in [ssdSnPleno, ssdSnSublimite, ssdPendenteCrt1,
    ssdPendenteCrt2];
end;

function ResultadoRegimeDocumento.InformaIbsNoGrupoSimples: Boolean;
begin
  Result := FSituacao in [ssdSnPleno, ssdPendenteCrt1];
end;

{ ResolverRegimeDocumentoUseCase }

constructor ResolverRegimeDocumentoUseCase.Create(
  AResolverRegimeSimples: IResolverRegimeSimplesUseCase;
  AMarcoFiscal: IMarcoFiscalVigenciaResolver);
begin
  FResolverRegimeSimples := AResolverRegimeSimples;
  FMarcoFiscal := AMarcoFiscal;
end;

destructor ResolverRegimeDocumentoUseCase.Destroy;
begin
  FResolverRegimeSimples := nil;
  FMarcoFiscal := nil;
  inherited;
end;

function ResolverRegimeDocumentoUseCase.Executar(AEmpresaId: Integer;
  ACrt: Integer; ADataDocumento: TDate; const AAmbiente: AmbienteExecucao;
  ARegimeSimplesAplicavel: Boolean;
  ATpRegimeDocumento: TipoRegimeIbsCbsSimples;
  AValidarTpGravado: Boolean): ResultadoRegimeDocumento;
var
  Regime: ResultadoRegimeSimples;
  Situacao: ResultadoSituacaoSimplesDocumento;
  Validacoes: ValidacaoOutput;
  ExisteRegistro, MarcoAtivo: Boolean;
  Apuracao: RegimeApuracaoSimples;
  TpRegimeVigente: TipoRegimeIbsCbsSimples;
  Incoerencia: string;
begin
  Validacoes := ValidacaoOutput.Create;
  ExisteRegistro := False;
  Apuracao := rasNaoDefinido;
  TpRegimeVigente := trisNaoInformado;

  if ARegimeSimplesAplicavel then
  begin
    Regime := FResolverRegimeSimples.Executar(AEmpresaId, ADataDocumento);

    if Regime.Situacao = srsErro then
    begin
      Validacoes.Add(Regime.Mensagem);
      Result := ResultadoRegimeDocumento.Create(ssdSemRtc, trisNaoInformado,
        Validacoes);
      Exit;
    end;

    ExisteRegistro := Regime.Situacao = srsHabilitado;
    Apuracao := Regime.Regime;
    TpRegimeVigente := Regime.TpRegimeIbsCbs;

    if ExisteRegistro then
    begin
      Incoerencia := RegimeSimplesValidacaoFactory.IncoerenciaComCrt(ACrt, TpRegimeVigente, Apuracao);

      if Incoerencia <> '' then
      begin
        Validacoes.Add('O regime do Simples Nacional vigente em ' + DateService.ParseLocal(ADataDocumento) +
          ' é incoerente com o CRT da nota. ' + Incoerencia +
          ' Corrija o cadastro de regimes ou o CRT da nota.');
        Result := ResultadoRegimeDocumento.Create(ssdSemRtc, trisNaoInformado,
          Validacoes);
        Exit;
      end;
    end;
  end
  else
    TpRegimeVigente := ATpRegimeDocumento;

  MarcoAtivo := ARegimeSimplesAplicavel and FMarcoFiscal.EstaAtiva(
    ChaveMarcoFiscal.Create(CHAVE_NFE_NT2026005_SN), AAmbiente, ADataDocumento);

  Situacao := SituacaoSimplesDocumentoService.Determinar(ACrt, ExisteRegistro,
    Apuracao, TpRegimeVigente, ADataDocumento, MarcoAtivo,
    AAmbiente.Tipo = aeHomologacao, ARegimeSimplesAplicavel, Validacoes);

  if AValidarTpGravado and ARegimeSimplesAplicavel and Situacao.LevaRtc and
    (ATpRegimeDocumento <> Situacao.TpRegimeIbsCbsEsperado) then
    Validacoes.Add(Format(
      'O tipo de regime IBS/CBS da nota (%s) difere do regime do Simples ' +
      'Nacional vigente em %s (%s). Atualize o regime da nota.',
      [DescricaoCurtaTipoRegime(ATpRegimeDocumento),
       DateService.ParseLocal(ADataDocumento),
       DescricaoCurtaTipoRegime(Situacao.TpRegimeIbsCbsEsperado)]));

  Result := ResultadoRegimeDocumento.Create(Situacao.Situacao,
    Situacao.TpRegimeIbsCbsEsperado, Validacoes);
end;

end.
