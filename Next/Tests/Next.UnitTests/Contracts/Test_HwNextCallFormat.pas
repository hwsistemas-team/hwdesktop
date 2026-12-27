unit Test_HwNextCallFormat;

interface

uses
  System.SysUtils,
  System.Math,
  DUnitX.TestFramework,
  HwNextCallApi,
  HwNextCallFormat;

type
  [TestFixture]
  TTestHwNextCallFormat = class
  private
    function CodificarData(const AValor: TDateTime): WideString;
    function DecodificarData(const AWire: WideString): TDateTime;
    procedure VerificarEscritaData(const AValor: TDateTime; const ATexto: string);
  public
    [Test]
    procedure DeveFazerRoundTripDosTipos;

    [Test]
    procedure DevePreservarInt64AcimaDe2_53;

    [Test]
    procedure DevePreservarMaxInt64EMinInt64;

    [Test]
    procedure DeveFormatarDoubleComPontoIndependenteDeLocale;

    [Test]
    procedure DevePreservarZeroNegativoESubnormal;

    [Test]
    procedure DevePreservarVetoresDeData;

    [Test]
    procedure DeveLerSinalDeFracaoNaEpocaComoPositivo;

    [Test]
    procedure DeveRecusarDataInvalida;

    [Test]
    procedure DevePreservarTextoComPontuacaoEQuebrasDeLinha;

    [Test]
    procedure DevePreservarUnicodeForaDeLatin1;

    [Test]
    procedure DevePreservarCaractereForaDoBmp;

    [Test]
    procedure DeveAceitarChavesReservadasNosParametros;

    [Test]
    procedure DeveRecusarLixoFinalNosParametros;

    [Test]
    procedure DeveRecusarChaveDuplicada;

    [Test]
    procedure DeveRecusarChaveAusente;

    [Test]
    procedure DeveRecusarTipoIncompativel;

    [Test]
    procedure DeveRecusarFormaDeRespostaIncompativel;

    [Test]
    procedure DeveRecusarCabecalhoInvalido;

    [Test]
    procedure DeveRecusarComprimentoIncompativel;

    [Test]
    procedure DeveRecusarValorAcimaDoLimite;

    [Test]
    procedure DeveRecusarEnvelopeAcimaDoLimite;

    [Test]
    procedure DeveRecusarDoubleNaoFinito;

    [Test]
    procedure DeveRecusarDoubleNaoCanonico;

    [Test]
    procedure DeveIgnorarSeparadorDecimalGlobal;

    [Test]
    procedure DeveManterParametrosVazios;

    [Test]
    procedure DevePreservarRespostaSemValor;

    [Test]
    procedure DevePreservarRespostaEscalar;

    [Test]
    procedure DevePreservarRespostaPorPares;

    [Test]
    procedure DevePreservarParAdicionadoAposSetParams;

    [Test]
    procedure DeveRecusarMisturaDeEscalarEPares;

    [Test]
    procedure DeveRecusarChaveReservadaNaResposta;

    [Test]
    procedure DeveRecusarConteudoExtraNaResposta;

    [Test]
    procedure DeveMontarEnvelopeDeFalha;

    [Test]
    procedure DeveValidarBuffer;

    [Test]
    procedure DeveAlocarELiberarBuffer;
  end;

implementation

function TTestHwNextCallFormat.CodificarData(const AValor: TDateTime): WideString;
var
  Params: INextCallParams;
begin
  Params := NewNextCallParams;
  Params.AddAsDateTime('data', AValor);
  Result := NextCallEncodeParams(Params);
end;

function TTestHwNextCallFormat.DecodificarData(
  const AWire: WideString): TDateTime;
var
  Params: INextCallParams;
begin
  Params := NextCallDecodeParams(AWire);
  Result := Params.AsDateTime('data');
end;

procedure TTestHwNextCallFormat.VerificarEscritaData(const AValor: TDateTime;
  const ATexto: string);
var
  Wire: WideString;
begin
  Wire := CodificarData(AValor);
  Assert.IsTrue(Pos(ATexto, string(Wire)) > 0);
