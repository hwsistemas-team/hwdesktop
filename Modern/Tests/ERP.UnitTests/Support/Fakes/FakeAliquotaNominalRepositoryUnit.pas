unit FakeAliquotaNominalRepositoryUnit;

interface

uses
  SysUtils,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  TipoTributoEnumUnit,
  AliquotaNominalTypesUnit,
  AliquotaNominalEtdUnit,
  IAliquotaNominalRepositoryUnit;

type
  TFakeAliquotaNominalRepository = class(IAliquotaNominalRepository)
  private
    FRegistros: AliquotaNominalEtdList;
    FProximoId: Integer;
    FInserirChamadas: Integer;
    FAtualizarChamadas: Integer;
    FExcluirChamadas: Integer;
    FAtualizarRevisaoChamadas: Integer;
    FListarVigentesChamadas: Integer;
    FUltimaDataVigentes: TDateTime;
    FUltimoCodigoUfVigentes: Integer;
    FUltimoCodigoMunVigentes: Integer;
    FUltimoIdExcluido: string;
    FUltimoIdRevisado: string;
    FUltimaRevisaoPendente: Boolean;
    FUltimoRevisadoEm: TDateTime;
    FFalharNoInserir: Boolean;
    FFalharNoAtualizar: Boolean;
    FFalharNaExclusao: Boolean;
    FFalharNaRevisao: Boolean;
    function IndicePorId(const AId: string): Integer;
    function Clonar(const AOrigem: AliquotaNominalEtd): AliquotaNominalEtd;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Semear(const AEntidade: AliquotaNominalEtd);
    function ObterArmazenado(const AId: string): AliquotaNominalEtd;
    function Quantidade: Integer;
    function CopiarRegistros: AliquotaNominalEtdList;
    procedure RestaurarRegistros(const ACopia: AliquotaNominalEtdList);

    function ObterPorId(const AId: string): AliquotaNominalEtd; override;
    function ListarAtivasPorEscopo(
      AOrigem: OrigemAliquotaNominalEnum;
      ATipoTributo: TipoTributoEnum;
      ATipoAliquota: TipoAliquotaNominalEnum;
      const ACodigoUfIbge, ACodigoMunIbge: IntegerNullable
    ): AliquotaNominalEtdList; override;
    function ListarVigentesParaCalculo(
      AData: TDateTime;
      ACodigoUfIbge, ACodigoMunIbge: Integer
    ): AliquotaNominalEtdList; override;
    function Inserir(const AEntidade: AliquotaNominalEtd): string; override;
    procedure Atualizar(const AEntidade: AliquotaNominalEtd); override;
    procedure Excluir(const AId: string); override;
    procedure AtualizarRevisao(
      const AId: string;
      ARevisaoPendente: Boolean;
      ARevisadoEm: TDateTime
    ); override;
    function SalvarDaApiSeMaisRecente(
      const AEntidade: AliquotaNominalEtd
    ): TResultadoSalvarAliquotaNominalApi; override;
    procedure MarcarRevisaoUsuariosAfetados(
      ATipoTributo: TipoTributoEnum;
      ATipoAliquota: TipoAliquotaNominalEnum;
      const ACodigoUfIbge, ACodigoMunIbge: IntegerNullable;
      AInicioVigencia: TDateTime;
      const AFimVigencia: DateTimeNullable
    ); override;

    property InserirChamadas: Integer read FInserirChamadas;
    property AtualizarChamadas: Integer read FAtualizarChamadas;
    property ExcluirChamadas: Integer read FExcluirChamadas;
    property AtualizarRevisaoChamadas: Integer read FAtualizarRevisaoChamadas;
    property ListarVigentesChamadas: Integer read FListarVigentesChamadas;
    property UltimaDataVigentes: TDateTime read FUltimaDataVigentes;
    property UltimoCodigoUfVigentes: Integer read FUltimoCodigoUfVigentes;
    property UltimoCodigoMunVigentes: Integer read FUltimoCodigoMunVigentes;
    property UltimoIdExcluido: string read FUltimoIdExcluido;
    property UltimoIdRevisado: string read FUltimoIdRevisado;
    property UltimaRevisaoPendente: Boolean read FUltimaRevisaoPendente;
    property UltimoRevisadoEm: TDateTime read FUltimoRevisadoEm;
    property FalharNoInserir: Boolean read FFalharNoInserir write FFalharNoInserir;
    property FalharNoAtualizar: Boolean read FFalharNoAtualizar write FFalharNoAtualizar;
    property FalharNaExclusao: Boolean read FFalharNaExclusao write FFalharNaExclusao;
    property FalharNaRevisao: Boolean read FFalharNaRevisao write FFalharNaRevisao;
  end;

