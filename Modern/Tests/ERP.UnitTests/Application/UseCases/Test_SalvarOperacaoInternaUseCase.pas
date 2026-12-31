unit Test_SalvarOperacaoInternaUseCase;

interface

uses
  DUnitX.TestFramework,
  IOperacoesInternasRepositoryUnit,
  OperacaoInternaEtdUnit,
  OperacaoInternaTypesUnit,
  SalvarOperacaoInternaUseCaseUnit,
  RemoverOperacaoInternaUseCaseUnit;

type
  TStubOperacoesInternasRepo = class(IOperacoesInternasRepository)
  public
    StoredEntity: OperacaoInternaEtd;
    UltimoInputPost: OperacaoInternaEtd;
    UltimoInputPut: OperacaoInternaEtd;
    PossuiUsoEmDocumentosResult: Boolean;
    PostChamado: Boolean;
    PutChamado: Boolean;
    GetByIdChamado: Boolean;
    PossuiUsoConsultado: Boolean;
    constructor Create;
    destructor Destroy; override;
    function Post(Input: OperacaoInternaEtd): OperacaoInternaEtd; override;
    function Put(Input: OperacaoInternaEtd): OperacaoInternaEtd; override;
    function GetById(const Id: string): OperacaoInternaEtd; override;
    function ListCurrentAndActives(const CurrentId: string): OperacoesInternasEtd; override;
    function PossuiUsoEmDocumentos(const Id: string): Boolean; override;
  end;

  [TestFixture]
  TTestSalvarOperacaoInternaUseCase = class
  private
    FRepo: TStubOperacoesInternasRepo;
    FSalvarUseCase: SalvarOperacaoInternaUseCase;
    FRemoverUseCase: RemoverOperacaoInternaUseCase;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveConverterCodigosEDescricoesDeSentidoECredito;
    [Test]
    procedure DeveAplicarPadroesEfetivosUnicosEPreservarNecessitaAvaliacao;
    [Test]
    procedure DeveRejeitarInclusaoQuandoSentidoNaoInformado;
    [Test]
    procedure DeveAceitarInclusaoComEntradaSaidaENaoClassificada;
    [Test]
    procedure DeveRejeitarCodigosDeCreditoInvalidosEmEntradaENaoClassificada;
    [Test]
    procedure DeveLimparConfiguracaoCustoAoSalvarSaidaNaInclusaoEAlteracao;
    [Test]
    procedure DeveBloquearAlteracaoDeSentidoClassificadoEmUsoEmDocumentos;
    [Test]
    procedure DevePermitirClassificarOperacaoNaoClassificadaMesmoEmUso;
    [Test]
    procedure DevePermitirAlterarSentidoClassificadoQuandoSemUsoEmDocumentos;
    [Test]
    procedure DeveRejeitarEntidadeCarregadaSemConfiguracoes;
    [Test]
    procedure DevePreservarSentidoEConfiguracaoCustoAoEnviarParaLixeira;
    [Test]
    procedure DeveClonarPreservandoSentidoConfiguracaoCustoEEmpresasIndependentes;
    [Test]
    procedure DeveRejeitarInputNuloEOperacaoInexistenteNaAlteracao;
  end;

implementation

uses
  System.SysUtils,
  CreateEntityUseCaseOutputUnit,
  EValidacaoNegocioUnit,
  IntegerNullableUnit,
  StatusRegistroEnumUnit,
  TipoComunsUnit;

{ TStubOperacoesInternasRepo }

constructor TStubOperacoesInternasRepo.Create;
begin
  inherited Create(nil);
end;

destructor TStubOperacoesInternasRepo.Destroy;
begin
  FreeAndNil(UltimoInputPost);
  FreeAndNil(UltimoInputPut);
  FreeAndNil(StoredEntity);
  inherited;
end;

function TStubOperacoesInternasRepo.GetById(const Id: string): OperacaoInternaEtd;
begin
  GetByIdChamado := True;
  if StoredEntity = nil then
    Exit(nil);

  Result := OperacaoInternaEtd(StoredEntity.Clone());
end;

function TStubOperacoesInternasRepo.ListCurrentAndActives(
  const CurrentId: string
): OperacoesInternasEtd;
begin
  raise Exception.Create('TStubOperacoesInternasRepo.ListCurrentAndActives não esperado neste teste.');