end;

procedure TTestHwNextCallFormat.DeveFazerRoundTripDosTipos;
var
  Params: INextCallParams;
  Decodificados: INextCallParams;
  Wire: WideString;
  ValorData: TDateTime;
begin
  ValorData := EncodeDate(2026, 11, 28) + EncodeTime(13, 45, 12, 345);
  Params := NewNextCallParams;
  Params.AddAsText('texto', 'abc');
  Params.AddAsInteger('inteiro', -42);
  Params.AddAsFloat('fracao', 0.125);
  Params.AddAsDateTime('data', ValorData);
  Wire := NextCallEncodeParams(Params);

  Decodificados := NextCallDecodeParams(Wire);
  Assert.IsTrue(Decodificados.HasKey('texto'));
  Assert.IsTrue(Decodificados.AsString('texto') = 'abc');
  Assert.IsTrue(Decodificados.AsInteger('inteiro') = -42);
  Assert.IsTrue(Decodificados.AsFloat('fracao') = 0.125);
  Assert.IsTrue(Decodificados.AsDateTime('data') = ValorData);
end;

procedure TTestHwNextCallFormat.DevePreservarInt64AcimaDe2_53;
const
  Valor: Int64 = 9007199254740993;
var
  Params: INextCallParams;
  Decodificados: INextCallParams;
  Wire: WideString;
begin
  Params := NewNextCallParams;
  Params.AddAsInteger('int64.alto', Valor);
  Wire := NextCallEncodeParams(Params);
  Assert.IsTrue(Pos('9007199254740993', string(Wire)) > 0);

  Decodificados := NextCallDecodeParams(Wire);
  Assert.IsTrue(Decodificados.AsInteger('int64.alto') = Valor);
end;

procedure TTestHwNextCallFormat.DevePreservarMaxInt64EMinInt64;
const
  ValorMaximo: Int64 = High(Int64);
  ValorMinimo: Int64 = Low(Int64);
var
  Params: INextCallParams;
  Decodificados: INextCallParams;
begin
  Params := NewNextCallParams;
  Params.AddAsInteger('maximo', ValorMaximo);
  Params.AddAsInteger('minimo', ValorMinimo);

  Decodificados := NextCallDecodeParams(NextCallEncodeParams(Params));
  Assert.IsTrue(Decodificados.AsInteger('maximo') = ValorMaximo);
  Assert.IsTrue(Decodificados.AsInteger('minimo') = ValorMinimo);
end;

procedure TTestHwNextCallFormat.DeveFormatarDoubleComPontoIndependenteDeLocale;
const
  Valor: Double = 1.2345678901234567;
  Extremo: Double = 1E-300;
var
  Params: INextCallParams;
  Decodificados: INextCallParams;
  Wire: WideString;
begin
  Params := NewNextCallParams;
  Params.AddAsFloat('double', Valor);
  Params.AddAsFloat('negativo', -1.5);
  Params.AddAsFloat('extremo', Extremo);
  Wire := NextCallEncodeParams(Params);
  Assert.IsTrue(Pos('1.2345678901234567', string(Wire)) > 0);
  Assert.IsFalse(Pos(',', string(Wire)) > 0);

  Decodificados := NextCallDecodeParams(Wire);
  Assert.IsTrue(Decodificados.AsFloat('double') = Valor);
  Assert.IsTrue(Decodificados.AsFloat('negativo') = -1.5);
  Assert.IsTrue(Decodificados.AsFloat('extremo') = Extremo);
end;

procedure TTestHwNextCallFormat.DevePreservarZeroNegativoESubnormal;
const
  Subnormal: Double = 4.9406564584124654E-324;
var
  Params: INextCallParams;
  Decodificados: INextCallParams;
  WireInicial, WireFinal: WideString;
  ZeroNegativo: Double;
