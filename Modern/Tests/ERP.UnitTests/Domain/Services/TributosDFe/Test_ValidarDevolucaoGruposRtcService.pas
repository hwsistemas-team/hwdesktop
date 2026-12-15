unit Test_ValidarDevolucaoGruposRtcService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  Contnrs,
  StringNullableUnit,
  DoubleNullableUnit,
  DateAndTimeNullableUnit,
  ValidacaoOutputUnit,
  TipoTributoEnumUnit,
  SituacaoTributariaEtdUnit,
  ISituacaoTributariaRepositoryUnit,
  TributoDFeIbsCbsEtdUnit,
  TributoDFeGrupoIbsCbsEtdUnit,
  TipoRegraTributoDFeEnumUnit,
  ExigenciaGruposRtcServiceUnit,
  ValidarDevolucaoGruposRtcServiceUnit;

type
  TFakeSituacaoTributariaRepository = class(ISituacaoTributariaRepository)
  private
    FComGrupo: string;
    FSemGrupo: string;
    FChamadas: Integer;
    FUltimoCst: string;
    FUltimoTributo: TipoTributoEnum;
    FUltimaData: TDate;
  public
    constructor Create;
    function ConsultarSituacaoTributariaPorCodigo(const CST: string;
      IdTributo: TipoTributoEnum; Data: TDate): SituacaoTributariaEtd; override;
    property ComGrupo: string read FComGrupo write FComGrupo;
    property SemGrupo: string read FSemGrupo write FSemGrupo;
    property Chamadas: Integer read FChamadas;
    property UltimoCst: string read FUltimoCst;
    property UltimoTributo: TipoTributoEnum read FUltimoTributo;
    property UltimaData: TDate read FUltimaData;
  end;

  [TestFixture]
  TTestValidarDevolucaoGruposRtcService = class
  private
    FRepo: TFakeSituacaoTributariaRepository;
    FIbsCbsList: TObjectList;
    FService: IValidarDevolucaoGruposRtcService;
    function NovoIbsCbs(const ACst: string; AComGrupo: Boolean): TributoDFeIbsCbsEtd;
    function Input(ADevolucao: Boolean;
      const AItens: DevolucaoRtcItens): ValidarDevolucaoGruposRtcInput;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure DeveAceitarDevolucaoComTodosOsItensExigidosComGrupo;
    [Test]
    procedure DeveAceitarDevolucaoComTodosOsItensExigidosSemGrupo;
    [Test]
    procedure DeveBloquearDevolucaoComItensExigidosComESemGrupo;
    [Test]
    procedure DeveBloquearIdentificandoCadaItemExigidoSemGrupo;
    [Test]
    procedure DeveIgnorarItensCujoCstNaoExigeGrupo;
    [Test]
    procedure DeveIgnorarGrupoEmItemCujoCstNaoExigeGrupo;
    [Test]
    procedure DeveIgnorarItemSemContextoIbsCbs;
    [Test]
    procedure NaoDeveBloquearDocumentoQueNaoEDevolucao;
    [Test]
    procedure DeveConsultarCatalogoNaDataDoDocumento;
  end;

implementation

{ TFakeSituacaoTributariaRepository }

constructor TFakeSituacaoTributariaRepository.Create;
begin
  inherited Create(nil);
end;

function TFakeSituacaoTributariaRepository.ConsultarSituacaoTributariaPorCodigo(
  const CST: string; IdTributo: TipoTributoEnum; Data: TDate): SituacaoTributariaEtd;
begin
  Inc(FChamadas);
  FUltimoCst := CST;
  FUltimoTributo := IdTributo;
  FUltimaData := Data;
  if CST = FComGrupo then
    Result := SituacaoTributariaEtd.Create(1, CST, 'CST ' + CST, False, False,
      True, False, False, False, False, EncodeDate(2026, 1, 1),
      DateNullable.NullInstance)
  else if CST = FSemGrupo then
    Result := SituacaoTributariaEtd.Create(2, CST, 'CST ' + CST, False, False,
      False, False, False, False, False, EncodeDate(2026, 1, 1),
      DateNullable.NullInstance)
  else
    Result := SituacaoTributariaEtd.NullInstance;
end;

{ TTestValidarDevolucaoGruposRtcService }

function TTestValidarDevolucaoGruposRtcService.NovoIbsCbs(const ACst: string;
  AComGrupo: Boolean): TributoDFeIbsCbsEtd;
var
  Grupo: TributoDFeGrupoIbsCbsEtd;
begin
  Grupo := nil;
  if AComGrupo then
    Grupo := TributoDFeGrupoIbsCbsEtd.Create;
  Result := TributoDFeIbsCbsEtd.Create('IBS-' + IntToStr(FIbsCbsList.Count + 1),
    StringNullable.NullInstance, tctNenhuma, ACst, '000001', False,
    DoubleNullable.NullInstance, DoubleNullable.NullInstance, Grupo, nil, nil, nil,
    nil, nil);
  FIbsCbsList.Add(Result);
end;

function TTestValidarDevolucaoGruposRtcService.Input(ADevolucao: Boolean;
  const AItens: DevolucaoRtcItens): ValidarDevolucaoGruposRtcInput;
begin
  Result := ValidarDevolucaoGruposRtcInput.Create(ADevolucao,
    EncodeDate(2026, 1, 15), AItens);
end;

procedure TTestValidarDevolucaoGruposRtcService.Setup;
begin
  FRepo := TFakeSituacaoTributariaRepository.Create;
  FRepo.ComGrupo := '000';
  FRepo.SemGrupo := '999';
  FIbsCbsList := TObjectList.Create(True);
  FService := ValidarDevolucaoGruposRtcService.Create(FRepo);
end;

