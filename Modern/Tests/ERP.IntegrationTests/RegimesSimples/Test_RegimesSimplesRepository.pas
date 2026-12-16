unit Test_RegimesSimplesRepository;

interface

uses
  DUnitX.TestFramework,
  Classes,
  ConfigurationTestUnit,
  IDataBaseConnectionUnit,
  DateAndTimeNullableUnit,
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit,
  RegimesSimplesRepositoryUnit,
  IDataAtualProviderUnit,
  DataAtualProviderUnit;

type
  [TestFixture]
  TTestRegimesSimplesRepository = class
  private
    FConnection: IDataBaseConnection;
    FConfig: ConfigurationTest;
    FRepo: RegimesSimplesRepository;
    FCriados: TStringList;
    FEmpresaId: Integer;
    FOutraEmpresaId: Integer;
    procedure CarregarEmpresas;
    procedure VerificarTabela;
    function Inserir(AEmpresaId: Integer; AInicio: TDate;
      const AFim: DateNullable; ARegime: RegimeApuracaoSimples;
      ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples = trisNaoInformado): RegimeSimplesEtd;
    function ViolacaoAoInserir(AEmpresaId: Integer; AInicio: TDate;
      const AFim: DateNullable; ARegime: RegimeApuracaoSimples; out ACodigo: Integer;
      out AMensagem: string): Boolean;
    function EhViolacaoDeUnicidade(ACodigo: Integer): Boolean;
    procedure LimparCriados;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveInserirELerVigencia;

    [Test]
    procedure DeveRestringirLeituraEListagemAEmpresa;

    [Test]
    procedure DeveListarOrdenadoPorInicioComESemBloqueio;

    [Test]
    procedure DeveAtualizarVigencia;

    [Test]
    procedure DeveDefinirFimSomenteEmVigenciaAberta;

    [Test]
    procedure DeveExcluirComIsolamentoPorEmpresa;

    [Test]
    procedure DeveRecusarExclusaoDeVigenciaIniciada;

    [Test]
    procedure DeveRecusarExclusaoDeVigenciaQueIniciaHoje;

    [Test]
    procedure DeveRejeitarInicioDuplicadoNaEmpresa;

    [Test]
    procedure DeveRejeitarSegundaVigenciaAbertaNaEmpresa;

    [Test]
    procedure DevePermitirVigenciaAbertaEmEmpresasDistintas;

    [Test]
    procedure DeveRejeitarFimAnteriorAoInicioERegimeInvalido;

    [Test]
    procedure DeveLerDataAtualDoServidor;
  end;

implementation

uses
  SysUtils,
  IBX.IB,
  ParameterValueUnit,
  ITransactionUnit,
  SetupTestUnit,
  SetupUnit;

const
  INICIO_A = 60000;
  INICIO_B = 60100;
  // Codigos nativos do Firebird 2.5: duplicidade em indice unico (registro confirmado e na mesma
  // transacao) e CHECK violado.
  VIOLACAO_UNICA = 335544349;
  VIOLACAO_UNICA_NA_TRANSACAO = 335544665;
  VIOLACAO_CHECK = 335544558;

{ TTestRegimesSimplesRepository }

procedure TTestRegimesSimplesRepository.Setup;
begin
  ModernInitialize();

  FConfig := GetConfig();

  // A escrita ocorre apenas no banco de teste; nunca no banco operacional
  // conectado por ModernInitialize.
  AppSetup.DatabaseConnection.Connect(
    Format('ConnectionString=%s;UserName=sysdba;Password=masterkey;LogSql=True',
      [FConfig.DatabaseNameSinc]));

  FConnection := AppSetup.DatabaseConnection;
  FRepo := RegimesSimplesRepository.Create(FConnection);
  FCriados := TStringList.Create;

  VerificarTabela;
  CarregarEmpresas;
end;

procedure TTestRegimesSimplesRepository.TearDown;
begin
  LimparCriados;
  FCriados.Free;
  FRepo.Free;

  AppSetup.DatabaseConnection.Connect(
    Format('ConnectionString=%s;UserName=sysdba;Password=masterkey;LogSql=True',
      [FConfig.DatabaseName]));

  ModernShutDown();
