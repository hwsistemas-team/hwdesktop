unit StubRegimesSimplesRepositoryUnit;

interface

uses
  Contnrs,
  DateAndTimeNullableUnit,
  IRegimesSimplesRepositoryUnit,
  RegimeSimplesEtdUnit,
  RegimeSimplesTypesUnit;

const
  SEM_FIM = 0;

type
  TRegimesSimplesRepositoryStub = class(IRegimesSimplesRepository)
  private
    FVigencias: TObjectList;
    FProximoId: Integer;
    FListarChamadas: Integer;
    FListarParaGravacaoChamadas: Integer;
    FInserirChamadas: Integer;
    FAtualizarChamadas: Integer;
    FDefinirFimChamadas: Integer;
    FLimparFimChamadas: Integer;
    FExcluirChamadas: Integer;
    FUltimoIdFimDefinido: string;
    FUltimoFimDefinido: TDate;
    FUltimoIdFimLimpado: string;
    FUltimaEmpresaListada: Integer;
    FUltimaEmpresaExcluida: Integer;
    FUltimaDataExclusao: TDate;
    FFalharNaListagem: Boolean;
    FFalharNoInserir: Boolean;
    FFalharNoAtualizar: Boolean;
    FRetornarFalsoNoDefinirFim: Boolean;
    FRetornarFalsoNoLimparFim: Boolean;
    FRetornarFalsoNaExclusao: Boolean;
    FFalharNaExclusao: Boolean;
    function IndicePorId(const AId: string): Integer;
    function ListarCopias(AEmpresaId: Integer): RegimeSimplesEtdList;
  public
    constructor Create;
    destructor Destroy; override;

    function ObterPorId(const AId: string; AEmpresaId: Integer): RegimeSimplesEtd; override;
    function ListarPorEmpresa(AEmpresaId: Integer): RegimeSimplesEtdList; override;
    function ListarPorEmpresaParaGravacao(AEmpresaId: Integer): RegimeSimplesEtdList; override;
    function Inserir(const AVigencia: RegimeSimplesEtd): RegimeSimplesEtd; override;
    function Atualizar(const AVigencia: RegimeSimplesEtd): RegimeSimplesEtd; override;
    function DefinirFim(const AId: string; AEmpresaId: Integer; AFim: TDate): Boolean; override;
    function LimparFim(const AId: string; AEmpresaId: Integer): Boolean; override;
    function Excluir(const AId: string; AEmpresaId: Integer; AHoje, AInicioVigencia: TDate;
      const AFimVigencia: DateNullable; ARegime: RegimeApuracaoSimples): Boolean; override;

    procedure Semear(const AVigencia: RegimeSimplesEtd);
    procedure Alterar(const AId: string; AInicioVigencia: TDate; const AFimVigencia: DateNullable;
      ARegime: RegimeApuracaoSimples);
    function Armazenada(const AId: string): RegimeSimplesEtd;
    function Quantidade: Integer;

    property ListarChamadas: Integer read FListarChamadas;
    property ListarParaGravacaoChamadas: Integer read FListarParaGravacaoChamadas;
    property InserirChamadas: Integer read FInserirChamadas;
    property AtualizarChamadas: Integer read FAtualizarChamadas;
    property DefinirFimChamadas: Integer read FDefinirFimChamadas;
    property LimparFimChamadas: Integer read FLimparFimChamadas;
    property ExcluirChamadas: Integer read FExcluirChamadas;
    property UltimoIdFimDefinido: string read FUltimoIdFimDefinido;
    property UltimoFimDefinido: TDate read FUltimoFimDefinido;
    property UltimoIdFimLimpado: string read FUltimoIdFimLimpado;
    property UltimaEmpresaListada: Integer read FUltimaEmpresaListada;
    property UltimaEmpresaExcluida: Integer read FUltimaEmpresaExcluida;
    property UltimaDataExclusao: TDate read FUltimaDataExclusao;
    property FalharNaListagem: Boolean read FFalharNaListagem write FFalharNaListagem;
    property FalharNoInserir: Boolean read FFalharNoInserir write FFalharNoInserir;
    property FalharNoAtualizar: Boolean read FFalharNoAtualizar write FFalharNoAtualizar;
    property RetornarFalsoNoDefinirFim: Boolean
      read FRetornarFalsoNoDefinirFim write FRetornarFalsoNoDefinirFim;
    property RetornarFalsoNoLimparFim: Boolean
      read FRetornarFalsoNoLimparFim write FRetornarFalsoNoLimparFim;
    property RetornarFalsoNaExclusao: Boolean
      read FRetornarFalsoNaExclusao write FRetornarFalsoNaExclusao;
    property FalharNaExclusao: Boolean read FFalharNaExclusao write FFalharNaExclusao;
  end;

