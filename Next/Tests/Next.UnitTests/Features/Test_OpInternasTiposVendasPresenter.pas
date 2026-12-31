unit Test_OpInternasTiposVendasPresenter;

interface

uses
  System.SysUtils, System.Classes, DUnitX.TestFramework,
  AuthorizationService, OpInternasTiposVendasView, OpInternasTiposVendasPresenter,
  IOpInternasComTpVendasRepositoryUnit, IOperacoesInternasRepositoryUnit,
  ITiposVendasRepositoryUnit, ListarOpIntComTpVendasUseCaseUnit,
  ObterOperacaoInternaPorIdUseCaseUnit, ListarOperacoesInternasUseCaseUnit,
  ObterTiposVendasUseCaseUnit, ListarTiposVendasUseCaseUnit,
  VincularTiposVendasAOpInternaUseCaseUnit, VincularOpInternasATipoVendaUseCaseUnit,
  OpInternaComTpVendaEtdUnit, OpInternaTpVendaVinculoModelUnit,
  OperacaoInternaEtdUnit, OperacaoInternaTypesUnit, TipoVendaEtdUnit, TipoComunsUnit,
  StatusRegistroEnumUnit, ValidationEntityOutputUnit;

type
  TVinculosAuthSpy = class(TInterfacedObject, IAuthorizationService)
  public
    DenyProcessCode: string;
    LastAuthProcess: string;
    LastAuthAction: TAuthorizationAction;
    LastAuthTable: string;
    LastAuthKey: string;
    AuditSuccessCount: Integer;
    LastAuditProcess: string;
    LastAuditMessage: string;
    function Authorize(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable: string): TAuthorizationResult; overload;
    function Authorize(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey: string): TAuthorizationResult; overload;
    procedure RecordSuccess(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey: string; const AMessage: string = '');
    procedure RecordFailure(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey: string; const AMessage: string = '');
    procedure RecordMessage(const AProcessCode: string; AAction: TAuthorizationAction;
      const ATable, ABusinessKey, AMessage: string);
    procedure SetComunicator(AComunicator: IAuthorizationComunicator);
  end;

  TOpInternasTiposVendasViewSpy = class(TInterfacedObject, IOpInternasTiposVendasView)
  public
    TituloOrigem: string;
    DescricaoOrigem: string;
    TituloLista: string;
    ItensExibidos: TVinculoOpInternaTipoVendaItems;
    LastWarning: string;
    LastError: string;
    ValidationCalled: Boolean;
    procedure ExibirDados(const ATituloOrigem, ADescricaoOrigem, ATituloLista: string;
      const AItens: TVinculoOpInternaTipoVendaItems);
    procedure ShowValidation(const AValidacao: ValidationEntityOutput);
    procedure ShowInformation(const AMessage: string);
    procedure ShowWarning(const AMessage: string);
    procedure ShowError(const AMessage: string);
    function ShowDangerQuestion(const AMessage: string): Boolean;
    function ShowQuestion(const AMessage: string): Boolean;
    procedure StartWaiting(const AMensagem: string = '');
    procedure LogWaiting(const AMensagem: string);
    procedure EndWaiting;
  end;

  TStubOpInternasComTpVendasRepo = class(IOpInternasComTpVendasRepository)
  public
    VinculosExistentes: OpInternasComTpVendasEtd;
    VincularTpVendasChamado: Boolean;
    VincularOpInternasChamado: Boolean;
    UltimoOpInternaIdGravado: string;
    UltimoTipoVendaGravado: OpInternaTpVendaVinculoModel;
    UltimosVinculosGravados: OpInternaTpVendaVinculoModelArray;
    constructor Create;
    destructor Destroy; override;
    function ListarPorTpVenda(CodTpVenda: Integer; const TipoTpVenda: string): OpInternasComTpVendasEtd; override;
    function ListarPorOpInterna(const OpInternaId: string): OpInternasComTpVendasEtd; override;
    function ListarPorVenda(const TipoVenda, TipoSigla: string; EmpresaId: Integer): OpInternasComTpVendasEtd; override;
    procedure VincularOperacoesInternasATipoVenda(const TipoVenda: OpInternaTpVendaVinculoModel;
      const OpInternas: OpInternaTpVendaVinculoModelArray); override;
    procedure VincularTiposVendasAOperacaoInterna(const OpInternaId: string;
      const TiposVendas: OpInternaTpVendaVinculoModelArray); override;
  end;

  TStubOpInternasRepoVinculos = class(IOperacoesInternasRepository)
  public
    OperacoesAtivas: OperacoesInternasEtd;
    constructor Create;
    destructor Destroy; override;
    function Post(Input: OperacaoInternaEtd): OperacaoInternaEtd; override;
    function Put(Input: OperacaoInternaEtd): OperacaoInternaEtd; override;
    function GetById(const Id: string): OperacaoInternaEtd; override;
    function ListCurrentAndActives(const CurrentId: string): OperacoesInternasEtd; override;
    function PossuiUsoEmDocumentos(const Id: string): Boolean; override;
  end;

  // Simula o cache proprio de TiposVendasRepository para provar que o Presenter nao libera nem muta a lista.
  TStubTiposVendasRepoCached = class(ITiposVendasRepository)
  public
    CachedList: TipoVendaEtdList;
    UltimoFiltroTipos: TArrayString;
    constructor Create;
    destructor Destroy; override;
    function ListarPorTipo(const Tipos: TArrayString): TipoVendaEtdList; override;
    function GetById(Codigo: Integer; const Tipo: string): TipoVendaEtd; override;
  end;

  [TestFixture]
  TTestOpInternasTiposVendasPresenter = class
  private
    FAuthSpy: TVinculosAuthSpy;
    FAuthIntf: IAuthorizationService;
    FViewSpy: TOpInternasTiposVendasViewSpy;
    FViewIntf: IOpInternasTiposVendasView;
    FVinculosRepo: TStubOpInternasComTpVendasRepo;
    FOpRepo: TStubOpInternasRepoVinculos;
    FTvRepo: TStubTiposVendasRepoCached;
    FListarVinculos: ListarOpInternasComTpVendasUseCase;
    FObterOp: ObterOperacaoInternaPorIdUseCase;
    FListarOps: ListarOperacoesInternasUseCase;
    FObterTv: IObterTipoVendaPorIdUseCase;
    FListarTvs: IListarTiposVendasPermitidasUseCase;
    FVincularTvsAOp: VincularTiposVendasAOpInternaUseCase;
    FVincularOpsATv: VincularOpInternasATipoVendaUseCase;
    FPresenter: TOpInternasTiposVendasPresenter;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveCarregarESalvarTiposVendasParaOpInternaComMOD026SemMutarCache;
    [Test]
    procedure DeveCarregarESalvarOpInternasParaTipoVendaComMOD027SemLiberarCache;
    [Test]
    procedure DeveBloquearGravacaoQuandoAutorizacaoNegada;
    [Test]
    procedure DeveAvisarQuandoEntidadeOrigemNaoForEncontrada;
  end;