end;

function TStubOperacoesInternasRepo.Post(Input: OperacaoInternaEtd): OperacaoInternaEtd;
begin
  PostChamado := True;
  FreeAndNil(UltimoInputPost);
  UltimoInputPost := OperacaoInternaEtd(Input.Clone());
  Result := OperacaoInternaEtd(Input.Clone());
end;

function TStubOperacoesInternasRepo.Put(Input: OperacaoInternaEtd): OperacaoInternaEtd;
begin
  PutChamado := True;
  FreeAndNil(UltimoInputPut);
  UltimoInputPut := OperacaoInternaEtd(Input.Clone());
  Result := OperacaoInternaEtd(Input.Clone());
end;

function TStubOperacoesInternasRepo.PossuiUsoEmDocumentos(const Id: string): Boolean;
begin
  PossuiUsoConsultado := True;
  Result := PossuiUsoEmDocumentosResult;
end;

{ TTestSalvarOperacaoInternaUseCase }

procedure TTestSalvarOperacaoInternaUseCase.Setup;
begin
  FRepo := TStubOperacoesInternasRepo.Create;
  FSalvarUseCase := SalvarOperacaoInternaUseCase.Create(FRepo);
  FRemoverUseCase := RemoverOperacaoInternaUseCase.Create(FRepo);
end;

procedure TTestSalvarOperacaoInternaUseCase.TearDown;
begin
  FreeAndNil(FRemoverUseCase);
  FreeAndNil(FSalvarUseCase);
  FreeAndNil(FRepo);
end;

procedure TTestSalvarOperacaoInternaUseCase.DeveConverterCodigosEDescricoesDeSentidoECredito;
var
  Sentido: SentidoOperacaoInterna;
  Permissao: PermissaoCreditoOperacaoInterna;
  PermissaoNull: PermissaoCreditoNullable;
  Codigo: IntegerNullable;