procedure TTestValidarDevolucaoGruposRtcService.TearDown;
begin
  FService := nil;
  FIbsCbsList.Free;
  FRepo.Free;
end;

procedure TTestValidarDevolucaoGruposRtcService.DeveAceitarDevolucaoComTodosOsItensExigidosComGrupo;
var
  Itens: DevolucaoRtcItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 2);
  Itens[0] := DevolucaoRtcItem.Create(1, 'Produto A', NovoIbsCbs('000', True));
  Itens[1] := DevolucaoRtcItem.Create(2, 'Produto B', NovoIbsCbs('000', True));

  Resultado := FService.Executar(Input(True, Itens));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarDevolucaoGruposRtcService.DeveAceitarDevolucaoComTodosOsItensExigidosSemGrupo;
var
  Itens: DevolucaoRtcItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 2);
  Itens[0] := DevolucaoRtcItem.Create(1, 'Produto A', NovoIbsCbs('000', False));
  Itens[1] := DevolucaoRtcItem.Create(2, 'Produto B', NovoIbsCbs('000', False));

  Resultado := FService.Executar(Input(True, Itens));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarDevolucaoGruposRtcService.DeveBloquearDevolucaoComItensExigidosComESemGrupo;
var
  Itens: DevolucaoRtcItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 2);
  Itens[0] := DevolucaoRtcItem.Create(1, 'Produto A', NovoIbsCbs('000', True));
  Itens[1] := DevolucaoRtcItem.Create(2, 'Produto B', NovoIbsCbs('000', False));

  Resultado := FService.Executar(Input(True, Itens));

  Assert.IsFalse(Resultado.IsValid);
  Assert.AreEqual(1, Integer(Length(Resultado.Validacoes)));
  Assert.AreEqual(
    'Item 2 - Produto B: devolução mistura itens com e sem o grupo gIBSCBS da ' +
    'nota de origem; emita devoluções separadas por nota de origem.',
    Resultado.Validacoes[0].Detalhe);
end;

procedure TTestValidarDevolucaoGruposRtcService.DeveBloquearIdentificandoCadaItemExigidoSemGrupo;
var
  Itens: DevolucaoRtcItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 3);
  Itens[0] := DevolucaoRtcItem.Create(1, 'Produto A', NovoIbsCbs('000', True));
  Itens[1] := DevolucaoRtcItem.Create(2, 'Produto B', NovoIbsCbs('000', False));
  Itens[2] := DevolucaoRtcItem.Create(3, 'Produto C', NovoIbsCbs('000', False));

  Resultado := FService.Executar(Input(True, Itens));

  Assert.AreEqual(2, Integer(Length(Resultado.Validacoes)));
  Assert.IsTrue(Pos('Item 2 - Produto B: devolu',
    Resultado.Validacoes[0].Detalhe) > 0);
  Assert.IsTrue(Pos('Item 3 - Produto C: devolu',
    Resultado.Validacoes[1].Detalhe) > 0);
end;

procedure TTestValidarDevolucaoGruposRtcService.DeveIgnorarItensCujoCstNaoExigeGrupo;
var
  Itens: DevolucaoRtcItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 2);
  Itens[0] := DevolucaoRtcItem.Create(1, 'Produto A', NovoIbsCbs('000', True));
  Itens[1] := DevolucaoRtcItem.Create(2, 'Produto B', NovoIbsCbs('999', False));

  Resultado := FService.Executar(Input(True, Itens));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarDevolucaoGruposRtcService.DeveIgnorarGrupoEmItemCujoCstNaoExigeGrupo;
var
  Itens: DevolucaoRtcItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 2);
  Itens[0] := DevolucaoRtcItem.Create(1, 'Produto A', NovoIbsCbs('000', False));
  Itens[1] := DevolucaoRtcItem.Create(2, 'Produto B', NovoIbsCbs('999', True));

  Resultado := FService.Executar(Input(True, Itens));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarDevolucaoGruposRtcService.DeveIgnorarItemSemContextoIbsCbs;
var
  Itens: DevolucaoRtcItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 2);
  Itens[0] := DevolucaoRtcItem.Create(1, 'Produto A', NovoIbsCbs('000', True));
  Itens[1] := DevolucaoRtcItem.Create(2, 'Produto B', nil);

  Resultado := FService.Executar(Input(True, Itens));

  Assert.IsTrue(Resultado.IsValid);
end;

procedure TTestValidarDevolucaoGruposRtcService.NaoDeveBloquearDocumentoQueNaoEDevolucao;
var
  Itens: DevolucaoRtcItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 2);
  Itens[0] := DevolucaoRtcItem.Create(1, 'Produto A', NovoIbsCbs('000', True));
  Itens[1] := DevolucaoRtcItem.Create(2, 'Produto B', NovoIbsCbs('000', False));

  Resultado := FService.Executar(Input(False, Itens));

  Assert.IsTrue(Resultado.IsValid);
  Assert.AreEqual(0, FRepo.Chamadas);
end;

procedure TTestValidarDevolucaoGruposRtcService.DeveConsultarCatalogoNaDataDoDocumento;
var
  Itens: DevolucaoRtcItens;
  Resultado: ValidacaoOutput;
begin
  SetLength(Itens, 1);
  Itens[0] := DevolucaoRtcItem.Create(1, 'Produto A', NovoIbsCbs('000', True));

  Resultado := FService.Executar(Input(True, Itens));

  Assert.IsTrue(Resultado.IsValid);
  Assert.AreEqual(1, FRepo.Chamadas);
  Assert.AreEqual('000', FRepo.UltimoCst);
  Assert.AreEqual(tbtCBS, FRepo.UltimoTributo);
  Assert.AreEqual(EncodeDate(2026, 1, 15), FRepo.UltimaData);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestValidarDevolucaoGruposRtcService);

end.