implementation

{ TVinculosAuthSpy }

function TVinculosAuthSpy.Authorize(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATable: string): TAuthorizationResult;
begin
  Result := Authorize(AProcessCode, AAction, ATable, '');
end;

function TVinculosAuthSpy.Authorize(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATable, ABusinessKey: string): TAuthorizationResult;
begin
  LastAuthProcess := AProcessCode;
  LastAuthAction := AAction;
  LastAuthTable := ATable;
  LastAuthKey := ABusinessKey;
  if SameText(DenyProcessCode, AProcessCode) then
    Result.Outcome := aoDenied
  else
    Result.Outcome := aoAllowed;
end;

procedure TVinculosAuthSpy.RecordSuccess(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATable, ABusinessKey, AMessage: string);
begin
  Inc(AuditSuccessCount);
  LastAuditProcess := AProcessCode;
  LastAuditMessage := AMessage;
end;

procedure TVinculosAuthSpy.RecordFailure(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATable, ABusinessKey, AMessage: string); begin end;
procedure TVinculosAuthSpy.RecordMessage(const AProcessCode: string; AAction: TAuthorizationAction;
  const ATable, ABusinessKey, AMessage: string); begin end;
procedure TVinculosAuthSpy.SetComunicator(AComunicator: IAuthorizationComunicator); begin end;