end;

procedure TTestRegimesSimplesRepository.VerificarTabela;
begin
  try
    FConnection.ExecuteScalar('SELECT COUNT(*) FROM REGIME_IBS_CBS_SIMPLES');
  except
    on E: Exception do
      raise Exception.Create(
        'Pre-requisito ausente no banco de teste: a tabela REGIME_IBS_CBS_SIMPLES ' +
        'nao esta disponivel. Aplique a migracao cadastro-fiscal-simples-nacional ' +
        '(001-regime-ibs-cbs-simples) antes de executar a integracao. Detalhe: ' +
        E.Message);
  end;
end;

procedure TTestRegimesSimplesRepository.CarregarEmpresas;
begin
  FEmpresaId := FConnection.ExecuteScalar(
    'SELECT FIRST 1 COD_EMPRESA FROM EMPRESA').AsInteger;
  FOutraEmpresaId := FConnection.ExecuteScalar(
    'SELECT FIRST 1 COD_EMPRESA FROM EMPRESA WHERE COD_EMPRESA <> :COD_EMPRESA',
    ParametersBuilder.Create(1)
      .ByName('COD_EMPRESA', FEmpresaId)
      .Build()).AsInteger;

  if (FEmpresaId <= 0) or (FOutraEmpresaId <= 0) then
    raise Exception.Create(
      'Pre-requisitos ausentes no banco de teste: empresa e segunda empresa ' +
      '(EMPRESA). Os testes de integracao nao podem ser considerados executados.');

  // O indice de vigencia aberta torna os testes dependentes de empresas sem
  // vigencia cadastrada; os testes nao apagam dados que nao criaram.
  if FConnection.ExecuteScalar(
    'SELECT COUNT(*) FROM REGIME_IBS_CBS_SIMPLES ' +
    ' WHERE COD_EMPRESA = :EMPRESA OR COD_EMPRESA = :OUTRA_EMPRESA',
    ParametersBuilder.Create(2)
      .ByName('EMPRESA', FEmpresaId)
      .ByName('OUTRA_EMPRESA', FOutraEmpresaId)
      .Build()).AsInteger > 0 then
    raise Exception.Create(
      'Pre-requisito ausente no banco de teste: as duas empresas usadas pelos ' +
      'testes ja possuem vigencias cadastradas.');
end;

function TTestRegimesSimplesRepository.Inserir(AEmpresaId: Integer;
  AInicio: TDate; const AFim: DateNullable;
  ARegime: RegimeApuracaoSimples; ATpRegimeIbsCbs: TipoRegimeIbsCbsSimples): RegimeSimplesEtd;
var
  Base: RegimeSimplesEtd;
  Transacao: ITransaction;
begin
  Base := RegimeSimplesEtd.Create('', AEmpresaId, AInicio, AFim, ARegime, 0, 0);
  Base.TpRegimeIbsCbs := ATpRegimeIbsCbs;
  try
    Transacao := FConnection.BeginTransaction();
    try
      try
        Result := FRepo.Inserir(Base);
        Transacao.Commit();
      except
        Transacao.Rollback();
        raise;
      end;
    finally
      Transacao.Free;
    end;
  finally
    Base.Free;
  end;

  FCriados.Add(Result.Id);
end;

function TTestRegimesSimplesRepository.ViolacaoAoInserir(AEmpresaId: Integer;
  AInicio: TDate; const AFim: DateNullable; ARegime: RegimeApuracaoSimples;
  out ACodigo: Integer; out AMensagem: string): Boolean;
var
  Criada: RegimeSimplesEtd;
begin
  Result := False;
  ACodigo := 0;
  AMensagem := '';

  try
    Criada := Inserir(AEmpresaId, AInicio, AFim, ARegime);
    Criada.Free;
  except
    on E: EIBInterBaseError do
    begin
      ACodigo := E.IBErrorCode;
      AMensagem := E.Message;
      Result := True;
    end;
  end;
end;

function TTestRegimesSimplesRepository.EhViolacaoDeUnicidade(ACodigo: Integer): Boolean;
begin
  Result := (ACodigo = VIOLACAO_UNICA) or (ACodigo = VIOLACAO_UNICA_NA_TRANSACAO);