begin
  Assert.IsFalse(SentidoOperacaoInternaValido(soiNaoInformado));
  Assert.IsTrue(SentidoOperacaoInternaValido(soiNaoClassificada));
  Assert.IsTrue(SentidoOperacaoInternaValido(soiEntrada));
  Assert.IsTrue(SentidoOperacaoInternaValido(soiSaida));
  Assert.IsFalse(SentidoOperacaoInternaValido(SentidoOperacaoInterna(99)));

  Assert.IsFalse(SentidoOperacaoInternaClassificado(soiNaoInformado));
  Assert.IsFalse(SentidoOperacaoInternaClassificado(soiNaoClassificada));
  Assert.IsTrue(SentidoOperacaoInternaClassificado(soiEntrada));
  Assert.IsTrue(SentidoOperacaoInternaClassificado(soiSaida));

  Assert.IsTrue(SentidoOperacaoInternaPermiteConfiguracaoCredito(soiEntrada));
  Assert.IsTrue(SentidoOperacaoInternaPermiteConfiguracaoCredito(soiNaoClassificada));
  Assert.IsFalse(SentidoOperacaoInternaPermiteConfiguracaoCredito(soiSaida));
  Assert.IsFalse(SentidoOperacaoInternaPermiteConfiguracaoCredito(soiNaoInformado));

  Assert.IsTrue(SentidoOperacaoInternaParaCodigo(soiNaoClassificada).IsNull);
  Assert.AreEqual(1, SentidoOperacaoInternaParaCodigo(soiEntrada).Value);
  Assert.AreEqual(2, SentidoOperacaoInternaParaCodigo(soiSaida).Value);
  Assert.WillRaise(
    procedure
    begin
      SentidoOperacaoInternaParaCodigo(soiNaoInformado);
    end,
    Exception
  );

  Assert.IsTrue(TrySentidoOperacaoInternaDeCodigo(IntegerNullable.NullInstance, Sentido));
  Assert.AreEqual(Ord(soiNaoClassificada), Ord(Sentido));
  Assert.IsTrue(TrySentidoOperacaoInternaDeCodigo(IntegerNullable.Create(1), Sentido));
  Assert.AreEqual(Ord(soiEntrada), Ord(Sentido));
  Assert.IsTrue(TrySentidoOperacaoInternaDeCodigo(IntegerNullable.Create(2), Sentido));
  Assert.AreEqual(Ord(soiSaida), Ord(Sentido));
  Assert.IsFalse(TrySentidoOperacaoInternaDeCodigo(IntegerNullable.Create(0), Sentido));
  Assert.IsFalse(TrySentidoOperacaoInternaDeCodigo(IntegerNullable.Create(9), Sentido));

  Assert.AreEqual('', SentidoOperacaoInternaDescricao(soiNaoInformado));
  Assert.AreEqual('Não classificada', SentidoOperacaoInternaDescricao(soiNaoClassificada));
  Assert.AreEqual('Entrada', SentidoOperacaoInternaDescricao(soiEntrada));
  Assert.AreEqual('Saída', SentidoOperacaoInternaDescricao(soiSaida));

  Assert.IsTrue(PermissaoCreditoOperacaoInternaValida(pcoNaoPermite));
  Assert.IsTrue(PermissaoCreditoOperacaoInternaValida(pcoPermite));
  Assert.IsTrue(PermissaoCreditoOperacaoInternaValida(pcoNecessitaAvaliacao));
  Assert.IsFalse(PermissaoCreditoOperacaoInternaValida(PermissaoCreditoOperacaoInterna(9)));

  Assert.AreEqual(0, PermissaoCreditoOperacaoInternaParaCodigo(pcoNaoPermite));
  Assert.AreEqual(1, PermissaoCreditoOperacaoInternaParaCodigo(pcoPermite));
  Assert.AreEqual(2, PermissaoCreditoOperacaoInternaParaCodigo(pcoNecessitaAvaliacao));
  Assert.WillRaise(
    procedure
    begin
      PermissaoCreditoOperacaoInternaParaCodigo(PermissaoCreditoOperacaoInterna(7));
    end,
    Exception
  );

  Assert.IsTrue(TryPermissaoCreditoOperacaoInternaDeCodigo(0, Permissao));
  Assert.AreEqual(Ord(pcoNaoPermite), Ord(Permissao));
  Assert.IsTrue(TryPermissaoCreditoOperacaoInternaDeCodigo(1, Permissao));
  Assert.AreEqual(Ord(pcoPermite), Ord(Permissao));
  Assert.IsTrue(TryPermissaoCreditoOperacaoInternaDeCodigo(2, Permissao));
  Assert.AreEqual(Ord(pcoNecessitaAvaliacao), Ord(Permissao));
  Assert.IsFalse(TryPermissaoCreditoOperacaoInternaDeCodigo(3, Permissao));
  Assert.IsFalse(TryPermissaoCreditoOperacaoInternaDeCodigo(-1, Permissao));

  Codigo := PermissaoCreditoNullableParaCodigo(PermissaoCreditoNullable.NullInstance);
  Assert.IsTrue(Codigo.IsNull);
  Codigo := PermissaoCreditoNullableParaCodigo(PermissaoCreditoNullable.Create(pcoNecessitaAvaliacao));
  Assert.IsTrue(Codigo.HasValue);
  Assert.AreEqual(2, Codigo.Value);

  Assert.IsTrue(TryPermissaoCreditoNullableDeCodigo(IntegerNullable.NullInstance, PermissaoNull));
  Assert.IsTrue(PermissaoNull.IsNull);
  Assert.IsTrue(TryPermissaoCreditoNullableDeCodigo(IntegerNullable.Create(2), PermissaoNull));
  Assert.IsTrue(PermissaoNull.HasValue);
  Assert.AreEqual(Ord(pcoNecessitaAvaliacao), Ord(PermissaoNull.Value));
  Assert.IsFalse(TryPermissaoCreditoNullableDeCodigo(IntegerNullable.Create(8), PermissaoNull));

  Assert.AreEqual('Não permite crédito', PermissaoCreditoOperacaoInternaDescricao(pcoNaoPermite));
  Assert.AreEqual('Permite crédito', PermissaoCreditoOperacaoInternaDescricao(pcoPermite));
  Assert.AreEqual('Necessita de avaliação', PermissaoCreditoOperacaoInternaDescricao(pcoNecessitaAvaliacao));
end;