{ TOpInternasTiposVendasViewSpy }

procedure TOpInternasTiposVendasViewSpy.ExibirDados(const ATituloOrigem, ADescricaoOrigem, ATituloLista: string;
  const AItens: TVinculoOpInternaTipoVendaItems);
begin
  TituloOrigem := ATituloOrigem;
  DescricaoOrigem := ADescricaoOrigem;
  TituloLista := ATituloLista;
  ItensExibidos := Copy(AItens, 0, Length(AItens));
end;

procedure TOpInternasTiposVendasViewSpy.ShowValidation(const AValidacao: ValidationEntityOutput); begin ValidationCalled := True; end;
procedure TOpInternasTiposVendasViewSpy.ShowInformation(const AMessage: string); begin end;
procedure TOpInternasTiposVendasViewSpy.ShowWarning(const AMessage: string); begin LastWarning := AMessage; end;
procedure TOpInternasTiposVendasViewSpy.ShowError(const AMessage: string); begin LastError := AMessage; end;
function TOpInternasTiposVendasViewSpy.ShowDangerQuestion(const AMessage: string): Boolean; begin Result := True; end;
function TOpInternasTiposVendasViewSpy.ShowQuestion(const AMessage: string): Boolean; begin Result := True; end;
procedure TOpInternasTiposVendasViewSpy.StartWaiting(const AMensagem: string); begin end;
procedure TOpInternasTiposVendasViewSpy.LogWaiting(const AMensagem: string); begin end;
procedure TOpInternasTiposVendasViewSpy.EndWaiting; begin end;

{ TStubOpInternasComTpVendasRepo }

constructor TStubOpInternasComTpVendasRepo.Create;
begin
  inherited Create(nil);
  VinculosExistentes := OpInternasComTpVendasEtd.Create(True);
end;

destructor TStubOpInternasComTpVendasRepo.Destroy;
begin
  FreeAndNil(VinculosExistentes);
  inherited;
end;

function ClonarVinculos(AOrigem: OpInternasComTpVendasEtd): OpInternasComTpVendasEtd;
var
  I: Integer;
  V: OpInternaComTpVendaEtd;
  OpClone: OperacaoInternaEtd;
  TvClone: TipoVendaEtd;
begin
  Result := OpInternasComTpVendasEtd.Create(True);
  for I := 0 to AOrigem.Count - 1 do
  begin
    V := OpInternaComTpVendaEtd(AOrigem[I]);
    OpClone := nil;
    if V.OperacaoInterna <> nil then
      OpClone := OperacaoInternaEtd(V.OperacaoInterna.Clone());
    TvClone := nil;
    if V.TipoVenda <> nil then
      TvClone := TipoVendaEtd(V.TipoVenda.Clone());
    Result.Add(OpInternaComTpVendaEtd.Create(
      V.OperacaoInternaId, V.CodTpVenda, V.TipoTpVenda, V.Padrao, V.DataCadastro, OpClone, TvClone));
  end;
end;

function TStubOpInternasComTpVendasRepo.ListarPorOpInterna(const OpInternaId: string): OpInternasComTpVendasEtd;
begin
  Result := ClonarVinculos(VinculosExistentes);
end;

function TStubOpInternasComTpVendasRepo.ListarPorTpVenda(CodTpVenda: Integer;
  const TipoTpVenda: string): OpInternasComTpVendasEtd;
begin
  Result := ClonarVinculos(VinculosExistentes);
end;

function TStubOpInternasComTpVendasRepo.ListarPorVenda(const TipoVenda, TipoSigla: string;
  EmpresaId: Integer): OpInternasComTpVendasEtd;
begin
  Result := OpInternasComTpVendasEtd.Create(True);
end;