end;

procedure TTestRegimesSimplesRepository.LimparCriados;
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
          'DELETE FROM REGIME_IBS_CBS_SIMPLES WHERE ID = :ID',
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

procedure TTestRegimesSimplesRepository.DeveInserirELerVigencia;
var
  Criada: RegimeSimplesEtd;
  Lida: RegimeSimplesEtd;
begin
  Criada := Inserir(FEmpresaId, INICIO_A, DateNullable.NullInstance(), rasCbsNoDASIbsRegular,
    trisPendenteCrt2);
  try
    Assert.AreEqual(36, Length(Criada.Id), 'o identificador deve ser um UUID de 36 caracteres');

    Lida := FRepo.ObterPorId(Criada.Id, FEmpresaId);
    try
      Assert.IsNotNull(Lida);
      Assert.AreEqual(FEmpresaId, Lida.CodEmpresa);
      Assert.IsTrue(Trunc(Lida.InicioVigencia) = INICIO_A, 'inicio da vigencia');
      Assert.IsTrue(Lida.FimVigencia.IsNull, 'vigencia aberta');
      Assert.AreEqual(Integer(rasCbsNoDASIbsRegular), Integer(Lida.Regime));
      Assert.IsTrue(Lida.TpRegimeIbsCbs = trisPendenteCrt2, 'tipo de regime IBS/CBS');
      Assert.IsTrue(Lida.DataCadastro > 0, 'DATA_CADASTRO preenchida pelo banco');
    finally
      Lida.Free;
    end;
  finally
    Criada.Free;
  end;
end;

procedure TTestRegimesSimplesRepository.DeveRestringirLeituraEListagemAEmpresa;
var
  Criada: RegimeSimplesEtd;
  Lista: RegimeSimplesEtdList;
  Transacao: ITransaction;
begin
  Criada := Inserir(FEmpresaId, INICIO_A, DateNullable.NullInstance(), rasCbsNoDASIbsRegular);
  try
    Assert.IsNull(FRepo.ObterPorId(Criada.Id, FOutraEmpresaId));

    Lista := FRepo.ListarPorEmpresa(FOutraEmpresaId);
    try
      Assert.AreEqual(0, Lista.Count, 'listagem da outra empresa');
    finally
      Lista.Free;
    end;

    Transacao := FConnection.BeginTransaction();
    try
      Lista := FRepo.ListarPorEmpresaParaGravacao(FOutraEmpresaId);
      try
        Assert.AreEqual(0, Lista.Count, 'listagem para gravacao da outra empresa');
      finally
        Lista.Free;
      end;
      Transacao.Commit();
    finally
      Transacao.Free;
    end;
  finally
    Criada.Free;
  end;
end;

procedure TTestRegimesSimplesRepository.DeveListarOrdenadoPorInicioComESemBloqueio;
var
  Posterior: RegimeSimplesEtd;
  Anterior: RegimeSimplesEtd;
  Lista: RegimeSimplesEtdList;
  Transacao: ITransaction;
begin
  Posterior := Inserir(FEmpresaId, INICIO_B, DateNullable.NullInstance(), rasAmbosRegulares);
  Anterior := Inserir(FEmpresaId, INICIO_A, DateNullable.Create(INICIO_B - 1), rasIbsCbsNoDAS);
  try
    Lista := FRepo.ListarPorEmpresa(FEmpresaId);
    try
      Assert.AreEqual(2, Lista.Count);
      Assert.AreEqual(Anterior.Id, RegimeSimplesEtd(Lista[0]).Id);
      Assert.AreEqual(Posterior.Id, RegimeSimplesEtd(Lista[1]).Id);
    finally
      Lista.Free;
    end;

    Transacao := FConnection.BeginTransaction();
    try
      Lista := FRepo.ListarPorEmpresaParaGravacao(FEmpresaId);
      try
        Assert.AreEqual(2, Lista.Count);
        Assert.AreEqual(Anterior.Id, RegimeSimplesEtd(Lista[0]).Id);
        Assert.AreEqual(Posterior.Id, RegimeSimplesEtd(Lista[1]).Id);
      finally
        Lista.Free;
      end;
      Transacao.Commit();
    finally
      Transacao.Free;
    end;
  finally
    Anterior.Free;
    Posterior.Free;
  end;