implementation

uses
  StatusRegistroEnumUnit;

{ TFakeAliquotaNominalRepository }

constructor TFakeAliquotaNominalRepository.Create;
begin
  inherited Create(nil);
  FRegistros := AliquotaNominalEtdList.Create(True);
  FProximoId := 0;
end;

destructor TFakeAliquotaNominalRepository.Destroy;
begin
  FRegistros.Free;
  inherited;
end;

function TFakeAliquotaNominalRepository.Clonar(
  const AOrigem: AliquotaNominalEtd
): AliquotaNominalEtd;
begin
  Result := AliquotaNominalEtd(AOrigem.Clone());
end;

function TFakeAliquotaNominalRepository.IndicePorId(const AId: string): Integer;
var
  indice: Integer;
begin
  Result := -1;
  for indice := 0 to FRegistros.Count - 1 do
    if Trim(FRegistros[indice].Id) = Trim(AId) then
    begin
      Result := indice;
      Exit;
    end;
end;

procedure TFakeAliquotaNominalRepository.Semear(const AEntidade: AliquotaNominalEtd);
begin
  FRegistros.Add(Clonar(AEntidade));
end;

function TFakeAliquotaNominalRepository.ObterArmazenado(
  const AId: string
): AliquotaNominalEtd;
var
  indice: Integer;
begin
  indice := IndicePorId(AId);
  if indice < 0 then
    Result := nil
  else
    Result := FRegistros[indice];
end;

function TFakeAliquotaNominalRepository.Quantidade: Integer;
begin
  Result := FRegistros.Count;
end;

function TFakeAliquotaNominalRepository.CopiarRegistros: AliquotaNominalEtdList;
var
  indice: Integer;
begin
  Result := AliquotaNominalEtdList.Create(True);
  for indice := 0 to FRegistros.Count - 1 do
    Result.Add(Clonar(FRegistros[indice]));
end;

procedure TFakeAliquotaNominalRepository.RestaurarRegistros(
  const ACopia: AliquotaNominalEtdList);
var
  indice: Integer;
begin
  FRegistros.Clear;
  for indice := 0 to ACopia.Count - 1 do
    FRegistros.Add(Clonar(ACopia[indice]));
end;

function TFakeAliquotaNominalRepository.ObterPorId(const AId: string): AliquotaNominalEtd;
var
  indice: Integer;
begin
  indice := IndicePorId(AId);
  if indice < 0 then
    Result := nil
  else
    Result := Clonar(FRegistros[indice]);
end;

function TFakeAliquotaNominalRepository.ListarAtivasPorEscopo(
  AOrigem: OrigemAliquotaNominalEnum;
  ATipoTributo: TipoTributoEnum;
  ATipoAliquota: TipoAliquotaNominalEnum;
  const ACodigoUfIbge, ACodigoMunIbge: IntegerNullable
): AliquotaNominalEtdList;
var
  indice: Integer;
  item: AliquotaNominalEtd;
begin
  Result := AliquotaNominalEtdList.Create(True);
  for indice := 0 to FRegistros.Count - 1 do
  begin
    item := FRegistros[indice];
    if (item.Ativo = saAtivo) and
       (item.Origem = AOrigem) and
       (item.TipoTributo = ATipoTributo) and
       (item.TipoAliquota = ATipoAliquota) and
       item.CodigoUfIbge.IsEqualTo(ACodigoUfIbge) and
       item.CodigoMunIbge.IsEqualTo(ACodigoMunIbge) then
      Result.Add(Clonar(item));
  end;
end;

function TFakeAliquotaNominalRepository.ListarVigentesParaCalculo(
  AData: TDateTime;
  ACodigoUfIbge, ACodigoMunIbge: Integer
): AliquotaNominalEtdList;
var
  dataFiltro: TDateTime;
  indice: Integer;
  item: AliquotaNominalEtd;
  atendeEscopo: Boolean;