procedure TStubOpInternasComTpVendasRepo.VincularOperacoesInternasATipoVenda(
  const TipoVenda: OpInternaTpVendaVinculoModel; const OpInternas: OpInternaTpVendaVinculoModelArray);
begin
  VincularOpInternasChamado := True;
  UltimoTipoVendaGravado := TipoVenda;
  UltimosVinculosGravados := Copy(OpInternas, 0, Length(OpInternas));
end;

procedure TStubOpInternasComTpVendasRepo.VincularTiposVendasAOperacaoInterna(
  const OpInternaId: string; const TiposVendas: OpInternaTpVendaVinculoModelArray);
begin
  VincularTpVendasChamado := True;
  UltimoOpInternaIdGravado := OpInternaId;
  UltimosVinculosGravados := Copy(TiposVendas, 0, Length(TiposVendas));
end;

{ TStubOpInternasRepoVinculos }

constructor TStubOpInternasRepoVinculos.Create;
begin
  inherited Create(nil);
  OperacoesAtivas := OperacoesInternasEtd.Create(True);
end;

destructor TStubOpInternasRepoVinculos.Destroy;
begin
  FreeAndNil(OperacoesAtivas);
  inherited;
end;

function TStubOpInternasRepoVinculos.GetById(const Id: string): OperacaoInternaEtd;
var
  I: Integer;
  Op: OperacaoInternaEtd;
begin
  Result := nil;
  for I := 0 to OperacoesAtivas.Count - 1 do
  begin
    Op := OperacaoInternaEtd(OperacoesAtivas[I]);
    if SameText(Op.Id, Id) then
      Exit(OperacaoInternaEtd(Op.Clone()));
  end;
end;

function TStubOpInternasRepoVinculos.ListCurrentAndActives(const CurrentId: string): OperacoesInternasEtd;
var
  I: Integer;
begin
  Result := OperacoesInternasEtd.Create(True);
  for I := 0 to OperacoesAtivas.Count - 1 do
    Result.Add(OperacaoInternaEtd(OperacoesAtivas[I]).Clone());
end;

function TStubOpInternasRepoVinculos.PossuiUsoEmDocumentos(const Id: string): Boolean; begin Result := False; end;
function TStubOpInternasRepoVinculos.Post(Input: OperacaoInternaEtd): OperacaoInternaEtd; begin Result := nil; end;
function TStubOpInternasRepoVinculos.Put(Input: OperacaoInternaEtd): OperacaoInternaEtd; begin Result := nil; end;

{ TStubTiposVendasRepoCached }

constructor TStubTiposVendasRepoCached.Create;
begin
  inherited Create(nil);
  CachedList := TipoVendaEtdList.Create(True);
end;

destructor TStubTiposVendasRepoCached.Destroy;
begin
  FreeAndNil(CachedList);
  inherited;
end;

function TStubTiposVendasRepoCached.GetById(Codigo: Integer; const Tipo: string): TipoVendaEtd;
var
  I: Integer;
  Tv: TipoVendaEtd;
begin
  Result := nil;
  for I := 0 to CachedList.Count - 1 do
  begin
    Tv := TipoVendaEtd(CachedList[I]);
    if (Tv.Codigo = Codigo) and SameText(Trim(Tv.Tipo), Trim(Tipo)) then
      Exit(Tv);
  end;
end;

function TStubTiposVendasRepoCached.ListarPorTipo(const Tipos: TArrayString): TipoVendaEtdList;
begin
  UltimoFiltroTipos := Copy(Tipos, 0, Length(Tipos));
  Result := CachedList;
end;

{ TTestOpInternasTiposVendasPresenter }