begin
  ZeroNegativo := 0.0;
  ZeroNegativo := -ZeroNegativo;
  Params := NewNextCallParams;
  Params.AddAsFloat('zero', ZeroNegativo);
  Params.AddAsFloat('subnormal', Subnormal);
  WireInicial := NextCallEncodeParams(Params);

  Decodificados := NextCallDecodeParams(WireInicial);
  Assert.IsTrue(Decodificados.AsFloat('zero') = ZeroNegativo);
  Assert.IsTrue(Decodificados.AsFloat('subnormal') = Subnormal);
  WireFinal := NextCallEncodeParams(Decodificados);
  Assert.IsTrue(WireInicial = WireFinal);
end;

procedure TTestHwNextCallFormat.DevePreservarVetoresDeData;
const
  UmQuarto: TDateTime = 0.25;
var
  ValorMaximo: TDateTime;
begin
  ValorMaximo := EncodeDate(9999, 12, 31) + EncodeTime(23, 59, 59, 999);
  VerificarEscritaData(-1.25, '1899-12-29 06:00:00.000');
  VerificarEscritaData(-1.0, '1899-12-29 00:00:00.000');
  VerificarEscritaData(0, '1899-12-30 00:00:00.000');
  VerificarEscritaData(1.25, '1899-12-31 06:00:00.000');
  VerificarEscritaData(0.25, '1899-12-30 06:00:00.000');
  VerificarEscritaData(-0.25, '1899-12-30 06:00:00.000');
  VerificarEscritaData(-1.999999999, '1899-12-30 00:00:00.000');
  VerificarEscritaData(-693593.0, '0001-01-01 00:00:00.000');
  VerificarEscritaData(EncodeDate(2000, 2, 29), '2000-02-29 00:00:00.000');
  VerificarEscritaData(ValorMaximo, '9999-12-31 23:59:59.999');

  Assert.IsTrue(DecodificarData(CodificarData(-1.25)) = -1.25);
  Assert.IsTrue(DecodificarData(CodificarData(-1.0)) = -1.0);
  Assert.IsTrue(DecodificarData(CodificarData(0)) = 0);
  Assert.IsTrue(DecodificarData(CodificarData(1.25)) = 1.25);
  Assert.IsTrue(DecodificarData(CodificarData(0.25)) = UmQuarto);
  Assert.IsTrue(DecodificarData(CodificarData(-0.25)) = UmQuarto);
  Assert.IsTrue(DecodificarData(CodificarData(-1.999999999)) = 0);
  Assert.IsTrue(DecodificarData(CodificarData(-693593.0)) = -693593.0);
  Assert.IsTrue(DecodificarData(CodificarData(EncodeDate(2000, 2, 29))) =
    EncodeDate(2000, 2, 29));
  Assert.IsTrue(DecodificarData(CodificarData(ValorMaximo)) = ValorMaximo);
end;

procedure TTestHwNextCallFormat.DeveLerSinalDeFracaoNaEpocaComoPositivo;
const
  UmQuarto: TDateTime = 0.25;
var
  WireNegativo, WirePositivo: WideString;
begin
  WireNegativo := CodificarData(-0.25);
  WirePositivo := CodificarData(0.25);
  Assert.IsTrue(WireNegativo = WirePositivo);
  Assert.IsTrue(Pos('1899-12-30 06:00:00.000', string(WireNegativo)) > 0);
  Assert.IsTrue(DecodificarData(WireNegativo) = UmQuarto);
end;

procedure TTestHwNextCallFormat.DeveRecusarDataInvalida;
begin
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;data:D:23:2026-02-30 10:00:00.000;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;data:D:23:0000-01-01 00:00:00.000;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;data:D:23:0001-01-01 00:00:00.001;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;data:D:23:2026-11-28 24:00:00.000;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;data:D:22:2026-11-28 13:45:12.34;');
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DevePreservarTextoComPontuacaoEQuebrasDeLinha;
var
  Params: INextCallParams;
  Decodificados: INextCallParams;
  Wire: WideString;
  Texto: WideString;