end;

procedure TTestRegimesSimplesRepository.DeveAtualizarVigencia;
var
  Criada: RegimeSimplesEtd;
  Atualizada: RegimeSimplesEtd;
  Transacao: ITransaction;
begin
  Criada := Inserir(FEmpresaId, INICIO_A, DateNullable.NullInstance(), rasIbsCbsNoDAS);
  try
    Criada.Regime := rasAmbosRegulares;
    Criada.FimVigencia := DateNullable.Create(INICIO_B);

    Transacao := FConnection.BeginTransaction();
    try
      try
        Atualizada := FRepo.Atualizar(Criada);
        Transacao.Commit();
      except
        Transacao.Rollback();
        raise;
      end;
    finally
      Transacao.Free;
    end;

    try
      Assert.AreEqual(Integer(rasAmbosRegulares), Integer(Atualizada.Regime));
      Assert.IsFalse(Atualizada.FimVigencia.IsNull);
      Assert.IsTrue(Trunc(Atualizada.FimVigencia.Value) = INICIO_B, 'fim da vigencia');
    finally
      Atualizada.Free;
    end;
  finally
    Criada.Free;
  end;
end;

procedure TTestRegimesSimplesRepository.DeveDefinirFimSomenteEmVigenciaAberta;
var
  Primeira: RegimeSimplesEtd;
  Segunda: RegimeSimplesEtd;
  Lida: RegimeSimplesEtd;
  Transacao: ITransaction;
begin
  Primeira := Inserir(FEmpresaId, INICIO_A, DateNullable.NullInstance(), rasIbsCbsNoDAS);
  try
    Transacao := FConnection.BeginTransaction();
    try
      try
        Assert.IsTrue(FRepo.DefinirFim(Primeira.Id, FEmpresaId, INICIO_B - 1),
          'primeiro encerramento da vigencia aberta');
        Assert.IsFalse(FRepo.DefinirFim(Primeira.Id, FEmpresaId, INICIO_B),
          'vigencia ja encerrada nao pode ser encerrada de novo');
        Transacao.Commit();
      except
        Transacao.Rollback();
        raise;
      end;
    finally
      Transacao.Free;
    end;

    Lida := FRepo.ObterPorId(Primeira.Id, FEmpresaId);
    try
      Assert.IsTrue(Trunc(Lida.FimVigencia.Value) = INICIO_B - 1, 'fim preservado');
    finally
      Lida.Free;
    end;

    Segunda := Inserir(FEmpresaId, INICIO_B, DateNullable.NullInstance(), rasAmbosRegulares);
    try
      Transacao := FConnection.BeginTransaction();
      try
        try
          Assert.IsFalse(FRepo.DefinirFim(Segunda.Id, FOutraEmpresaId, INICIO_B + 10),
            'outra empresa nao encerra a vigencia');
          Transacao.Commit();
        except
          Transacao.Rollback();
          raise;
        end;
      finally
        Transacao.Free;
      end;

      Lida := FRepo.ObterPorId(Segunda.Id, FEmpresaId);
      try
        Assert.IsTrue(Lida.FimVigencia.IsNull, 'vigencia continua aberta');
      finally
        Lida.Free;
      end;
    finally
      Segunda.Free;
    end;
  finally
    Primeira.Free;
  end;
end;

procedure TTestRegimesSimplesRepository.DeveExcluirComIsolamentoPorEmpresa;
var
  Criada: RegimeSimplesEtd;
  Lida: RegimeSimplesEtd;
  Transacao: ITransaction;
