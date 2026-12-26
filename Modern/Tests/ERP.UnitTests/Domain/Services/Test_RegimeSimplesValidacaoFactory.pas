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
    procedure DeveAceitarSomenteOsParesDaMatrizInterna;

    [Test]
    procedure DeveAceitarSomenteOsTiposQueANtAdmiteParaCadaCrt;

    [Test]
    procedure DeveAplicarNoCadastroARegraDaNtEDepoisAMatrizInterna;

    [Test]
    procedure DeveAceitarNoCadastroRegimeRegularOuSn2ComTipo1ParaCrt1E2;

    [Test]
    procedure DeveRecusarNoCadastroPelaRegraDaNtAntesDaMatrizInterna;

    [Test]
    procedure DeveRecusarNoCadastroRegimeRegularOuSn2SemTipoInformado;

    [Test]
    procedure DeveExigirRegimeRegularOuSnNoCadastro;

    [Test]
    procedure DeveRecusarTipoRegimeForaDoDominioNoCadastro;

    [Test]
    procedure DeveRecusarTipoRegimeForaDoDominioNasFuncoesDeCoerencia;

    [Test]
    procedure DeveExigirInicioEmJaneiroOuJulhoEFimEmJunhoOuDezembro;
  end;

implementation

uses
  SysUtils,
  RegimeSimplesEtdUnit,
  ValidationEntityOutputUnit,
  RegimeSimplesValidacaoFactoryUnit,
  StubRegimesSimplesRepositoryUnit;

const
  // Cada par é tpRegimeIBSCBS e regimeRegularOuSN; zero é "não informado".
  PARES_DA_MATRIZ = '|0-1|1-2|1-3|2-1|3-1|4-2|4-3|';
  MENSAGENS_DA_MATRIZ: array[TipoRegimeIbsCbsSimples] of string = (
    'Com o tipo de regime IBS/CBS (NF-e / NFC-e) não informado, o regime IBS/CBS (NFS-e) deve ser "1 - IBS/CBS no DAS".',
    'Com o tipo de regime IBS/CBS (NF-e / NFC-e) 1, o regime IBS/CBS (NFS-e) deve ser "2 - IBS regular e CBS no DAS" ou ' +
      '"3 - IBS/CBS no regime regular".',
    'Com o tipo de regime IBS/CBS (NF-e / NFC-e) 2, o regime IBS/CBS (NFS-e) deve ser "1 - IBS/CBS no DAS".',
    'Com o tipo de regime IBS/CBS (NF-e / NFC-e) 3, o regime IBS/CBS (NFS-e) deve ser "1 - IBS/CBS no DAS".',
    'Com o tipo de regime IBS/CBS (NF-e / NFC-e) 4, o regime IBS/CBS (NFS-e) deve ser "2 - IBS regular e CBS no DAS" ou ' +
      '"3 - IBS/CBS no regime regular".'
  );
  // Cada par é CRT e tpRegimeIBSCBS.
  TIPOS_DA_NT = '|1-0|1-1|2-0|2-1|3-2|3-3|3-4|';
  MENSAGENS_DA_NT: array[0..5] of string = (
    'O CRT 0 não admite regime IBS/CBS do Simples Nacional cadastrado.',
    'Para o CRT 1, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser não informado ou 1.',
    'Para o CRT 2, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser não informado ou 1.',
    'Para o CRT 3, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser 2, 3 ou 4.',
    'O CRT 4 não admite regime IBS/CBS do Simples Nacional cadastrado.',
    'O CRT 5 não admite regime IBS/CBS do Simples Nacional cadastrado.'
  );
  MENSAGEM = 'Informe um tipo de regime IBS/CBS (NF-e / NFC-e) válido (não informado ou de 1 a 4).';

function MensagemDaMatriz(ATp: TipoRegimeIbsCbsSimples; ARegime: RegimeApuracaoSimples): string;
begin
  if Pos(Format('|%d-%d|', [Ord(ATp), Ord(ARegime)]), PARES_DA_MATRIZ) > 0 then
    Result := ''
  else
    Result := MENSAGENS_DA_MATRIZ[ATp];
end;

function MensagemDaNt(ACrt: Integer; ATp: TipoRegimeIbsCbsSimples): string;
begin
  if Pos(Format('|%d-%d|', [ACrt, Ord(ATp)]), TIPOS_DA_NT) > 0 then
    Result := ''
  else
    Result := MENSAGENS_DA_NT[ACrt];
end;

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

procedure TTestRegimeSimplesValidacaoFactory.DeveAceitarSomenteOsParesDaMatrizInterna;
var
  tp: TipoRegimeIbsCbsSimples;
  regime: RegimeApuracaoSimples;
begin
  for tp := trisNaoInformado to trisPendenteRegimeRegular do
    for regime := rasNaoDefinido to rasAmbosRegulares do
      Assert.AreEqual(MensagemDaMatriz(tp, regime),
        RegimeSimplesValidacaoFactory.IncoerenciaRegimeComTp(tp, regime),
        Format('tpRegimeIBSCBS %d com regimeRegularOuSN %d', [Ord(tp), Ord(regime)]));
end;

procedure TTestRegimeSimplesValidacaoFactory.DeveAceitarSomenteOsTiposQueANtAdmiteParaCadaCrt;
var
  crt: Integer;
  tp: TipoRegimeIbsCbsSimples;
begin
  for crt := 0 to 5 do
    for tp := trisNaoInformado to trisPendenteRegimeRegular do
      Assert.AreEqual(MensagemDaNt(crt, tp),
        RegimeSimplesValidacaoFactory.IncoerenciaTpComCrt(crt, tp),
        Format('CRT %d com tpRegimeIBSCBS %d', [crt, Ord(tp)]));