begin
  Texto := 'Ação ' + StringOfChar('A', 2000) + ',beta=1;"eco"=2;'#13#10 +
    StringOfChar('Z', 2000) + 'fim';
  Params := NewNextCallParams;
  Params.AddAsText('texto.longo', Texto);
  Wire := NextCallEncodeParams(Params);

  Decodificados := NextCallDecodeParams(Wire);
  Assert.IsTrue(Decodificados.AsString('texto.longo') = Texto);
  Assert.AreEqual(Length(Texto), Length(Decodificados.AsString('texto.longo')));
end;

procedure TTestHwNextCallFormat.DevePreservarUnicodeForaDeLatin1;
var
  Params: INextCallParams;
  Decodificados: INextCallParams;
  Wire: WideString;
  Texto: WideString;
begin
  Texto := 'Ação ' + WideChar($2713) + ' fim';
  Params := NewNextCallParams;
  Params.AddAsText('unicode', Texto);
  Wire := NextCallEncodeParams(Params);
  Assert.IsTrue(Pos('unicode:S:10:', string(Wire)) > 0);

  Decodificados := NextCallDecodeParams(Wire);
  Assert.IsTrue(Decodificados.AsString('unicode') = Texto);
end;

procedure TTestHwNextCallFormat.DevePreservarCaractereForaDoBmp;
var
  Params: INextCallParams;
  Decodificados: INextCallParams;
  Wire: WideString;
  Texto: WideString;
begin
  SetLength(Texto, 2);
  Texto[1] := WideChar($D83D);
  Texto[2] := WideChar($DE00);
  Params := NewNextCallParams;
  Params.AddAsText('fora.bmp', Texto);
  Wire := NextCallEncodeParams(Params);
  Assert.IsTrue(Pos('fora.bmp:S:2:', string(Wire)) > 0);

  Decodificados := NextCallDecodeParams(Wire);
  Assert.IsTrue(Decodificados.AsString('fora.bmp') = Texto);
end;

procedure TTestHwNextCallFormat.DeveAceitarChavesReservadasNosParametros;
var
  Params: INextCallParams;
  Decodificados: INextCallParams;
begin
  Params := NewNextCallParams;
  Params.AddAsText('ok', '1');
  Params.AddAsText('error', '');
  Params.AddAsText('shape', 'none');
  Params.AddAsInteger('value', 7);

  Decodificados := NextCallDecodeParams(NextCallEncodeParams(Params));
  Assert.IsTrue(Decodificados.AsString('ok') = '1');
  Assert.IsTrue(Decodificados.AsString('error') = '');
  Assert.IsTrue(Decodificados.AsString('shape') = 'none');
  Assert.IsTrue(Decodificados.AsInteger('value') = 7);
end;

procedure TTestHwNextCallFormat.DeveRecusarLixoFinalNosParametros;
begin
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;x:S:1:1;lixo');
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveRecusarChaveDuplicada;
var
  Params: INextCallParams;