begin
  Criada := Inserir(FEmpresaId, INICIO_A, DateNullable.NullInstance(), rasIbsCbsNoDAS);
  try
    Transacao := FConnection.BeginTransaction();
    try
      try
        Assert.IsFalse(FRepo.Excluir(Criada.Id, FOutraEmpresaId, Date, Criada.InicioVigencia, Criada.FimVigencia, Criada.Regime),
          'outra empresa nao exclui a vigencia');
        Transacao.Commit();
      except
        Transacao.Rollback();
        raise;
      end;
    finally
      Transacao.Free;
    end;

    Lida := FRepo.ObterPorId(Criada.Id, FEmpresaId);
    Assert.IsNotNull(Lida, 'vigencia preservada');
    Lida.Free;

    Transacao := FConnection.BeginTransaction();
    try
      try
        Assert.IsTrue(FRepo.Excluir(Criada.Id, FEmpresaId, Date, Criada.InicioVigencia, Criada.FimVigencia, Criada.Regime), 'exclusao da propria empresa');
        Assert.IsFalse(FRepo.Excluir(Criada.Id, FEmpresaId, Date, Criada.InicioVigencia, Criada.FimVigencia, Criada.Regime), 'vigencia ja excluida');
        Transacao.Commit();
      except
        Transacao.Rollback();
        raise;
      end;
    finally
      Transacao.Free;
    end;

    Assert.IsNull(FRepo.ObterPorId(Criada.Id, FEmpresaId));
  finally
    Criada.Free;
  end;
end;

procedure TTestRegimesSimplesRepository.DeveRecusarExclusaoDeVigenciaIniciada;
var
  Criada: RegimeSimplesEtd;
  Lida: RegimeSimplesEtd;
  Transacao: ITransaction;
begin
  Criada := Inserir(FEmpresaId, Date - 1, DateNullable.NullInstance(), rasIbsCbsNoDAS);
  try
    Transacao := FConnection.BeginTransaction();
    try
      try
        Assert.IsFalse(FRepo.Excluir(Criada.Id, FEmpresaId, Date, Criada.InicioVigencia, Criada.FimVigencia, Criada.Regime),
          'o DELETE deve recusar vigencia iniciada mesmo apos a leitura');
        Transacao.Commit();
      except
        Transacao.Rollback();
        raise;
      end;
    finally
      Transacao.Free;
    end;

    Lida := FRepo.ObterPorId(Criada.Id, FEmpresaId);
    Assert.IsNotNull(Lida, 'vigencia preservada');
    Lida.Free;
  finally
    Criada.Free;
  end;
end;

procedure TTestRegimesSimplesRepository.DeveRecusarExclusaoDeVigenciaQueIniciaHoje;
var
  Criada: RegimeSimplesEtd;
  Lida: RegimeSimplesEtd;
  Transacao: ITransaction;
begin
  Criada := Inserir(FEmpresaId, Date, DateNullable.NullInstance(), rasIbsCbsNoDAS);
  try
    Transacao := FConnection.BeginTransaction();
    try
      try
        Assert.IsFalse(FRepo.Excluir(Criada.Id, FEmpresaId, Date, Criada.InicioVigencia, Criada.FimVigencia, Criada.Regime),
          'o DELETE nao pode excluir vigencia que inicia hoje');
        Transacao.Commit();
      except
        Transacao.Rollback();
        raise;
      end;
    finally
      Transacao.Free;
    end;

    Lida := FRepo.ObterPorId(Criada.Id, FEmpresaId);
    Assert.IsNotNull(Lida, 'vigencia preservada');
    Lida.Free;
  finally
    Criada.Free;
  end;
end;

procedure TTestRegimesSimplesRepository.DeveRejeitarInicioDuplicadoNaEmpresa;
var
  Criada: RegimeSimplesEtd;
  Codigo: Integer;
  Mensagem: string;
begin
  Criada := Inserir(FEmpresaId, INICIO_A, DateNullable.Create(INICIO_B), rasIbsCbsNoDAS);
  try
    Assert.IsTrue(ViolacaoAoInserir(FEmpresaId, INICIO_A, DateNullable.Create(INICIO_B + 10),
      rasAmbosRegulares, Codigo, Mensagem), 'UNQ_REGIME_SIMPLES_EMP_INI deve rejeitar o mesmo inicio');
    Assert.IsTrue(EhViolacaoDeUnicidade(Codigo),
      'codigo nativo de unicidade esperado; recebido ' + IntToStr(Codigo) + ': ' + Mensagem);
    Assert.IsTrue(Pos('UNQ_REGIME_SIMPLES_EMP_INI', Mensagem) > 0,
      'a violacao deve citar UNQ_REGIME_SIMPLES_EMP_INI: ' + Mensagem);
  finally
    Criada.Free;
  end;