procedure TTestSalvarOperacaoInternaUseCase.DeveAplicarPadroesEfetivosUnicosEPreservarNecessitaAvaliacao;
var
  Config: ConfiguracaoCustoOperacaoInterna;
begin
  Config := ConfiguracaoCustoOperacaoInterna.Vazia;
  Assert.IsFalse(Config.PossuiAlgumValor);
  Assert.AreEqual(Ord(pcoPermite), Ord(Config.CreditoRegularEfetivo));
  Assert.AreEqual(Ord(pcoNaoPermite), Ord(Config.CreditoMonofasicoEfetivo));

  Config := ConfiguracaoCustoOperacaoInterna.Create(
    PermissaoCreditoNullable.Create(pcoNecessitaAvaliacao),
    PermissaoCreditoNullable.Create(pcoNecessitaAvaliacao)
  );
  Assert.IsTrue(Config.PossuiAlgumValor);
  Assert.AreEqual(Ord(pcoNecessitaAvaliacao), Ord(Config.CreditoRegularEfetivo));
  Assert.AreEqual(Ord(pcoNecessitaAvaliacao), Ord(Config.CreditoMonofasicoEfetivo));
end;

procedure TTestSalvarOperacaoInternaUseCase.DeveRejeitarInclusaoQuandoSentidoNaoInformado;
var
  Input: OperacaoInternaEtd;
  Output: CreateEntityUseCaseOutPut;
begin
  Input := OperacaoInternaEtd.Create;
  try
    Input.Descricao := 'COMPRA DE MERCADORIA';
    Output := FSalvarUseCase.Executar(Input);
    try
      Assert.IsFalse(Output.Validation.IsValid());
      Assert.AreEqual(1, Length(Output.Validation.Validations));
      Assert.AreEqual('Sentido', Output.Validation.Validations[0].FieldName);
      Assert.AreEqual('Sentido', Output.Validation.Validations[0].Display);
      Assert.IsFalse(FRepo.PostChamado);
    finally
      Output.Free;
    end;
  finally
    Input.Free;
  end;
end;

procedure TTestSalvarOperacaoInternaUseCase.DeveAceitarInclusaoComEntradaSaidaENaoClassificada;
var
  Sentidos: array[0..2] of SentidoOperacaoInterna;
  I: Integer;
  Input: OperacaoInternaEtd;
  Output: CreateEntityUseCaseOutPut;
begin
  Sentidos[0] := soiEntrada;
  Sentidos[1] := soiSaida;
  Sentidos[2] := soiNaoClassificada;

  for I := Low(Sentidos) to High(Sentidos) do
  begin
    FRepo.PostChamado := False;
    Input := OperacaoInternaEtd.Create;
    try
      Input.Descricao := 'OPERACAO ' + IntToStr(I);
      Input.Sentido := Sentidos[I];
      Output := FSalvarUseCase.Executar(Input);
      try
        Assert.IsTrue(Output.Validation.IsValid());
        Assert.IsTrue(FRepo.PostChamado);
        Assert.AreEqual(Ord(Sentidos[I]), Ord(FRepo.UltimoInputPost.Sentido));
      finally
        Output.Free;
      end;
    finally
      Input.Free;
    end;
  end;
end;

procedure TTestSalvarOperacaoInternaUseCase.DeveRejeitarCodigosDeCreditoInvalidosEmEntradaENaoClassificada;
var
  Input: OperacaoInternaEtd;
  Output: CreateEntityUseCaseOutPut;