function DataDeTeste(AAno, AMes, ADia: Word): TDate;
function NovaVigenciaDeTeste(const AId: string; AEmpresaId: Integer; AInicio: TDate;
  const AFim: TDateTime; ARegime: RegimeApuracaoSimples): RegimeSimplesEtd; overload;
function NovaVigenciaDeTeste(const AId: string; AEmpresaId: Integer; AInicio: TDate;
  const AFim: TDateTime; ARegime: RegimeApuracaoSimples;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples): RegimeSimplesEtd; overload;

implementation

uses
  SysUtils;

function DataDeTeste(AAno, AMes, ADia: Word): TDate;
begin
  Result := EncodeDate(AAno, AMes, ADia);
end;

function TipoRegimeIbsCbsPadraoParaTeste(ARegime: RegimeApuracaoSimples): TipoRegimeIbsCbsSimples;
begin
  if ARegime = rasAmbosRegulares then
    Result := trisSnRegimeRegular
  else
    Result := trisNaoInformado;
end;

function NovaVigenciaDeTeste(const AId: string; AEmpresaId: Integer; AInicio: TDate;
  const AFim: TDateTime; ARegime: RegimeApuracaoSimples): RegimeSimplesEtd;
begin
  Result := NovaVigenciaDeTeste(AId, AEmpresaId, AInicio, AFim, ARegime,
    TipoRegimeIbsCbsPadraoParaTeste(ARegime));
end;

function NovaVigenciaDeTeste(const AId: string; AEmpresaId: Integer; AInicio: TDate;
  const AFim: TDateTime; ARegime: RegimeApuracaoSimples;
  ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples): RegimeSimplesEtd;
var
  fim: DateNullable;
begin
  if AFim <= 0 then
    fim := DateNullable.NullInstance()
  else
    fim := DateNullable.Create(AFim);

  Result := RegimeSimplesEtd.Create(AId, AEmpresaId, AInicio, fim, ARegime, 0, 0);
  Result.TpRegimeIbsCbs := ATpRegimeIbsCbs;
end;

function CopiarVigencia(const AOrigem: RegimeSimplesEtd): RegimeSimplesEtd;
begin
  Result := RegimeSimplesEtd.Create(AOrigem.Id, AOrigem.CodEmpresa, AOrigem.InicioVigencia,
    AOrigem.FimVigencia, AOrigem.Regime, AOrigem.DataCadastro, AOrigem.DataAlteracao);
  Result.TpRegimeIbsCbs := AOrigem.TpRegimeIbsCbs;
end;

function MesmoFim(const AAtual, AAutorizado: DateNullable): Boolean;
begin
  if AAtual.HasValue <> AAutorizado.HasValue then
    Result := False
  else if not AAtual.HasValue then
    Result := True
  else
    Result := Trunc(AAtual.Value) = Trunc(AAutorizado.Value);
end;

{ TRegimesSimplesRepositoryStub }

constructor TRegimesSimplesRepositoryStub.Create;
begin
  inherited Create(nil);

  FVigencias := TObjectList.Create(True);