end;

procedure TTestRegimeSimplesValidacaoFactory.DeveAplicarNoCadastroARegraDaNtEDepoisAMatrizInterna;
var
  crt: Integer;
  tp: TipoRegimeIbsCbsSimples;
  regime: RegimeApuracaoSimples;
  esperada: string;
begin
  for crt := 1 to 3 do
    for tp := trisNaoInformado to trisPendenteRegimeRegular do
      for regime := rasIbsCbsNoDAS to rasAmbosRegulares do
      begin
        esperada := MensagemDaNt(crt, tp);

        if esperada = '' then
          esperada := MensagemDaMatriz(tp, regime);

        Assert.AreEqual(esperada, MensagemDoCadastro(crt, tp, regime),
          Format('CRT %d, tpRegimeIBSCBS %d e regimeRegularOuSN %d', [crt, Ord(tp), Ord(regime)]));
      end;
end;

procedure TTestRegimeSimplesValidacaoFactory.DeveAceitarNoCadastroRegimeRegularOuSn2ComTipo1ParaCrt1E2;
begin
  Assert.AreEqual('', MensagemDoCadastro(1, trisSnRegimeRegular, rasCbsNoDASIbsRegular));
  Assert.AreEqual('', MensagemDoCadastro(2, trisSnRegimeRegular, rasCbsNoDASIbsRegular));
end;

procedure TTestRegimeSimplesValidacaoFactory.DeveRecusarNoCadastroPelaRegraDaNtAntesDaMatrizInterna;
begin
  // O par 1-2 é coerente na matriz: só a regra da NT o recusa para o CRT 3.
  Assert.AreEqual('Para o CRT 3, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser 2, 3 ou 4.',
    MensagemDoCadastro(3, trisSnRegimeRegular, rasCbsNoDASIbsRegular));
  // Os pares 0-2 e 2-2 violam as duas regras.
  Assert.AreEqual('Para o CRT 3, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser 2, 3 ou 4.',
    MensagemDoCadastro(3, trisNaoInformado, rasCbsNoDASIbsRegular));
  Assert.AreEqual('Para o CRT 1, o tipo de regime IBS/CBS (NF-e / NFC-e) deve ser não informado ou 1.',
    MensagemDoCadastro(1, trisPendenteCrt1, rasCbsNoDASIbsRegular));
end;

procedure TTestRegimeSimplesValidacaoFactory.DeveRecusarNoCadastroRegimeRegularOuSn2SemTipoInformado;
const
  RECUSA = 'Com o tipo de regime IBS/CBS (NF-e / NFC-e) não informado, o regime IBS/CBS (NFS-e) deve ser "1 - IBS/CBS no DAS".';
begin
  Assert.AreEqual(RECUSA, MensagemDoCadastro(1, trisNaoInformado, rasCbsNoDASIbsRegular));
  Assert.AreEqual(RECUSA, MensagemDoCadastro(2, trisNaoInformado, rasCbsNoDASIbsRegular));
end;

procedure TTestRegimeSimplesValidacaoFactory.DeveExigirRegimeRegularOuSnNoCadastro;
begin
  Assert.AreEqual('Informe o regime IBS/CBS (NFS-e) no Simples Nacional.',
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
    Assert.AreEqual(MENSAGEM, RegimeSimplesValidacaoFactory.IncoerenciaRegimeComTp(ATp, rasIbsCbsNoDAS));
    Assert.AreEqual(MENSAGEM, RegimeSimplesValidacaoFactory.IncoerenciaTpComCrt(1, ATp));
    Assert.AreEqual(MENSAGEM, RegimeSimplesValidacaoFactory.IncoerenciaTpComCrt(3, ATp));
  end;

begin
  Verificar(TipoRegimeIbsCbsSimples(5));
  Verificar(TipoRegimeIbsCbsSimples(-1));
end;

procedure TTestRegimeSimplesValidacaoFactory.DeveExigirInicioEmJaneiroOuJulhoEFimEmJunhoOuDezembro;
var
  vigencia: RegimeSimplesEtd;
  resultado: ValidationEntityOutput;
begin
  vigencia := NovaVigenciaDeTeste('', 1, DataDeTeste(2027, 2, 1), SEM_FIM, rasIbsCbsNoDAS, trisNaoInformado);
  try
    resultado := RegimeSimplesValidacaoFactory.Build(vigencia, 1).Result();
    Assert.IsFalse(resultado.IsValid());
    Assert.AreEqual('InicioVigencia', resultado.Validations[0].FieldName);
    Assert.AreEqual('O início da vigência deve ser 01/01 ou 01/07.', resultado.Validations[0].Detail);
  finally
    vigencia.Free;
  end;

  vigencia := NovaVigenciaDeTeste('V1', 1, DataDeTeste(2027, 1, 1), DataDeTeste(2027, 3, 31),
    rasIbsCbsNoDAS, trisNaoInformado);
  try
    resultado := RegimeSimplesValidacaoFactory.Build(vigencia, 1).Result();
    Assert.IsFalse(resultado.IsValid());
    Assert.AreEqual('FimVigencia', resultado.Validations[0].FieldName);
    Assert.AreEqual('O fim da vigência deve ser 30/06 ou 31/12.', resultado.Validations[0].Detail);
  finally
    vigencia.Free;
  end;

  vigencia := NovaVigenciaDeTeste('V1', 1, DataDeTeste(2027, 7, 1), DataDeTeste(2027, 12, 31),
    rasIbsCbsNoDAS, trisNaoInformado);
  try
    resultado := RegimeSimplesValidacaoFactory.Build(vigencia, 1).Result();
    Assert.IsTrue(resultado.IsValid());
  finally
    vigencia.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestRegimeSimplesValidacaoFactory);

end.