begin
  Input := OperacaoInternaEtd.Create;
  try
    Input.Descricao := 'COMPRA COM CREDITO INVALIDO';
    Input.Sentido := soiEntrada;
    Input.ConfiguracaoCusto := ConfiguracaoCustoOperacaoInterna.Create(
      PermissaoCreditoNullable.Create(PermissaoCreditoOperacaoInterna(9)),
      PermissaoCreditoNullable.Create(PermissaoCreditoOperacaoInterna(8))
    );

    Output := FSalvarUseCase.Executar(Input);
    try
      Assert.IsFalse(Output.Validation.IsValid());
      Assert.AreEqual(2, Length(Output.Validation.Validations));
      Assert.AreEqual('CreditoRegular', Output.Validation.Validations[0].FieldName);
      Assert.AreEqual('Crédito no regime regular', Output.Validation.Validations[0].Display);
      Assert.AreEqual('CreditoMonofasico', Output.Validation.Validations[1].FieldName);
      Assert.AreEqual('Crédito na monofasia', Output.Validation.Validations[1].Display);
      Assert.IsFalse(FRepo.PostChamado);
    finally
      Output.Free;
    end;

    Input.Sentido := soiNaoClassificada;
    Output := FSalvarUseCase.Executar(Input);
    try
      Assert.IsFalse(Output.Validation.IsValid());
      Assert.AreEqual(2, Length(Output.Validation.Validations));
      Assert.IsFalse(FRepo.PostChamado);
    finally
      Output.Free;
    end;
  finally
    Input.Free;
  end;
end;

procedure TTestSalvarOperacaoInternaUseCase.DeveLimparConfiguracaoCustoAoSalvarSaidaNaInclusaoEAlteracao;
var
  Input: OperacaoInternaEtd;
  Output: CreateEntityUseCaseOutPut;
  ConfigPreenchida: ConfiguracaoCustoOperacaoInterna;
begin
  ConfigPreenchida := ConfiguracaoCustoOperacaoInterna.Create(
    PermissaoCreditoNullable.Create(pcoPermite),
    PermissaoCreditoNullable.Create(pcoNecessitaAvaliacao)
  );

  Input := OperacaoInternaEtd.Create;
  try
    Input.Descricao := 'VENDA SAIDA';
    Input.Sentido := soiSaida;
    Input.ConfiguracaoCusto := ConfigPreenchida;
    Output := FSalvarUseCase.Executar(Input);
    try
      Assert.IsTrue(Output.Validation.IsValid());
      Assert.IsTrue(FRepo.PostChamado);
      Assert.IsFalse(FRepo.UltimoInputPost.ConfiguracaoCusto.PossuiAlgumValor);
    finally
      Output.Free;
    end;
  finally
    Input.Free;
  end;

  FRepo.StoredEntity := OperacaoInternaEtd.Create(
    'OP-1', 10, 'COMPRA ORIGINAL', Now, Now, saAtivo, nil, soiEntrada, ConfigPreenchida, True
  );
  FRepo.PossuiUsoEmDocumentosResult := False;

  Input := OperacaoInternaEtd.Create(
    'OP-1', 10, 'ALTERADA PARA SAIDA', Now, Now, saAtivo, nil, soiSaida, ConfigPreenchida, True
  );
  try
    Output := FSalvarUseCase.Executar(Input);
    try
      Assert.IsTrue(Output.Validation.IsValid());
      Assert.IsTrue(FRepo.PutChamado);
      Assert.AreEqual(Ord(soiSaida), Ord(FRepo.UltimoInputPut.Sentido));
      Assert.IsFalse(FRepo.UltimoInputPut.ConfiguracaoCusto.PossuiAlgumValor);
    finally
      Output.Free;
    end;
  finally
    Input.Free;
  end;
end;

procedure TTestSalvarOperacaoInternaUseCase.DeveBloquearAlteracaoDeSentidoClassificadoEmUsoEmDocumentos;
var
  Input: OperacaoInternaEtd;
  Output: CreateEntityUseCaseOutPut;