begin
  Inc(FListarVigentesChamadas);
  dataFiltro := Trunc(AData);
  FUltimaDataVigentes := dataFiltro;
  FUltimoCodigoUfVigentes := ACodigoUfIbge;
  FUltimoCodigoMunVigentes := ACodigoMunIbge;

  Result := AliquotaNominalEtdList.Create(True);
  for indice := 0 to FRegistros.Count - 1 do
  begin
    item := FRegistros[indice];
    if (item.Ativo <> saAtivo) or
       (Trunc(item.InicioVigencia) > dataFiltro) or
       (item.FimVigencia.HasValue and (Trunc(item.FimVigencia.Value) < dataFiltro)) then
      Continue;

    case item.TipoTributo of
      tbtCBS:
        atendeEscopo := item.TipoAliquota = tanReferencia;
      tbtIBSUF:
        atendeEscopo :=
          ((item.TipoAliquota = tanPadrao) and item.CodigoUfIbge.HasValue and
            (item.CodigoUfIbge.Value = ACodigoUfIbge)) or
          ((item.TipoAliquota = tanReferencia) and item.CodigoUfIbge.IsNull);
      tbtIBSMun:
        atendeEscopo :=
          ((item.TipoAliquota = tanPadrao) and item.CodigoMunIbge.HasValue and
            (item.CodigoMunIbge.Value = ACodigoMunIbge)) or
          ((item.TipoAliquota = tanReferencia) and item.CodigoMunIbge.IsNull);
    else
      atendeEscopo := False;
    end;

    if atendeEscopo then
      Result.Add(Clonar(item));
  end;
end;

function TFakeAliquotaNominalRepository.Inserir(
  const AEntidade: AliquotaNominalEtd
): string;
var
  copia: AliquotaNominalEtd;
begin
  Inc(FInserirChamadas);

  if FFalharNoInserir then
    raise Exception.Create('Falha simulada ao inserir alíquota nominal.');

  if Trim(AEntidade.Id) = '' then
  begin
    Inc(FProximoId);
    Result := Format('00000000-0000-7000-8000-%12.12d', [FProximoId]);
  end
  else
    Result := Trim(AEntidade.Id);

  copia := Clonar(AEntidade);
  copia.Id := Result;
  FRegistros.Add(copia);
end;

procedure TFakeAliquotaNominalRepository.Atualizar(const AEntidade: AliquotaNominalEtd);
var
  indice: Integer;
begin
  Inc(FAtualizarChamadas);

  if FFalharNoAtualizar then
    raise Exception.Create('Falha simulada ao atualizar alíquota nominal.');

  indice := IndicePorId(AEntidade.Id);
  if indice < 0 then
    raise Exception.Create('Registro não encontrado no fake para atualização.');

  FRegistros[indice] := Clonar(AEntidade);
end;

procedure TFakeAliquotaNominalRepository.Excluir(const AId: string);
var
  indice: Integer;
begin
  Inc(FExcluirChamadas);
  FUltimoIdExcluido := Trim(AId);

  if FFalharNaExclusao then
    raise Exception.Create('Falha simulada ao excluir alíquota nominal.');

  indice := IndicePorId(AId);
  if indice >= 0 then
    FRegistros.Delete(indice);
end;

procedure TFakeAliquotaNominalRepository.AtualizarRevisao(
  const AId: string;
  ARevisaoPendente: Boolean;
  ARevisadoEm: TDateTime
);
var
  indice: Integer;
begin
  Inc(FAtualizarRevisaoChamadas);
  FUltimoIdRevisado := Trim(AId);
  FUltimaRevisaoPendente := ARevisaoPendente;
  FUltimoRevisadoEm := ARevisadoEm;

  if FFalharNaRevisao then
    raise Exception.Create('Falha simulada ao revisar alíquota nominal.');

  indice := IndicePorId(AId);
  if indice >= 0 then
  begin
    FRegistros[indice].RevisaoPendente := ARevisaoPendente;
    FRegistros[indice].RevisadoEm := DateTimeNullable.Create(ARevisadoEm);
    FRegistros[indice].AtualizadoEm := DateTimeNullable.Create(ARevisadoEm);
  end;
end;

function TFakeAliquotaNominalRepository.SalvarDaApiSeMaisRecente(
  const AEntidade: AliquotaNominalEtd
): TResultadoSalvarAliquotaNominalApi;
begin
  raise Exception.Create(
    'TFakeAliquotaNominalRepository.SalvarDaApiSeMaisRecente não configurado para este teste.');
end;

procedure TFakeAliquotaNominalRepository.MarcarRevisaoUsuariosAfetados(
  ATipoTributo: TipoTributoEnum;
  ATipoAliquota: TipoAliquotaNominalEnum;
  const ACodigoUfIbge, ACodigoMunIbge: IntegerNullable;
  AInicioVigencia: TDateTime;
  const AFimVigencia: DateTimeNullable
);
begin
  raise Exception.Create(
    'TFakeAliquotaNominalRepository.MarcarRevisaoUsuariosAfetados não configurado para este teste.');
end;

end.
