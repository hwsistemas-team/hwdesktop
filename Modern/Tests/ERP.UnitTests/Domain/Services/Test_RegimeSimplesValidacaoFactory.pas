unit Test_RegimeSimplesValidacaoFactory;

interface

uses
  DUnitX.TestFramework,
  RegimeSimplesTypesUnit;

type
  [TestFixture]
  TTestRegimeSimplesValidacaoFactory = class
  private
    function MensagemDoCadastro(ACrt: Integer; ATp: TipoRegimeIbsCbsSimples;
      ARegime: RegimeApuracaoSimples): string;
  public
    [Test]
    procedure DeveAceitarSemCrtSomenteOsParesDaTabelaDaNt;

    [Test]
    procedure DeveAceitarComCrtSomenteOsTriosDaTabelaDaNt;

    [Test]
    procedure DeveDescreverIncoerenciaSemCrt;

    [Test]
    procedure DeveDescreverIncoerenciaComCrt;

    [Test]
    procedure DeveAplicarATabelaComCrtNoCadastro;

    [Test]
    procedure DeveRecusarTipoRegimeForaDoDominioNoCadastro;

    [Test]
    procedure DeveRecusarTipoRegimeForaDoDominioNasFuncoesDeCoerencia;
  end;

implementation

uses
  SysUtils,
  RegimeSimplesEtdUnit,
  ValidationEntityOutputUnit,
  RegimeSimplesValidacaoFactoryUnit,
  StubRegimesSimplesRepositoryUnit;

const
  // Cada par é tpRegimeIBSCBS e regimeRegularOuSN; cada trio começa pelo CRT. Zero é "não informado".
  PARES_DA_TABELA = '|0-1|0-2|1-3|2-1|3-2|4-3|';
  TRIOS_DA_TABELA = '|1-0-1|1-1-3|2-0-2|2-1-3|3-2-1|3-3-2|3-4-3|';
  MENSAGEM = 'Informe um tipo de regime do IBS/CBS válido (não informado ou de 1 a 4).';

{ TTestRegimeSimplesValidacaoFactory }

function TTestRegimeSimplesValidacaoFactory.MensagemDoCadastro(ACrt: Integer;
  ATp: TipoRegimeIbsCbsSimples; ARegime: RegimeApuracaoSimples): string;
var
  vigencia: RegimeSimplesEtd;
  resultado: ValidationEntityOutput;
begin
  vigencia := NovaVigenciaDeTeste('', 1, DataDeTeste(2027, 1, 1), SEM_FIM, ARegime, ATp);
  try
    resultado := RegimeSimplesValidacaoFactory.Build(vigencia, ACrt).Result();
  finally
    vigencia.Free;
  end;

  if resultado.IsValid() then
    Result := ''
  else
  begin
    Assert.AreEqual(1, Length(resultado.Validations));
    Result := resultado.Validations[0].Detail;
  end;
end;

procedure TTestRegimeSimplesValidacaoFactory.DeveAceitarSemCrtSomenteOsParesDaTabelaDaNt;
var
  tp: TipoRegimeIbsCbsSimples;
  regime: RegimeApuracaoSimples;
  par: string;
begin
  for tp := trisNaoInformado to trisPendenteRegimeRegular do
    for regime := rasNaoDefinido to rasAmbosRegulares do
    begin
      par := Format('%d-%d', [Ord(tp), Ord(regime)]);
      Assert.AreEqual(Pos('|' + par + '|', PARES_DA_TABELA) > 0,
        RegimeSimplesValidacaoFactory.IncoerenciaSemCrt(tp, regime) = '', par);
    end;
end;

procedure TTestRegimeSimplesValidacaoFactory.DeveAceitarComCrtSomenteOsTriosDaTabelaDaNt;
var
  crt: Integer;
  tp: TipoRegimeIbsCbsSimples;
  regime: RegimeApuracaoSimples;
  trio: string;
begin
  for crt := 0 to 5 do
    for tp := trisNaoInformado to trisPendenteRegimeRegular do
      for regime := rasNaoDefinido to rasAmbosRegulares do
      begin
        trio := Format('%d-%d-%d', [crt, Ord(tp), Ord(regime)]);
        Assert.AreEqual(Pos('|' + trio + '|', TRIOS_DA_TABELA) > 0,
          RegimeSimplesValidacaoFactory.IncoerenciaComCrt(crt, tp, regime) = '', trio);
      end;
