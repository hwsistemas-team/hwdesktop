unit Test_TributosDFeRepository;

interface

uses
  DUnitX.TestFramework,
  Classes,
  ConfigurationTestUnit,
  IDataBaseConnectionUnit,
  TributosDFeRepositoryUnit,
  TributoDFeContextEtdUnit,
  TributoDFeIbsCbsEtdUnit,
  TributoDFeTribSNIbsCbsEtdUnit,
  TributoDFeOrigemEnumUnit,
  TipoRegraTributoDFeEnumUnit;

type
  [TestFixture]
  TTestTributosDFeRepository = class
  private
    FConnection: IDataBaseConnection;
    FConfig: ConfigurationTest;
    FRepo: TributosDFeRepository;
    FCriados: TStringList;
    procedure VerificarTabelas;
    procedure RemoverCriados;
    function NovoId: string;
    function CriarTribSN(const AId: string): TributoDFeTribSNIbsCbsEtd;
    function CriarContexto(const AId: string;
      ATribSN: TributoDFeTribSNIbsCbsEtd): TributoDFeContextEtd;
    function Postar(Entidade: TributoDFeContextEtd): TributoDFeContextEtd;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveGravarELerGTribSN;

    [Test]
    procedure DeveLerGTribSNAusenteComoTribSNNulo;

    [Test]
    procedure DevePreservarNuloDistintoDeZeroNoGTribSN;

    [Test]
    procedure DeveRejeitarIBSIncompleto;

    [Test]
    procedure DeveRemoverGTribSNQuandoTribSNForNulo;
  end;

implementation

uses
  SysUtils,
  IBX.IB,
  ParameterValueUnit,
  ITransactionUnit,
  StringNullableUnit,
  DoubleNullableUnit,
  SetupTestUnit,
  SetupUnit;

const
  VIOLACAO_CHECK = 335544558;

{ TTestTributosDFeRepository }

procedure TTestTributosDFeRepository.Setup;
begin
  ModernInitialize();

  FConfig := GetConfig();

  // A escrita ocorre apenas no banco de teste; nunca no banco operacional
  // conectado por ModernInitialize.
  AppSetup.DatabaseConnection.Connect(
    Format('ConnectionString=%s;UserName=sysdba;Password=masterkey;LogSql=True',
      [FConfig.DatabaseNameSinc]));

  FConnection := AppSetup.DatabaseConnection;
  FRepo := TributosDFeRepository.Create(FConnection);
  FCriados := TStringList.Create;

  VerificarTabelas;
end;

procedure TTestTributosDFeRepository.TearDown;
begin
  RemoverCriados;
  FCriados.Free;
  FRepo.Free;

  AppSetup.DatabaseConnection.Connect(
    Format('ConnectionString=%s;UserName=sysdba;Password=masterkey;LogSql=True',
      [FConfig.DatabaseName]));

  ModernShutDown();
end;

procedure TTestTributosDFeRepository.VerificarTabelas;
begin
  try
    FConnection.ExecuteScalar('SELECT COUNT(*) FROM DFE_TRIB_CONTEXTO');
    FConnection.ExecuteScalar('SELECT COUNT(*) FROM DFE_TRIB_IBSCBS');
    FConnection.ExecuteScalar('SELECT COUNT(*) FROM DFE_TRIB_GTRIBSN');
  except
    on E: Exception do
      raise Exception.Create(
        'Pre-requisito ausente no banco de teste: as tabelas DFE_TRIB_CONTEXTO, ' +
        'DFE_TRIB_IBSCBS e DFE_TRIB_GTRIBSN devem estar disponiveis. Aplique a ' +
        'migracao integracao-motor-simples-nt2026005 (003-documento-simples-nacional) ' +
        'antes de executar a integracao. Detalhe: ' + E.Message);
  end;
end;

procedure TTestTributosDFeRepository.RemoverCriados;
var
  Transacao: ITransaction;
  I: Integer;
begin
  if FCriados.Count = 0 then
    Exit;

  Transacao := FConnection.BeginTransaction();
  try
    try
      for I := 0 to FCriados.Count - 1 do
        FConnection.ExecuteCommand(
          'DELETE FROM DFE_TRIB_CONTEXTO WHERE ID = :ID',
          ParametersBuilder.Create(1)
            .ByName('ID', FCriados[I])
            .Build());

      Transacao.Commit();
    except
      Transacao.Rollback();
      raise;
    end;
  finally
    Transacao.Free;
  end;
end;

function TTestTributosDFeRepository.NovoId: string;
var
  Guid: TGUID;
begin
  CreateGUID(Guid);
  Result := Copy(GUIDToString(Guid), 2, 36);
end;

function TTestTributosDFeRepository.CriarTribSN(
  const AId: string): TributoDFeTribSNIbsCbsEtd;
