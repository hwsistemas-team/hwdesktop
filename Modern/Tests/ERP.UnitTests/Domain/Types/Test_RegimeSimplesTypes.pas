unit Test_RegimeSimplesTypes;

interface

uses
  DUnitX.TestFramework,
  RegimeSimplesTypesUnit;

type
  [TestFixture]
  TTestRegimeSimplesTypes = class
  public
    [Test]
    procedure DeveConverterCodigosValidosParaRegime;

    [Test]
    procedure DeveConverterCodigoInvalidoParaNaoDefinido;

    [Test]
    procedure DeveRetornarCodigoNumericoDoRegime;

    [Test]
    procedure DeveDescreverCadaRegime;

    [Test]
    procedure DeveConverterCodigosValidosParaTipoRegimeIbsCbs;

    [Test]
    procedure DeveConverterCodigoInvalidoParaTipoRegimeNaoInformado;

    [Test]
    procedure DeveRetornarCodigoNumericoDoTipoRegimeIbsCbs;

    [Test]
    procedure DeveDescreverCadaTipoRegimeIbsCbs;

    [Test]
    [TestCase('Simples', 'SIMPLES,1')]
    [TestCase('Excesso', 'SIMPLES / EXCESSO,2')]
    [TestCase('ExcessoOpcaoDoCadastro', 'SIMPLES / EXCESSO : Excesso Sub Limite da Receita Bruta.,2')]
    [TestCase('LucroReal', 'LUCRO REAL,3')]
    [TestCase('LucroPresumido', 'LUCRO PRESUMIDO,3')]
    [TestCase('NaoPreenchido', ',3')]
    procedure DeveConverterRegimeDaEmpresaEmCrt(const ARegimeEmpresa: string; ACrt: Integer);

    [Test]
    procedure DeveConverterRegimeDaEmpresaSemDiferenciarCaixaNemEspacosNasPontas;

    [Test]
    procedure DeveCriarResultadoHabilitadoComRegimeEVigencia;

    [Test]
    procedure DeveCriarResultadoDesligadoEErroSemHabilitar;
  end;

implementation

uses
  SysUtils,
  DateAndTimeNullableUnit;

{ TTestRegimeSimplesTypes }

procedure TTestRegimeSimplesTypes.DeveConverterCodigosValidosParaRegime;
begin
  Assert.IsTrue(RegimeApuracaoSimplesDeCodigo(1) = rasIbsCbsNoDAS);
  Assert.IsTrue(RegimeApuracaoSimplesDeCodigo(2) = rasCbsNoDASIbsRegular);
  Assert.IsTrue(RegimeApuracaoSimplesDeCodigo(3) = rasAmbosRegulares);
end;

procedure TTestRegimeSimplesTypes.DeveConverterCodigoInvalidoParaNaoDefinido;
begin
  Assert.IsTrue(RegimeApuracaoSimplesDeCodigo(0) = rasNaoDefinido);
  Assert.IsTrue(RegimeApuracaoSimplesDeCodigo(4) = rasNaoDefinido);
  Assert.IsTrue(RegimeApuracaoSimplesDeCodigo(-1) = rasNaoDefinido);
end;

procedure TTestRegimeSimplesTypes.DeveRetornarCodigoNumericoDoRegime;
begin
  Assert.AreEqual(0, RegimeApuracaoSimplesCodigo(rasNaoDefinido));
  Assert.AreEqual(1, RegimeApuracaoSimplesCodigo(rasIbsCbsNoDAS));
  Assert.AreEqual(2, RegimeApuracaoSimplesCodigo(rasCbsNoDASIbsRegular));
  Assert.AreEqual(3, RegimeApuracaoSimplesCodigo(rasAmbosRegulares));
end;

procedure TTestRegimeSimplesTypes.DeveDescreverCadaRegime;
begin
  Assert.AreEqual('1 - IBS/CBS no DAS', RegimeApuracaoSimplesDescricao(rasIbsCbsNoDAS));
  Assert.AreEqual('2 - IBS regular e CBS no DAS', RegimeApuracaoSimplesDescricao(rasCbsNoDASIbsRegular));
  Assert.AreEqual('3 - IBS/CBS no regime regular', RegimeApuracaoSimplesDescricao(rasAmbosRegulares));
  Assert.AreEqual('', RegimeApuracaoSimplesDescricao(rasNaoDefinido));
end;

procedure TTestRegimeSimplesTypes.DeveConverterCodigosValidosParaTipoRegimeIbsCbs;
begin
  Assert.IsTrue(TipoRegimeIbsCbsSimplesDeCodigo(1) = trisSnRegimeRegular);
  Assert.IsTrue(TipoRegimeIbsCbsSimplesDeCodigo(2) = trisPendenteCrt1);
  Assert.IsTrue(TipoRegimeIbsCbsSimplesDeCodigo(3) = trisPendenteCrt2);
  Assert.IsTrue(TipoRegimeIbsCbsSimplesDeCodigo(4) = trisPendenteRegimeRegular);
end;

