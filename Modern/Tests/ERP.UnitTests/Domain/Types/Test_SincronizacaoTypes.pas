unit Test_SincronizacaoTypes;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  DateUtils,
  SincronizacaoTypesUnit;

type
  [TestFixture]
  TTestSincronizacaoTypes = class
  public
    [Test]
    procedure DeveConverterModoDeSincronizacao;

    [Test]
    procedure DeveConverterTipoDeResultado;

    [Test]
    procedure DeveCriarResultadoSincronizado;

    [Test]
    procedure DeveCriarResultadoSemNovidades;

    [Test]
    procedure DeveCriarResultadoNaoExecutado;

    [Test]
    procedure DeveCriarResultadoDeFalha;

    [Test]
    procedure DeveRepresentarLease;

    [Test]
    procedure DeveCriarEstadoVazio;

    [Test]
    procedure DeveCriarEstadoComValores;

    [Test]
    procedure DeveRepresentarExcecoesDeSincronizacao;

    [Test]
    procedure DevePreverExecucaoImediataSemSincronizacaoAnterior;

    [Test]
    procedure DevePreverProximaExecucaoPelaFrequenciaDeSucesso;

    [Test]
    procedure DevePreverProximaExecucaoPelaFrequenciaDeFalha;
  end;

implementation

procedure TTestSincronizacaoTypes.DeveConverterModoDeSincronizacao;
var
  Modo: TModoSincronizacao;
begin
  Assert.IsTrue(ModoSincronizacaoFromString('programado', Modo));
  Assert.IsTrue(Modo = msProgramado);
  Assert.IsTrue(ModoSincronizacaoFromString(' DIRETO ', Modo));
  Assert.IsTrue(Modo = msDireto);
  Assert.IsFalse(ModoSincronizacaoFromString('outro', Modo));
  Assert.AreEqual('programado', ModoSincronizacaoToString(msProgramado));
  Assert.AreEqual('direto', ModoSincronizacaoToString(msDireto));
end;

procedure TTestSincronizacaoTypes.DeveConverterTipoDeResultado;
begin
  Assert.AreEqual('sincronizado',
    TipoResultadoSincronizacaoToString(trsSincronizado));
  Assert.AreEqual('sem_novidades',
    TipoResultadoSincronizacaoToString(trsSemNovidades));
  Assert.AreEqual('fora_da_cadencia',
    TipoResultadoSincronizacaoToString(trsForaDaCadencia));
  Assert.AreEqual('outra_instancia',
    TipoResultadoSincronizacaoToString(trsOutraInstancia));
  Assert.AreEqual('falha', TipoResultadoSincronizacaoToString(trsFalha));
end;

procedure TTestSincronizacaoTypes.DeveCriarResultadoSincronizado;
var
  Resultado: TResultadoSincronizacao;
begin
  Resultado := TResultadoSincronizacao.Sincronizado(2, 42, 1000);

  Assert.IsTrue(Resultado.Sucesso);
  Assert.IsTrue(Resultado.Executou);
  Assert.IsTrue(Resultado.Tipo = trsSincronizado);
  Assert.AreEqual(2, Resultado.RegistrosAplicados);
  Assert.IsTrue(Resultado.RelogioLogico = 42);
  Assert.IsTrue(Resultado.UltimaSincronizacao = 1000);
end;

procedure TTestSincronizacaoTypes.DeveCriarResultadoSemNovidades;
var
  Resultado: TResultadoSincronizacao;
begin
  Resultado := TResultadoSincronizacao.SemNovidades(42, 1000);

  Assert.IsTrue(Resultado.Sucesso);
  Assert.IsTrue(Resultado.Executou);
  Assert.IsTrue(Resultado.Tipo = trsSemNovidades);
  Assert.AreEqual(0, Resultado.RegistrosAplicados);
end;

procedure TTestSincronizacaoTypes.DeveCriarResultadoNaoExecutado;
var
  Resultado: TResultadoSincronizacao;
begin
  Resultado := TResultadoSincronizacao.NaoExecutado(
    trsForaDaCadencia, 'Fora da cadencia.');

  Assert.IsTrue(Resultado.Sucesso);
  Assert.IsFalse(Resultado.Executou);
  Assert.IsTrue(Resultado.Tipo = trsForaDaCadencia);
  Assert.AreEqual('Fora da cadencia.', Resultado.Mensagem);
end;