begin
  Result := TributoDFeTribSNIbsCbsEtd.Create(
    AId,
    DoubleNullable.Create(1.5),
    DoubleNullable.Create(15),
    2.5,
    25
  );
end;

function TTestTributosDFeRepository.CriarContexto(const AId: string;
  ATribSN: TributoDFeTribSNIbsCbsEtd): TributoDFeContextEtd;
var
  IbsCbs: TributoDFeIbsCbsEtd;
begin
  IbsCbs := TributoDFeIbsCbsEtd.Create(
    AId,
    StringNullable.NullInstance(),
    tctAutomatica,
    '000',
    '000001',
    False,
    DoubleNullable.NullInstance(),
    DoubleNullable.NullInstance(),
    nil,
    nil,
    nil,
    nil,
    nil,
    nil
  );
  IbsCbs.CAtivSN := StringNullable.Create('01');
  IbsCbs.TribSN := ATribSN;

  Result := TributoDFeContextEtd.Create(AId, tdfoNotaFiscal, nil, IbsCbs);
end;

function TTestTributosDFeRepository.Postar(
  Entidade: TributoDFeContextEtd): TributoDFeContextEtd;
var
  Transacao: ITransaction;
begin
  // O repositorio nao abre transacao: o chamador confirma a gravacao.
  Transacao := FConnection.BeginTransaction();
  try
    try
      Result := FRepo.Post(Entidade);
      Transacao.Commit();
    except
      Transacao.Rollback();
      raise;
    end;
  finally
    Transacao.Free;
  end;

  FCriados.Add(Entidade.Id);
end;

procedure TTestTributosDFeRepository.DeveGravarELerGTribSN;
var
  Id: string;
  Entidade: TributoDFeContextEtd;
  Salvo: TributoDFeContextEtd;
  Carregado: TributoDFeContextEtd;
begin
  Id := NovoId;
  Entidade := CriarContexto(Id, CriarTribSN(Id));
  try
    Salvo := Postar(Entidade);
    Salvo.Free;

    Carregado := FRepo.GetById(Id, tdfoNotaFiscal);
    try
      Assert.IsNotNull(Carregado);
      Assert.IsNotNull(Carregado.IbsCbs);
      Assert.IsNotNull(Carregado.IbsCbs.TribSN);
      Assert.IsFalse(Carregado.IbsCbs.CAtivSN.IsNull);
      Assert.AreEqual('01', Carregado.IbsCbs.CAtivSN.Value);
      Assert.AreEqual(Id, Carregado.IbsCbs.TribSN.Id);
      Assert.AreEqual(1.5, Carregado.IbsCbs.TribSN.PIbsSN.Value, 0.0001);
      Assert.AreEqual(15.0, Carregado.IbsCbs.TribSN.VIbsSN.Value, 0.0001);
      Assert.AreEqual(2.5, Carregado.IbsCbs.TribSN.PCbsSN, 0.0001);
      Assert.AreEqual(25.0, Carregado.IbsCbs.TribSN.VCbsSN, 0.0001);
    finally
      Carregado.Free;
    end;
  finally
    Entidade.Free;
  end;
end;

procedure TTestTributosDFeRepository.DeveLerGTribSNAusenteComoTribSNNulo;
var
  Id: string;
  Entidade: TributoDFeContextEtd;
  Salvo: TributoDFeContextEtd;
  Carregado: TributoDFeContextEtd;
begin
  Id := NovoId;
  Entidade := CriarContexto(Id, nil);
  Entidade.IbsCbs.CAtivSN := StringNullable.NullInstance();
  try
    Salvo := Postar(Entidade);
    Salvo.Free;

    Carregado := FRepo.GetById(Id, tdfoNotaFiscal);
    try
      Assert.IsNotNull(Carregado);
      Assert.IsNotNull(Carregado.IbsCbs);
      Assert.IsNull(Carregado.IbsCbs.TribSN);
      Assert.IsTrue(Carregado.IbsCbs.CAtivSN.IsNull);
    finally
      Carregado.Free;
    end;
  finally
    Entidade.Free;
  end;
end;

procedure TTestTributosDFeRepository.DevePreservarNuloDistintoDeZeroNoGTribSN;
var
  IdNulo: string;
  IdZero: string;
  EntidadeNula: TributoDFeContextEtd;
  EntidadeZero: TributoDFeContextEtd;
  TribSNNulo: TributoDFeTribSNIbsCbsEtd;
  TribSNZero: TributoDFeTribSNIbsCbsEtd;
  Salvo: TributoDFeContextEtd;
  Carregado: TributoDFeContextEtd;