begin
  FRepo.PossuiUsoEmDocumentosResult := True;

  // Entrada -> Saida bloqueado
  FRepo.StoredEntity := OperacaoInternaEtd.Create(
    'OP-ENT', 1, 'COMPRA', Now, Now, saAtivo, nil, soiEntrada, ConfiguracaoCustoOperacaoInterna.Vazia, True
  );
  Input := OperacaoInternaEtd.Create(
    'OP-ENT', 1, 'COMPRA', Now, Now, saAtivo, nil, soiSaida, ConfiguracaoCustoOperacaoInterna.Vazia, True
  );
  try
    Output := FSalvarUseCase.Executar(Input);
    try
      Assert.IsFalse(Output.Validation.IsValid());
      Assert.AreEqual(1, Length(Output.Validation.Validations));
      Assert.AreEqual('Sentido', Output.Validation.Validations[0].FieldName);
      Assert.IsFalse(FRepo.PutChamado);
    finally
      Output.Free;
    end;
  finally
    Input.Free;
  end;

  // Saida -> Nao classificada tambem bloqueado
  FreeAndNil(FRepo.StoredEntity);
  FRepo.StoredEntity := OperacaoInternaEtd.Create(
    'OP-SAI', 2, 'VENDA', Now, Now, saAtivo, nil, soiSaida, ConfiguracaoCustoOperacaoInterna.Vazia, True
  );
  Input := OperacaoInternaEtd.Create(
    'OP-SAI', 2, 'VENDA', Now, Now, saAtivo, nil, soiNaoClassificada, ConfiguracaoCustoOperacaoInterna.Vazia, True
  );
  try
    Output := FSalvarUseCase.Executar(Input);
    try
      Assert.IsFalse(Output.Validation.IsValid());
      Assert.AreEqual(1, Length(Output.Validation.Validations));
      Assert.AreEqual('Sentido', Output.Validation.Validations[0].FieldName);
      Assert.IsFalse(FRepo.PutChamado);
    finally
      Output.Free;
    end;
  finally
    Input.Free;
  end;
end;

procedure TTestSalvarOperacaoInternaUseCase.DevePermitirClassificarOperacaoNaoClassificadaMesmoEmUso;
var
  Input: OperacaoInternaEtd;
  Output: CreateEntityUseCaseOutPut;
begin
  FRepo.PossuiUsoEmDocumentosResult := True;
  FRepo.StoredEntity := OperacaoInternaEtd.Create(
    'OP-LEG', 3, 'OPERACAO LEGADA', Now, Now, saAtivo, nil,
    soiNaoClassificada, ConfiguracaoCustoOperacaoInterna.Vazia, True
  );

  Input := OperacaoInternaEtd.Create(
    'OP-LEG', 3, 'OPERACAO LEGADA', Now, Now, saAtivo, nil,
    soiEntrada, ConfiguracaoCustoOperacaoInterna.Vazia, True
  );
  try
    Output := FSalvarUseCase.Executar(Input);
    try
      Assert.IsTrue(Output.Validation.IsValid());
      Assert.IsTrue(FRepo.PutChamado);
      Assert.IsFalse(FRepo.PossuiUsoConsultado);
      Assert.AreEqual(Ord(soiEntrada), Ord(FRepo.UltimoInputPut.Sentido));
    finally
      Output.Free;
    end;
  finally
    Input.Free;
  end;
end;

procedure TTestSalvarOperacaoInternaUseCase.DevePermitirAlterarSentidoClassificadoQuandoSemUsoEmDocumentos;
var
  Input: OperacaoInternaEtd;
  Output: CreateEntityUseCaseOutPut;
begin
  FRepo.PossuiUsoEmDocumentosResult := False;
  FRepo.StoredEntity := OperacaoInternaEtd.Create(
    'OP-SEM-USO', 4, 'OPERACAO SEM USO', Now, Now, saAtivo, nil,
    soiEntrada, ConfiguracaoCustoOperacaoInterna.Vazia, True
  );

  Input := OperacaoInternaEtd.Create(
    'OP-SEM-USO', 4, 'OPERACAO SEM USO', Now, Now, saAtivo, nil,
    soiSaida, ConfiguracaoCustoOperacaoInterna.Vazia, True
  );
  try
    Output := FSalvarUseCase.Executar(Input);
    try
      Assert.IsTrue(Output.Validation.IsValid());
      Assert.IsTrue(FRepo.PossuiUsoConsultado);
      Assert.IsTrue(FRepo.PutChamado);
      Assert.AreEqual(Ord(soiSaida), Ord(FRepo.UltimoInputPut.Sentido));
    finally
      Output.Free;
    end;
  finally
    Input.Free;
  end;
end;

procedure TTestSalvarOperacaoInternaUseCase.DeveRejeitarEntidadeCarregadaSemConfiguracoes;
var
  Input: OperacaoInternaEtd;