end;

procedure TTestRegimeSimplesValidacaoFactory.DeveDescreverIncoerenciaSemCrt;
begin
  Assert.AreEqual('Com tpRegimeIBSCBS não informado, o regimeRegularOuSN deve ser ' +
    '"1 - IBS/CBS no DAS" ou "2 - IBS regular e CBS no DAS".',
    RegimeSimplesValidacaoFactory.IncoerenciaSemCrt(trisNaoInformado, rasAmbosRegulares));
  Assert.AreEqual('Com tpRegimeIBSCBS 3, o regimeRegularOuSN deve ser "2 - IBS regular e CBS no DAS".',
    RegimeSimplesValidacaoFactory.IncoerenciaSemCrt(trisPendenteCrt2, rasIbsCbsNoDAS));
end;

procedure TTestRegimeSimplesValidacaoFactory.DeveDescreverIncoerenciaComCrt;
begin
  Assert.AreEqual('Para o CRT 1, o tpRegimeIBSCBS deve ser não informado ou 1.',
    RegimeSimplesValidacaoFactory.IncoerenciaComCrt(1, trisPendenteCrt1, rasIbsCbsNoDAS));
  Assert.AreEqual('Para o CRT 2 com tpRegimeIBSCBS não informado, o regimeRegularOuSN deve ser ' +
    '"2 - IBS regular e CBS no DAS".',
    RegimeSimplesValidacaoFactory.IncoerenciaComCrt(2, trisNaoInformado, rasIbsCbsNoDAS));
  Assert.AreEqual('Para o CRT 3, o tpRegimeIBSCBS deve ser 2, 3 ou 4.',
    RegimeSimplesValidacaoFactory.IncoerenciaComCrt(3, trisNaoInformado, rasIbsCbsNoDAS));
  Assert.AreEqual('O CRT 4 não admite regime IBS/CBS do Simples Nacional cadastrado.',
    RegimeSimplesValidacaoFactory.IncoerenciaComCrt(4, trisSnRegimeRegular, rasAmbosRegulares));
end;

procedure TTestRegimeSimplesValidacaoFactory.DeveAplicarATabelaComCrtNoCadastro;
begin
  Assert.AreEqual('', MensagemDoCadastro(2, trisNaoInformado, rasCbsNoDASIbsRegular));
  Assert.AreEqual('', MensagemDoCadastro(3, trisPendenteCrt2, rasCbsNoDASIbsRegular));
  Assert.AreEqual('Para o CRT 3 com tpRegimeIBSCBS 3, o regimeRegularOuSN deve ser ' +
    '"2 - IBS regular e CBS no DAS".',
    MensagemDoCadastro(3, trisPendenteCrt2, rasIbsCbsNoDAS));
  Assert.AreEqual('Informe o regime de apuração do IBS/CBS no Simples Nacional.',
    MensagemDoCadastro(1, trisNaoInformado, rasNaoDefinido));
end;

procedure TTestRegimeSimplesValidacaoFactory.DeveRecusarTipoRegimeForaDoDominioNoCadastro;
begin
  Assert.AreEqual(MENSAGEM, MensagemDoCadastro(1, TipoRegimeIbsCbsSimples(5), rasIbsCbsNoDAS));
  Assert.AreEqual(MENSAGEM, MensagemDoCadastro(1, TipoRegimeIbsCbsSimples(-1), rasIbsCbsNoDAS));
end;

procedure TTestRegimeSimplesValidacaoFactory.DeveRecusarTipoRegimeForaDoDominioNasFuncoesDeCoerencia;

  procedure Verificar(ATp: TipoRegimeIbsCbsSimples);
  begin
    Assert.AreEqual(MENSAGEM, RegimeSimplesValidacaoFactory.IncoerenciaSemCrt(ATp, rasIbsCbsNoDAS));
    Assert.AreEqual(MENSAGEM, RegimeSimplesValidacaoFactory.IncoerenciaComCrt(1, ATp, rasIbsCbsNoDAS));
    Assert.AreEqual(MENSAGEM, RegimeSimplesValidacaoFactory.IncoerenciaComCrt(3, ATp, rasIbsCbsNoDAS));
  end;

begin
  Verificar(TipoRegimeIbsCbsSimples(5));
  Verificar(TipoRegimeIbsCbsSimples(-1));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestRegimeSimplesValidacaoFactory);

end.