begin
  Params := NewNextCallParams;
  Params.AddAsText('chave', 'um');
  Assert.WillRaise(
    procedure
    begin
      Params.AddAsText('chave', 'dois');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;x:S:1:1;x:S:1:2;');
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveRecusarChaveAusente;
var
  Params: INextCallParams;
  Resposta: INextCallResponse;
begin
  Params := NewNextCallParams;
  Params.AddAsText('presente', 'valor');
  Assert.WillRaise(
    procedure
    begin
      Params.AsString('ausente');
    end,
    ENextCallFormatError
  );

  Resposta := NewNextCallResponse;
  Resposta.AddAsText('presente', 'valor');
  Assert.WillRaise(
    procedure
    begin
      Resposta.AsString('ausente');
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveRecusarTipoIncompativel;
var
  Params: INextCallParams;
  Resposta: INextCallResponse;
begin
  Params := NewNextCallParams;
  Params.AddAsText('texto', 'valor');
  Assert.WillRaise(
    procedure
    begin
      Params.AsInteger('texto');
    end,
    ENextCallFormatError
  );

  Resposta := NewNextCallResponse;
  Resposta.SetScalarAsText('valor');
  Assert.WillRaise(
    procedure
    begin
      Resposta.AsInteger;
    end,
    ENextCallFormatError
  );

  Resposta := NewNextCallResponse;
  Resposta.AddAsText('texto', 'valor');
  Assert.WillRaise(
    procedure
    begin
      Resposta.AsInteger('texto');
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveRecusarFormaDeRespostaIncompativel;
var
  Resposta: INextCallResponse;
begin
  Resposta := NewNextCallResponse;
  Resposta.SetScalarAsText('valor');
  Assert.WillRaise(
    procedure
    begin
      Resposta.AsString('chave');
    end,
    ENextCallFormatError
  );

  Resposta := NewNextCallResponse;
  Resposta.AddAsText('chave', 'valor');
  Assert.WillRaise(
    procedure
    begin
      Resposta.AsString;
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveRecusarCabecalhoInvalido;
begin
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTREPLY/1;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeResponse('HWNEXTCALL/1;');
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveRecusarComprimentoIncompativel;
begin
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;texto:S:10:abc;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;texto:S:3:abc');
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveRecusarValorAcimaDoLimite;
var
  Params: INextCallParams;
  Resposta: INextCallResponse;
begin
  Params := NewNextCallParams;
  Assert.WillRaise(
    procedure
    begin
      Params.AddAsText('x',
        WideString(StringOfChar('a', HW_NEXT_CALL_MAX_VALUE_CHARS + 1)));
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;x:S:' +
        IntToStr(HW_NEXT_CALL_MAX_VALUE_CHARS + 1) + ':;');
    end,
    ENextCallFormatError
  );

  Resposta := NewNextCallResponse(False);
  Resposta.Fail(
    WideString(StringOfChar('e', HW_NEXT_CALL_MAX_VALUE_CHARS + 1)));
  Assert.WillRaise(
    procedure
    begin
      NextCallEncodeResponse(Resposta);
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveRecusarEnvelopeAcimaDoLimite;
var
  Payload: WideString;
begin
  SetLength(Payload, HW_NEXT_CALL_MAX_PAYLOAD_CHARS + 1);
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams(Payload);
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveRecusarDoubleNaoFinito;
var
  Params: INextCallParams;
  Resposta: INextCallResponse;
begin
  Params := NewNextCallParams;
  Params.AddAsFloat('x', NaN);
  Assert.WillRaise(
    procedure
    begin
      NextCallEncodeParams(Params);
    end,
    ENextCallFormatError
  );

  Params := NewNextCallParams;
  Params.AddAsFloat('x', Infinity);
  Assert.WillRaise(
    procedure
    begin
      NextCallEncodeParams(Params);
    end,
    ENextCallFormatError
  );

  Params := NewNextCallParams;
  Params.AddAsFloat('x', NegInfinity);
  Assert.WillRaise(
    procedure
    begin
      NextCallEncodeParams(Params);
    end,
    ENextCallFormatError
  );

  Resposta := NewNextCallResponse;
  Resposta.SetScalarAsFloat(Infinity);
  Assert.WillRaise(
    procedure
    begin
      NextCallEncodeResponse(Resposta);
    end,
    ENextCallFormatError
  );

  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;x:F:3:NAN;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;x:F:3:INF;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;x:F:4:-INF;');
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveRecusarDoubleNaoCanonico;
begin
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;x:F:4: 1.5;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;x:F:4:+1.5;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;x:F:3:1e5;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;x:F:6:1E+005;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;x:F:3:1.0;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;x:F:2:01;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeParams('HWNEXTCALL/1;x:F:5:1E400;');
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveIgnorarSeparadorDecimalGlobal;
const
  Valor: Double = 1.2345678901234567;
var
  Params: INextCallParams;
  Decodificados: INextCallParams;
  Wire: WideString;
  SeparadorOriginal: Char;
begin
  SeparadorOriginal := FormatSettings.DecimalSeparator;
  try
    FormatSettings.DecimalSeparator := ';';
    Params := NewNextCallParams;
    Params.AddAsFloat('double', Valor);
    Wire := NextCallEncodeParams(Params);
    Assert.IsTrue(Pos('double:F:18:1.2345678901234567;', string(Wire)) > 0);
    Decodificados := NextCallDecodeParams(Wire);
    Assert.IsTrue(Decodificados.AsFloat('double') = Valor);
  finally
    FormatSettings.DecimalSeparator := SeparadorOriginal;
  end;
end;

procedure TTestHwNextCallFormat.DeveManterParametrosVazios;
var
  Params: INextCallParams;
  Decodificados: INextCallParams;
  Wire: WideString;
begin
  Params := NewNextCallParams;
  Wire := NextCallEncodeParams(Params);
  Assert.IsTrue(Wire = 'HWNEXTCALL/1;');

  Decodificados := NextCallDecodeParams(Wire);
  Assert.IsFalse(Decodificados.HasKey('qualquer'));
end;

procedure TTestHwNextCallFormat.DevePreservarRespostaSemValor;
var
  Resposta: INextCallResponse;
  Decodificada: INextCallResponse;
  Wire: WideString;
begin
  Resposta := NewNextCallResponse(False);
  Resposta.Fail('Falha');
  Wire := NextCallEncodeResponse(Resposta);

  Decodificada := NextCallDecodeResponse(Wire);
  Assert.IsTrue(Decodificada.Kind = ncrNone);
  Assert.IsFalse(Decodificada.Success);
  Assert.IsTrue(Decodificada.Error = 'Falha');
  Assert.WillRaise(
    procedure
    begin
      Decodificada.AsString;
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DevePreservarRespostaEscalar;
const
  Valor: Int64 = 9007199254740993;
var
  Resposta: INextCallResponse;
  Decodificada: INextCallResponse;
begin
  Resposta := NewNextCallResponse;
  Resposta.SetScalarAsInteger(Valor);

  Decodificada := NextCallDecodeResponse(NextCallEncodeResponse(Resposta));
  Assert.IsTrue(Decodificada.Kind = ncrScalar);
  Assert.IsTrue(Decodificada.Success);
  Assert.IsTrue(Decodificada.AsInteger = Valor);
end;

procedure TTestHwNextCallFormat.DevePreservarRespostaPorPares;
const
  Valor: Int64 = 9007199254740993;
var
  Resposta: INextCallResponse;
  Decodificada: INextCallResponse;
  Wire: WideString;
  Texto: WideString;
begin
  Texto := 'alfa,beta=1;"eco"=2;'#13#10'fim';
  Resposta := NewNextCallResponse;
  Resposta.AddAsText('texto.longo', Texto);
  Resposta.AddAsInteger('int64.alto', Valor);
  Wire := NextCallEncodeResponse(Resposta);

  Decodificada := NextCallDecodeResponse(Wire);
  Assert.IsTrue(Decodificada.Kind = ncrPairs);
  Assert.IsTrue(Decodificada.AsString('texto.longo') = Texto);
  Assert.IsTrue(Decodificada.AsInteger('int64.alto') = Valor);
end;

procedure TTestHwNextCallFormat.DevePreservarParAdicionadoAposSetParams;
var
  Params: INextCallParams;
  Resposta: INextCallResponse;
  Decodificada: INextCallResponse;
begin
  Params := NewNextCallParams;
  Params.AddAsText('texto', 'eco');
  Resposta := NewNextCallResponse;
  Resposta.SetParams(Params);
  Resposta.AddAsText('callback.echo', 'Next->Legado, "eco" = 1');

  Decodificada := NextCallDecodeResponse(NextCallEncodeResponse(Resposta));
  Assert.IsTrue(Decodificada.Kind = ncrPairs);
  Assert.IsTrue(Decodificada.AsString('texto') = 'eco');
  Assert.IsTrue(Decodificada.AsString('callback.echo') =
    'Next->Legado, "eco" = 1');
end;

procedure TTestHwNextCallFormat.DeveRecusarMisturaDeEscalarEPares;
var
  Resposta: INextCallResponse;
begin
  Resposta := NewNextCallResponse;
  Resposta.AddAsText('chave', 'valor');
  Assert.WillRaise(
    procedure
    begin
      Resposta.SetScalarAsText('escalar');
    end,
    ENextCallFormatError
  );

  Resposta := NewNextCallResponse;
  Resposta.SetScalarAsText('escalar');
  Assert.WillRaise(
    procedure
    begin
      Resposta.AddAsText('chave', 'valor');
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveRecusarChaveReservadaNaResposta;
var
  Resposta: INextCallResponse;
begin
  Resposta := NewNextCallResponse;
  Resposta.AddAsText('ok', '1');
  Assert.WillRaise(
    procedure
    begin
      NextCallEncodeResponse(Resposta);
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveRecusarConteudoExtraNaResposta;
begin
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeResponse(
        'HWNEXTREPLY/1;ok:S:1:1;error:S:0:;shape:S:4:none;extra:S:0:;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeResponse(
        'HWNEXTREPLY/1;ok:S:1:1;error:S:0:;shape:S:6:scalar;' +
        'value:S:1:1;extra:S:0:;');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallDecodeResponse(
        'HWNEXTREPLY/1;ok:S:1:1;error:S:0:;shape:S:5:pairs;ok:S:1:1;');
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveMontarEnvelopeDeFalha;
const
  Limite = HW_NEXT_CALL_MAX_VALUE_CHARS;
var
  Wire: WideString;
  Decodificada: INextCallResponse;
  Mensagem: WideString;
begin
  Wire := NextCallEncodeFailure('erro');
  Decodificada := NextCallDecodeResponse(Wire);
  Assert.IsFalse(Decodificada.Success);
  Assert.IsTrue(Decodificada.Error = 'erro');
  Assert.IsTrue(Decodificada.Kind = ncrNone);

  Mensagem := WideString(StringOfChar('e', Limite + 10));
  Wire := NextCallEncodeFailure(Mensagem);
  Decodificada := NextCallDecodeResponse(Wire);
  Assert.AreEqual(Limite, Length(Decodificada.Error));
end;

procedure TTestHwNextCallFormat.DeveValidarBuffer;
var
  Texto: WideString;
begin
  Texto := 'abc';
  NextCallValidateBuffer(nil, 0, 'teste');
  NextCallValidateBuffer(PWideChar(Texto), 0, 'teste');
  Assert.WillRaise(
    procedure
    begin
      NextCallValidateBuffer(nil, 1, 'teste');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallValidateBuffer(PWideChar(Texto), -1, 'teste');
    end,
    ENextCallFormatError
  );
  Assert.WillRaise(
    procedure
    begin
      NextCallValidateBuffer(PWideChar(Texto),
        HW_NEXT_CALL_MAX_PAYLOAD_CHARS + 1, 'teste');
    end,
    ENextCallFormatError
  );
end;

procedure TTestHwNextCallFormat.DeveAlocarELiberarBuffer;
var
  Buffer: PWideChar;
  Comprimento: Integer;
begin
  Assert.IsTrue(NextCallAllocBuffer('abc', Buffer, Comprimento));
  Assert.AreEqual(3, Comprimento);
  Assert.IsTrue(Buffer[0] = 'a');
  Assert.IsTrue(Buffer[1] = 'b');
  Assert.IsTrue(Buffer[2] = 'c');
  Assert.IsTrue(Buffer[3] = #0);
  Assert.IsTrue(NextCallWideStringFromBuffer(Buffer, Comprimento) = 'abc');
  NextCallFreeBuffer(Buffer);
  Assert.IsTrue(Buffer = nil);

  Assert.IsTrue(NextCallAllocBuffer('', Buffer, Comprimento));
  Assert.AreEqual(0, Comprimento);
  Assert.IsTrue(Buffer <> nil);
  Assert.IsTrue(Buffer[0] = #0);
  NextCallFreeBuffer(Buffer);
  Assert.IsTrue(Buffer = nil);
  NextCallFreeBuffer(Buffer);
  Assert.IsTrue(Buffer = nil);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestHwNextCallFormat);

end.