end;

destructor TRegimesSimplesRepositoryStub.Destroy;
begin
  FVigencias.Free;
  inherited;
end;

function TRegimesSimplesRepositoryStub.IndicePorId(const AId: string): Integer;
var
  indice: Integer;
begin
  for indice := 0 to FVigencias.Count - 1 do
    if RegimeSimplesEtd(FVigencias[indice]).Id = AId then
    begin
      Result := indice;
      Exit;
    end;

  Result := -1;
end;

function TRegimesSimplesRepositoryStub.ListarCopias(AEmpresaId: Integer): RegimeSimplesEtdList;
var
  indice: Integer;
  vigencia: RegimeSimplesEtd;
begin
  if FFalharNaListagem then
    raise Exception.Create('Falha simulada na listagem de vigencias');

  FUltimaEmpresaListada := AEmpresaId;
  Result := RegimeSimplesEtdList.Create;

  for indice := 0 to FVigencias.Count - 1 do
  begin
    vigencia := RegimeSimplesEtd(FVigencias[indice]);

    if vigencia.CodEmpresa = AEmpresaId then
      Result.Add(CopiarVigencia(vigencia));
  end;
end;

function TRegimesSimplesRepositoryStub.ObterPorId(const AId: string;
  AEmpresaId: Integer): RegimeSimplesEtd;
var
  indice: Integer;
begin
  indice := IndicePorId(AId);

  if (indice < 0) or (RegimeSimplesEtd(FVigencias[indice]).CodEmpresa <> AEmpresaId) then
    Result := nil
  else
    Result := CopiarVigencia(RegimeSimplesEtd(FVigencias[indice]));
end;

function TRegimesSimplesRepositoryStub.ListarPorEmpresa(AEmpresaId: Integer): RegimeSimplesEtdList;
begin
  Inc(FListarChamadas);
  Result := ListarCopias(AEmpresaId);
end;

function TRegimesSimplesRepositoryStub.ListarPorEmpresaParaGravacao(
  AEmpresaId: Integer): RegimeSimplesEtdList;
begin
  Inc(FListarParaGravacaoChamadas);
  Result := ListarCopias(AEmpresaId);
end;

function TRegimesSimplesRepositoryStub.Inserir(const AVigencia: RegimeSimplesEtd): RegimeSimplesEtd;
var
  gravada: RegimeSimplesEtd;
begin
  Inc(FInserirChamadas);

  if FFalharNoInserir then
    raise Exception.Create('Falha simulada no Inserir');

  Inc(FProximoId);
  gravada := RegimeSimplesEtd.Create('NOVO-' + IntToStr(FProximoId), AVigencia.CodEmpresa,
    AVigencia.InicioVigencia, AVigencia.FimVigencia, AVigencia.Regime, Now, Now);
  gravada.TpRegimeIbsCbs := AVigencia.TpRegimeIbsCbs;
  FVigencias.Add(gravada);
  Result := CopiarVigencia(gravada);
end;

function TRegimesSimplesRepositoryStub.Atualizar(const AVigencia: RegimeSimplesEtd): RegimeSimplesEtd;
var
  indice: Integer;
begin
  Inc(FAtualizarChamadas);

  if FFalharNoAtualizar then
    raise Exception.Create('Falha simulada no Atualizar');

  indice := IndicePorId(AVigencia.Id);

  if indice < 0 then
    raise Exception.Create('TRegimesSimplesRepositoryStub.Atualizar: vigencia inexistente');

  FVigencias[indice] := CopiarVigencia(AVigencia);
  Result := CopiarVigencia(AVigencia);
end;

function TRegimesSimplesRepositoryStub.DefinirFim(const AId: string; AEmpresaId: Integer;
  AFim: TDate): Boolean;
var
  indice: Integer;
  vigencia: RegimeSimplesEtd;