begin
  IdNulo := NovoId;
  TribSNNulo := TributoDFeTribSNIbsCbsEtd.Create(
    IdNulo,
    DoubleNullable.NullInstance(),
    DoubleNullable.NullInstance(),
    0,
    0
  );
  EntidadeNula := CriarContexto(IdNulo, TribSNNulo);
  try
    Salvo := Postar(EntidadeNula);
    Salvo.Free;

    Carregado := FRepo.GetById(IdNulo, tdfoNotaFiscal);
    try
      Assert.IsNotNull(Carregado);
      Assert.IsNotNull(Carregado.IbsCbs.TribSN);
      Assert.IsTrue(Carregado.IbsCbs.TribSN.PIbsSN.IsNull,
        'pIBSSN nulo nao pode virar zero');
      Assert.IsTrue(Carregado.IbsCbs.TribSN.VIbsSN.IsNull,
        'vIBSSN nulo nao pode virar zero');
      Assert.AreEqual(0.0, Carregado.IbsCbs.TribSN.PCbsSN, 0.0001);
      Assert.AreEqual(0.0, Carregado.IbsCbs.TribSN.VCbsSN, 0.0001);
    finally
      Carregado.Free;
    end;
  finally
    EntidadeNula.Free;
  end;

  IdZero := NovoId;
  TribSNZero := TributoDFeTribSNIbsCbsEtd.Create(
    IdZero,
    DoubleNullable.Create(0),
    DoubleNullable.Create(0),
    0,
    0
  );
  EntidadeZero := CriarContexto(IdZero, TribSNZero);
  try
    Salvo := Postar(EntidadeZero);
    Salvo.Free;

    Carregado := FRepo.GetById(IdZero, tdfoNotaFiscal);
    try
      Assert.IsNotNull(Carregado);
      Assert.IsNotNull(Carregado.IbsCbs.TribSN);
      Assert.IsFalse(Carregado.IbsCbs.TribSN.PIbsSN.IsNull,
        'pIBSSN zero deve continuar informado');
      Assert.IsFalse(Carregado.IbsCbs.TribSN.VIbsSN.IsNull,
        'vIBSSN zero deve continuar informado');
      Assert.AreEqual(0.0, Carregado.IbsCbs.TribSN.PIbsSN.Value, 0.0001);
      Assert.AreEqual(0.0, Carregado.IbsCbs.TribSN.VIbsSN.Value, 0.0001);
    finally
      Carregado.Free;
    end;
  finally
    EntidadeZero.Free;
  end;
end;

procedure TTestTributosDFeRepository.DeveRejeitarIBSIncompleto;
var
  Id: string;
  Entidade: TributoDFeContextEtd;
  TribSN: TributoDFeTribSNIbsCbsEtd;
  Salvo: TributoDFeContextEtd;
  Falhou: Boolean;
  Mensagem: string;
begin
  Id := NovoId;
  TribSN := TributoDFeTribSNIbsCbsEtd.Create(
    Id,
    DoubleNullable.Create(1.5),
    DoubleNullable.NullInstance(),
    2.5,
    25
  );
  Entidade := CriarContexto(Id, TribSN);
  try
    Falhou := False;
    Mensagem := '';
    try
      Salvo := Postar(Entidade);
      Salvo.Free;
    except
      on E: EIBInterBaseError do
      begin
        Falhou := True;
        Mensagem := E.Message;
        Assert.AreEqual(VIOLACAO_CHECK, E.IBErrorCode,
          'codigo nativo do CHECK; mensagem: ' + E.Message);
        Assert.IsTrue(Pos('CK_DFE_TRIB_GTRIBSN_IBS', Mensagem) > 0,
          'a violacao deve citar CK_DFE_TRIB_GTRIBSN_IBS: ' + Mensagem);
      end;
    end;

    Assert.IsTrue(Falhou, 'pIBSSN informado com vIBSSN nulo deve violar o CHECK');
  finally
    Entidade.Free;
  end;
end;

procedure TTestTributosDFeRepository.DeveRemoverGTribSNQuandoTribSNForNulo;
var
  Id: string;
  Entidade: TributoDFeContextEtd;
  Salvo: TributoDFeContextEtd;
  Carregado: TributoDFeContextEtd;
begin
  Id := NovoId;
  Entidade := CriarContexto(Id, CriarTribSN(Id));
  try
    Salvo := Postar(Entidade);
    Salvo.Free;

    Carregado := FRepo.GetById(Id, tdfoNotaFiscal);
    try
      Assert.IsNotNull(Carregado);
      Assert.IsNotNull(Carregado.IbsCbs.TribSN);

      Carregado.IbsCbs.TribSN := nil;
      Salvo := Postar(Carregado);
    finally
      Carregado.Free;
    end;
    Salvo.Free;

    Carregado := FRepo.GetById(Id, tdfoNotaFiscal);
    try
      Assert.IsNotNull(Carregado);
      Assert.IsNull(Carregado.IbsCbs.TribSN,
        'sem TribSN o grupo DFE_TRIB_GTRIBSN deve ser removido');
    finally
      Carregado.Free;
    end;
  finally
    Entidade.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestTributosDFeRepository);

end.