procedure TTestSincronizacaoTypes.DeveCriarResultadoDeFalha;
var
  Resultado: TResultadoSincronizacao;
begin
  Resultado := TResultadoSincronizacao.Falha('erro');

  Assert.IsFalse(Resultado.Sucesso);
  Assert.IsFalse(Resultado.Executou);
  Assert.IsTrue(Resultado.Tipo = trsFalha);
  Assert.AreEqual('erro', Resultado.Mensagem);
end;

procedure TTestSincronizacaoTypes.DeveRepresentarLease;
var
  Lease: SincronizacaoLease;
begin
  Lease := SincronizacaoLease.NullInstance;
  Assert.IsTrue(Lease.IsNull);
  Assert.AreEqual('', Lease.Token);

  Lease := SincronizacaoLease.Create('token-guid', 5000);
  Assert.IsFalse(Lease.IsNull);
  Assert.AreEqual('token-guid', Lease.Token);
  Assert.IsTrue(Lease.ExpiraEm = 5000);
end;

procedure TTestSincronizacaoTypes.DeveCriarEstadoVazio;
var
  Estado: TSincronizacaoEstado;
begin
  Estado := TSincronizacaoEstado.Vazio;

  Assert.IsTrue(Estado.Cursor = 0);
  Assert.IsTrue(Estado.UltimaSincronizacao = 0);
  Assert.IsTrue(Estado.UltimaTentativa = 0);
  Assert.AreEqual('', Estado.Resultado);
end;

procedure TTestSincronizacaoTypes.DeveCriarEstadoComValores;
var
  Agora, UltimaTentativa: TDateTime;
  Estado: TSincronizacaoEstado;
begin
  Agora := EncodeDate(2026, 11, 28) + EncodeTime(10, 0, 0, 0);
  UltimaTentativa := IncMinute(Agora, -5);

  Estado := TSincronizacaoEstado.Create(42, Agora, UltimaTentativa, 'falha');

  Assert.IsTrue(Estado.Cursor = 42);
  Assert.IsTrue(Estado.UltimaSincronizacao = Agora);
  Assert.IsTrue(Estado.UltimaTentativa = UltimaTentativa);
  Assert.AreEqual('falha', Estado.Resultado);
end;

procedure TTestSincronizacaoTypes.DeveRepresentarExcecoesDeSincronizacao;
begin
  Assert.IsTrue(ESincronizacaoEstadoInvalido.InheritsFrom(ESincronizacao));
  Assert.IsTrue(ESincronizacaoLeasePerdido.InheritsFrom(ESincronizacao));
end;

function ConfiguracaoTeste: TConfiguracaoRotinaSincronizacao;
begin
  Result.FrequenciaSucessoMinutos := 60;
  Result.FrequenciaFalhaMinutos := 15;
end;

procedure TTestSincronizacaoTypes.DevePreverExecucaoImediataSemSincronizacaoAnterior;
begin
  Assert.IsTrue(
    TSincronizacaoEstado.Vazio.ProximaExecucaoPrevista(ConfiguracaoTeste) = 0);
end;

procedure TTestSincronizacaoTypes.DevePreverProximaExecucaoPelaFrequenciaDeSucesso;
var
  Agora: TDateTime;
  Estado: TSincronizacaoEstado;
begin
  Agora := EncodeDate(2026, 12, 21) + EncodeTime(10, 0, 0, 0);
  Estado := TSincronizacaoEstado.Create(3, Agora, Agora, 'sincronizado');

  Assert.IsTrue(
    Estado.ProximaExecucaoPrevista(ConfiguracaoTeste) = IncMinute(Agora, 60));
end;

procedure TTestSincronizacaoTypes.DevePreverProximaExecucaoPelaFrequenciaDeFalha;
var
  Agora: TDateTime;
  Estado: TSincronizacaoEstado;
begin
  Agora := EncodeDate(2026, 12, 21) + EncodeTime(10, 0, 0, 0);

  Estado := TSincronizacaoEstado.Create(3, Agora, IncMinute(Agora, 5), 'falha');
  Assert.IsTrue(
    Estado.ProximaExecucaoPrevista(ConfiguracaoTeste) = IncMinute(Agora, 20));

  Estado := TSincronizacaoEstado.Create(3, Agora, Agora, 'falha');
  Assert.IsTrue(
    Estado.ProximaExecucaoPrevista(ConfiguracaoTeste) = IncMinute(Agora, 15));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSincronizacaoTypes);

end.