begin
  Input := OperacaoInternaEtd.Create(
    'OP-PARCIAL', 5, 'LISTAGEM PARCIAL', Now, Now, saAtivo, nil,
    soiEntrada, ConfiguracaoCustoOperacaoInterna.Vazia, False
  );
  try
    Assert.WillRaise(
      procedure
      begin
        FSalvarUseCase.Executar(Input);
      end,
      EValidacaoNegocio
    );
    Assert.IsFalse(FRepo.PostChamado);
    Assert.IsFalse(FRepo.PutChamado);
  finally
    Input.Free;
  end;
end;

procedure TTestSalvarOperacaoInternaUseCase.DevePreservarSentidoEConfiguracaoCustoAoEnviarParaLixeira;
var
  Config: ConfiguracaoCustoOperacaoInterna;
begin
  Config := ConfiguracaoCustoOperacaoInterna.Create(
    PermissaoCreditoNullable.Create(pcoNaoPermite),
    PermissaoCreditoNullable.Create(pcoNecessitaAvaliacao)
  );
  FRepo.StoredEntity := OperacaoInternaEtd.Create(
    'OP-LIX', 6, 'COMPRA LIXEIRA', Now, Now, saAtivo, nil, soiEntrada, Config, True
  );

  FRemoverUseCase.Executar('OP-LIX');

  Assert.IsTrue(FRepo.PutChamado);
  Assert.AreEqual(Ord(saLixeira), Ord(FRepo.UltimoInputPut.Ativo));
  Assert.AreEqual(Ord(soiEntrada), Ord(FRepo.UltimoInputPut.Sentido));
  Assert.IsTrue(FRepo.UltimoInputPut.ConfiguracoesCarregadas);
  Assert.IsTrue(FRepo.UltimoInputPut.ConfiguracaoCusto.IsEqualTo(Config));
end;

procedure TTestSalvarOperacaoInternaUseCase.DeveClonarPreservandoSentidoConfiguracaoCustoEEmpresasIndependentes;
var
  Empresas: TArrayInteger;
  Config: ConfiguracaoCustoOperacaoInterna;
  Original: OperacaoInternaEtd;
  Clonada: OperacaoInternaEtd;
begin
  SetLength(Empresas, 2);
  Empresas[0] := 1;
  Empresas[1] := 2;

  Config := ConfiguracaoCustoOperacaoInterna.Create(
    PermissaoCreditoNullable.Create(pcoPermite),
    PermissaoCreditoNullable.Create(pcoNecessitaAvaliacao)
  );

  Original := OperacaoInternaEtd.Create(
    'OP-CLONE', 7, 'CLONE', Now, Now, saAtivo, Empresas, soiEntrada, Config, False
  );
  try
    Clonada := OperacaoInternaEtd(Original.Clone());
    try
      Assert.AreEqual(Ord(soiEntrada), Ord(Clonada.Sentido));
      Assert.IsTrue(Clonada.ConfiguracaoCusto.IsEqualTo(Config));
      Assert.AreEqual(Original.ConfiguracoesCarregadas, Clonada.ConfiguracoesCarregadas);
      Assert.AreEqual(2, Length(Clonada.EmpresasId));

      Original.EmpresasId[0] := 99;
      Assert.AreEqual(1, Clonada.EmpresasId[0]);
    finally
      Clonada.Free;
    end;
  finally
    Original.Free;
  end;
end;

procedure TTestSalvarOperacaoInternaUseCase.DeveRejeitarInputNuloEOperacaoInexistenteNaAlteracao;
var
  Output: CreateEntityUseCaseOutPut;
  Input: OperacaoInternaEtd;
begin
  Output := FSalvarUseCase.Executar(nil);
  try
    Assert.IsFalse(Output.Validation.IsValid());
    Assert.AreEqual('Descricao', Output.Validation.Validations[0].FieldName);
    Assert.IsFalse(FRepo.PostChamado);
  finally
    Output.Free;
  end;

  Input := OperacaoInternaEtd.Create(
    'OP-INEXISTENTE', 8, 'NAO EXISTE', Now, Now, saAtivo, nil,
    soiEntrada, ConfiguracaoCustoOperacaoInterna.Vazia, True
  );
  try
    Assert.WillRaise(
      procedure
      begin
        FSalvarUseCase.Executar(Input);
      end,
      EValidacaoNegocio
    );
    Assert.IsFalse(FRepo.PutChamado);
  finally
    Input.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSalvarOperacaoInternaUseCase);

end.