begin
  Inc(FDefinirFimChamadas);
  FUltimoIdFimDefinido := AId;
  FUltimoFimDefinido := AFim;

  if FRetornarFalsoNoDefinirFim then
  begin
    Result := False;
    Exit;
  end;

  indice := IndicePorId(AId);
  Result := indice >= 0;

  if Result then
  begin
    vigencia := RegimeSimplesEtd(FVigencias[indice]);
    Result := (vigencia.CodEmpresa = AEmpresaId) and not vigencia.FimVigencia.HasValue;

    if Result then
      vigencia.FimVigencia := DateNullable.Create(AFim);
  end;
end;

function TRegimesSimplesRepositoryStub.LimparFim(const AId: string;
  AEmpresaId: Integer): Boolean;
var
  indice: Integer;
  vigencia: RegimeSimplesEtd;
begin
  Inc(FLimparFimChamadas);
  FUltimoIdFimLimpado := AId;

  if FRetornarFalsoNoLimparFim then
  begin
    Result := False;
    Exit;
  end;

  indice := IndicePorId(AId);
  Result := indice >= 0;

  if Result then
  begin
    vigencia := RegimeSimplesEtd(FVigencias[indice]);
    Result := vigencia.CodEmpresa = AEmpresaId;

    if Result then
      vigencia.FimVigencia := DateNullable.NullInstance();
  end;
end;

function TRegimesSimplesRepositoryStub.Excluir(const AId: string; AEmpresaId: Integer;
  AHoje, AInicioVigencia: TDate; const AFimVigencia: DateNullable;
  ARegime: RegimeApuracaoSimples): Boolean;
var
  indice: Integer;
  vigencia: RegimeSimplesEtd;
begin
  // O stub espelha o predicado do repositorio, exceto CURRENT_DATE.
  Inc(FExcluirChamadas);
  FUltimaEmpresaExcluida := AEmpresaId;
  FUltimaDataExclusao := AHoje;

  if FFalharNaExclusao then
    raise Exception.Create('Falha simulada na exclusao');

  indice := IndicePorId(AId);

  if indice < 0 then
    Result := False
  else
  begin
    vigencia := RegimeSimplesEtd(FVigencias[indice]);
    Result := not FRetornarFalsoNaExclusao and
      (vigencia.CodEmpresa = AEmpresaId) and
      (Trunc(vigencia.InicioVigencia) = Trunc(AInicioVigencia)) and
      MesmoFim(vigencia.FimVigencia, AFimVigencia) and
      (vigencia.Regime = ARegime) and
      (Trunc(vigencia.InicioVigencia) > Trunc(AHoje));

    if Result then
      FVigencias.Delete(indice);
  end;
end;

procedure TRegimesSimplesRepositoryStub.Alterar(const AId: string;
  AInicioVigencia: TDate; const AFimVigencia: DateNullable;
  ARegime: RegimeApuracaoSimples);
var
  indice: Integer;
  vigencia: RegimeSimplesEtd;
begin
  indice := IndicePorId(AId);

  if indice >= 0 then
  begin
    vigencia := RegimeSimplesEtd(FVigencias[indice]);
    vigencia.InicioVigencia := AInicioVigencia;
    vigencia.FimVigencia := AFimVigencia;
    vigencia.Regime := ARegime;
  end;
end;

procedure TRegimesSimplesRepositoryStub.Semear(const AVigencia: RegimeSimplesEtd);
begin
  FVigencias.Add(CopiarVigencia(AVigencia));
end;

function TRegimesSimplesRepositoryStub.Armazenada(const AId: string): RegimeSimplesEtd;
var
  indice: Integer;
begin
  indice := IndicePorId(AId);

  if indice < 0 then
    Result := nil
  else
    Result := RegimeSimplesEtd(FVigencias[indice]);
end;

function TRegimesSimplesRepositoryStub.Quantidade: Integer;
begin
  Result := FVigencias.Count;
end;

end.