procedure TTestOpInternasTiposVendasPresenter.Setup;
begin
  FAuthSpy := TVinculosAuthSpy.Create;
  FAuthIntf := FAuthSpy;
  FViewSpy := TOpInternasTiposVendasViewSpy.Create;
  FViewIntf := FViewSpy;
  FVinculosRepo := TStubOpInternasComTpVendasRepo.Create;
  FOpRepo := TStubOpInternasRepoVinculos.Create;
  FTvRepo := TStubTiposVendasRepoCached.Create;

  FOpRepo.OperacoesAtivas.Add(OperacaoInternaEtd.Create('OP-1', 10, 'VENDA BALCAO', Now, Now, saAtivo, nil, soiNaoClassificada, ConfiguracaoCustoOperacaoInterna.Vazia));
  FOpRepo.OperacoesAtivas.Add(OperacaoInternaEtd.Create('OP-2', 20, 'BONIFICACAO', Now, Now, saAtivo, nil, soiNaoClassificada, ConfiguracaoCustoOperacaoInterna.Vazia));
  FTvRepo.CachedList.Add(TipoVendaEtd.Create(1, 'REQ', 'VENDA NORMAL', '', 'V', True, saAtivo));
  FTvRepo.CachedList.Add(TipoVendaEtd.Create(2, 'OS', 'ORDEM SERVICO', 'OS', 'S', True, saAtivo));

  FListarVinculos := ListarOpInternasComTpVendasUseCase.Create(FVinculosRepo);
  FObterOp := ObterOperacaoInternaPorIdUseCase.Create(FOpRepo);
  FListarOps := ListarOperacoesInternasUseCase.Create(FOpRepo);
  FObterTv := ObterTiposVendasUseCase.Create(FTvRepo);
  FListarTvs := ListarTiposVendasUseCase.Create(FTvRepo);
  FVincularTvsAOp := VincularTiposVendasAOpInternaUseCase.Create(FVinculosRepo);
  FVincularOpsATv := VincularOpInternasATipoVendaUseCase.Create(FVinculosRepo);

  FPresenter := TOpInternasTiposVendasPresenter.Create(
    FViewIntf, FAuthIntf, FListarVinculos, FObterOp, FListarOps,
    FObterTv, FListarTvs, FVincularTvsAOp, FVincularOpsATv);
end;

procedure TTestOpInternasTiposVendasPresenter.TearDown;
begin
  FreeAndNil(FPresenter);
  FreeAndNil(FVincularOpsATv);
  FreeAndNil(FVincularTvsAOp);
  FListarTvs := nil;
  FObterTv := nil;
  FreeAndNil(FListarOps);
  FreeAndNil(FObterOp);
  FreeAndNil(FListarVinculos);
  FreeAndNil(FTvRepo);
  FreeAndNil(FOpRepo);
  FreeAndNil(FVinculosRepo);
  FViewIntf := nil;
  FAuthIntf := nil;
end;

procedure TTestOpInternasTiposVendasPresenter.DeveCarregarESalvarTiposVendasParaOpInternaComMOD026SemMutarCache;
var
  Selecionados: TVinculoOpInternaTipoVendaItems;
begin
  FVinculosRepo.VinculosExistentes.Add(OpInternaComTpVendaEtd.Create(
    'OP-1', 1, 'REQ', False, Date,
    OperacaoInternaEtd.Create('OP-1', 10, 'VENDA BALCAO', Now, Now, saAtivo, nil, soiNaoClassificada, ConfiguracaoCustoOperacaoInterna.Vazia),
    TipoVendaEtd.Create(1, 'REQ', 'VENDA NORMAL', '', 'V', True, saAtivo)));

  Assert.IsTrue(FPresenter.CarregarPorOperacaoInterna('OP-1'));
  Assert.AreEqual(2, Length(FTvRepo.UltimoFiltroTipos));
  Assert.AreEqual('REQ', FTvRepo.UltimoFiltroTipos[0]);
  Assert.AreEqual('OS', FTvRepo.UltimoFiltroTipos[1]);
  Assert.AreEqual(2, FTvRepo.CachedList.Count);
  Assert.AreEqual('VENDA BALCAO', FViewSpy.DescricaoOrigem);
  Assert.AreEqual(2, Length(FViewSpy.ItensExibidos));
  Assert.IsTrue(FViewSpy.ItensExibidos[0].Marcado);
  Assert.IsFalse(FViewSpy.ItensExibidos[1].Marcado);

  Selecionados := [FViewSpy.ItensExibidos[1]];
  Assert.IsTrue(FPresenter.Salvar(Selecionados));
  Assert.AreEqual('MOD026', FAuthSpy.LastAuthProcess);
  Assert.AreEqual(Ord(aaAlterar), Ord(FAuthSpy.LastAuthAction));
  Assert.AreEqual('OP_INTERNAS_TPVENDAS', FAuthSpy.LastAuthTable);
  Assert.AreEqual('10', FAuthSpy.LastAuthKey);
  Assert.IsTrue(FVinculosRepo.VincularTpVendasChamado);
  Assert.AreEqual('OP-1', FVinculosRepo.UltimoOpInternaIdGravado);
  Assert.AreEqual(1, Length(FVinculosRepo.UltimosVinculosGravados));
  Assert.AreEqual(2, FVinculosRepo.UltimosVinculosGravados[0].CodTpVenda);
  Assert.AreEqual(1, FAuthSpy.AuditSuccessCount);
  Assert.AreEqual('VENDA BALCAO, (OS ORDEM SERVICO)', FAuthSpy.LastAuditMessage);