end;

procedure TTestRegimesSimplesRepository.DeveRejeitarSegundaVigenciaAbertaNaEmpresa;
var
  Criada: RegimeSimplesEtd;
  Codigo: Integer;
  Mensagem: string;
begin
  Criada := Inserir(FEmpresaId, INICIO_A, DateNullable.NullInstance(), rasIbsCbsNoDAS);
  try
    Assert.IsTrue(ViolacaoAoInserir(FEmpresaId, INICIO_B, DateNullable.NullInstance(),
      rasAmbosRegulares, Codigo, Mensagem), 'IDX_REGIME_SIMPLES_ABERTA deve rejeitar a segunda vigencia aberta');
    Assert.IsTrue(EhViolacaoDeUnicidade(Codigo),
      'codigo nativo de unicidade esperado; recebido ' + IntToStr(Codigo) + ': ' + Mensagem);
    Assert.IsTrue(Pos('IDX_REGIME_SIMPLES_ABERTA', Mensagem) > 0,
      'a violacao deve citar IDX_REGIME_SIMPLES_ABERTA: ' + Mensagem);
  finally
    Criada.Free;
  end;
end;

procedure TTestRegimesSimplesRepository.DevePermitirVigenciaAbertaEmEmpresasDistintas;
var
  DaEmpresa: RegimeSimplesEtd;
  DaOutra: RegimeSimplesEtd;
begin
  DaEmpresa := Inserir(FEmpresaId, INICIO_A, DateNullable.NullInstance(), rasIbsCbsNoDAS);
  try
    DaOutra := Inserir(FOutraEmpresaId, INICIO_A, DateNullable.NullInstance(), rasAmbosRegulares);
    DaOutra.Free;
  finally
    DaEmpresa.Free;
  end;
end;

procedure TTestRegimesSimplesRepository.DeveRejeitarFimAnteriorAoInicioERegimeInvalido;
var
  Codigo: Integer;
  Mensagem: string;
begin
  Assert.IsTrue(ViolacaoAoInserir(FEmpresaId, INICIO_B, DateNullable.Create(INICIO_A), rasIbsCbsNoDAS,
    Codigo, Mensagem), 'CK_REGIME_SIMPLES_FIM deve rejeitar fim anterior ao inicio');
  Assert.AreEqual(VIOLACAO_CHECK, Codigo, 'codigo nativo do CHECK; mensagem: ' + Mensagem);
  Assert.IsTrue(Pos('CK_REGIME_SIMPLES_FIM', Mensagem) > 0,
    'a violacao deve citar CK_REGIME_SIMPLES_FIM: ' + Mensagem);

  Assert.IsTrue(ViolacaoAoInserir(FEmpresaId, INICIO_A, DateNullable.NullInstance(), rasNaoDefinido,
    Codigo, Mensagem), 'CK_REGIME_SIMPLES_REGIME deve rejeitar regime fora de 1..3');
  Assert.AreEqual(VIOLACAO_CHECK, Codigo, 'codigo nativo do CHECK; mensagem: ' + Mensagem);
  Assert.IsTrue(Pos('CK_REGIME_SIMPLES_REGIME', Mensagem) > 0,
    'a violacao deve citar CK_REGIME_SIMPLES_REGIME: ' + Mensagem);
end;

procedure TTestRegimesSimplesRepository.DeveLerDataAtualDoServidor;
var
  Provider: IDataAtualProvider;
  Hoje: TDate;
begin
  Provider := DataAtualProvider.Create(FConnection);
  Hoje := Provider.Hoje();

  Assert.IsTrue(Hoje = Trunc(Hoje), 'a data nao pode conter hora');
  Assert.IsTrue(Abs(Hoje - Date) <= 1, 'a data do servidor deve ser a data corrente');
end;

initialization
  TDUnitX.RegisterTestFixture(TTestRegimesSimplesRepository);

end.