procedure TTestRegimeSimplesTypes.DeveConverterCodigoInvalidoParaTipoRegimeNaoInformado;
begin
  Assert.IsTrue(TipoRegimeIbsCbsSimplesDeCodigo(0) = trisNaoInformado);
  Assert.IsTrue(TipoRegimeIbsCbsSimplesDeCodigo(5) = trisNaoInformado);
  Assert.IsTrue(TipoRegimeIbsCbsSimplesDeCodigo(-1) = trisNaoInformado);
end;

procedure TTestRegimeSimplesTypes.DeveRetornarCodigoNumericoDoTipoRegimeIbsCbs;
begin
  Assert.AreEqual(0, TipoRegimeIbsCbsSimplesCodigo(trisNaoInformado));
  Assert.AreEqual(1, TipoRegimeIbsCbsSimplesCodigo(trisSnRegimeRegular));
  Assert.AreEqual(2, TipoRegimeIbsCbsSimplesCodigo(trisPendenteCrt1));
  Assert.AreEqual(3, TipoRegimeIbsCbsSimplesCodigo(trisPendenteCrt2));
  Assert.AreEqual(4, TipoRegimeIbsCbsSimplesCodigo(trisPendenteRegimeRegular));
end;

procedure TTestRegimeSimplesTypes.DeveDescreverCadaTipoRegimeIbsCbs;
begin
  Assert.AreEqual('', TipoRegimeIbsCbsSimplesDescricao(trisNaoInformado));
  Assert.AreEqual('1 - Regime Simples (CRT=1 ou 2), IBS/CBS no regime regular',
    TipoRegimeIbsCbsSimplesDescricao(trisSnRegimeRegular));
  Assert.AreEqual('2 - Regime Normal (CRT=3), sem regime regular IBS/CBS, opção pendente CRT=1',
    TipoRegimeIbsCbsSimplesDescricao(trisPendenteCrt1));
  Assert.AreEqual('3 - Regime Normal (CRT=3), sem regime regular IBS/CBS, opção pendente CRT=2',
    TipoRegimeIbsCbsSimplesDescricao(trisPendenteCrt2));
  Assert.AreEqual('4 - Regime Normal (CRT=3), IBS/CBS no regime regular, opção pendente CRT=1 ou 2',
    TipoRegimeIbsCbsSimplesDescricao(trisPendenteRegimeRegular));
end;

procedure TTestRegimeSimplesTypes.DeveConverterRegimeDaEmpresaEmCrt(const ARegimeEmpresa: string;
  ACrt: Integer);
begin
  Assert.AreEqual(ACrt, CrtDoRegimeDaEmpresa(ARegimeEmpresa));
end;

procedure TTestRegimeSimplesTypes.DeveConverterRegimeDaEmpresaSemDiferenciarCaixaNemEspacosNasPontas;
begin
  Assert.AreEqual(1, CrtDoRegimeDaEmpresa(' Simples '));
  // EMPRESA.REGIME tem 20 posições e corta a descrição da opção de excesso do cadastro.
  Assert.AreEqual(2, CrtDoRegimeDaEmpresa('SIMPLES / EXCESSO : '));
  Assert.AreEqual(2, CrtDoRegimeDaEmpresa('simples / excesso'));
end;

procedure TTestRegimeSimplesTypes.DeveCriarResultadoHabilitadoComRegimeEVigencia;
var
  resultado: ResultadoRegimeSimples;
begin
  resultado := ResultadoRegimeSimples.CriarHabilitado(7, EncodeDate(2027, 3, 1), rasCbsNoDASIbsRegular,
    EncodeDate(2027, 1, 1), DateNullable.NullInstance(), trisPendenteCrt2);

  Assert.IsTrue(resultado.Habilitado);
  Assert.IsTrue(resultado.Situacao = srsHabilitado);
  Assert.AreEqual(7, resultado.EmpresaId);
  Assert.IsTrue(resultado.Regime = rasCbsNoDASIbsRegular);
  Assert.IsTrue(resultado.TpRegimeIbsCbs = trisPendenteCrt2);
  Assert.IsTrue(resultado.FimVigencia.IsNull);
  Assert.AreEqual('', resultado.Mensagem);
end;

procedure TTestRegimeSimplesTypes.DeveCriarResultadoDesligadoEErroSemHabilitar;
var
  desligado: ResultadoRegimeSimples;
  erro: ResultadoRegimeSimples;
begin
  desligado := ResultadoRegimeSimples.CriarDesligado(7, EncodeDate(2027, 3, 1), 'sem vigencia');
  erro := ResultadoRegimeSimples.CriarErro(7, EncodeDate(2027, 3, 1), 'vigencias conflitantes');

  Assert.IsFalse(desligado.Habilitado);
  Assert.IsTrue(desligado.Situacao = srsDesligado);
  Assert.IsTrue(desligado.Regime = rasNaoDefinido);
  Assert.IsTrue(desligado.TpRegimeIbsCbs = trisNaoInformado);
  Assert.AreEqual('sem vigencia', desligado.Mensagem);
  Assert.IsFalse(erro.Habilitado);
  Assert.IsTrue(erro.Situacao = srsErro);
  Assert.IsTrue(erro.TpRegimeIbsCbs = trisNaoInformado);
  Assert.AreEqual('vigencias conflitantes', erro.Mensagem);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestRegimeSimplesTypes);

end.