end;

procedure TTestOpInternasTiposVendasPresenter.DeveCarregarESalvarOpInternasParaTipoVendaComMOD027SemLiberarCache;
var
  Selecionados: TVinculoOpInternaTipoVendaItems;
begin
  Assert.IsTrue(FPresenter.CarregarPorTipoVenda(2, 'OS'));
  Assert.AreEqual('[OS] - ORDEM SERVICO', FViewSpy.DescricaoOrigem);
  Assert.AreEqual(2, Length(FViewSpy.ItensExibidos));
  Assert.AreEqual('10 - VENDA BALCAO', FViewSpy.ItensExibidos[0].RotuloExibicao);
  Assert.AreEqual(2, FTvRepo.CachedList.Count);

  Selecionados := [FViewSpy.ItensExibidos[0]];
  Assert.IsTrue(FPresenter.Salvar(Selecionados));
  Assert.AreEqual('MOD027', FAuthSpy.LastAuthProcess);
  Assert.AreEqual(Ord(aaAlterar), Ord(FAuthSpy.LastAuthAction));
  Assert.AreEqual('OP_INTERNAS_TPVENDAS', FAuthSpy.LastAuthTable);
  Assert.AreEqual('2-OS', FAuthSpy.LastAuthKey);
  Assert.IsTrue(FVinculosRepo.VincularOpInternasChamado);
  Assert.AreEqual(1, Length(FVinculosRepo.UltimosVinculosGravados));
  Assert.AreEqual('OP-1', FVinculosRepo.UltimosVinculosGravados[0].OpInternaId);
  Assert.AreEqual(1, FAuthSpy.AuditSuccessCount);
  Assert.AreEqual('OSORDEM SERVICO, (10 VENDA BALCAO)', FAuthSpy.LastAuditMessage);
end;

procedure TTestOpInternasTiposVendasPresenter.DeveBloquearGravacaoQuandoAutorizacaoNegada;
begin
  Assert.IsTrue(FPresenter.CarregarPorOperacaoInterna('OP-1'));
  FAuthSpy.DenyProcessCode := 'MOD026';

  Assert.IsFalse(FPresenter.Salvar(nil));
  Assert.IsFalse(FVinculosRepo.VincularTpVendasChamado);
  Assert.AreEqual(0, FAuthSpy.AuditSuccessCount);
end;

procedure TTestOpInternasTiposVendasPresenter.DeveAvisarQuandoEntidadeOrigemNaoForEncontrada;
begin
  Assert.IsFalse(FPresenter.CarregarPorOperacaoInterna('INEXISTENTE'));
  Assert.AreEqual('Operação Interna não encontrada.', FViewSpy.LastWarning);

  Assert.IsFalse(FPresenter.CarregarPorTipoVenda(999, 'REQ'));
  Assert.AreEqual('Tipo de Venda não encontrado.', FViewSpy.LastWarning);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestOpInternasTiposVendasPresenter);

end.
