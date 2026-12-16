program FiscalCalculosTests;

{$IFNDEF TESTINSIGHT}
{$APPTYPE CONSOLE}
{$ENDIF}
{$STRONGLINKTYPES ON}
uses
  FastMM5,
  DUnitX.MemoryLeakMonitor.FastMM5,
  System.SysUtils,
  {$IFDEF TESTINSIGHT}
  TestInsight.DUnitX,
  {$ELSE}
  DUnitX.Loggers.Console,
  {$ENDIF }
  DUnitX.TestFramework,
  CalculoInputTestModel in '..\Common\Models\CalculoInputTestModel.pas',
  ConfigurationTestUnit in '..\Common\Models\ConfigurationTestUnit.pas',
  JsonResourceUnit in '..\Common\Services\JsonResourceUnit.pas',
  BcdTestSupportUnit in '..\Common\Services\BcdTestSupportUnit.pas',
  SetupTestUnit in 'SetupTestUnit.pas',
  Teste_SincronizacaoFiscal in 'Synchronization\Teste_SincronizacaoFiscal.pas',
  Test_OperacoesFiscaisIbsCbsRepository in 'OperacoesFiscaisIbsCbs\Test_OperacoesFiscaisIbsCbsRepository.pas',
  Test_EventosDFeRepository in 'EventosDFe\Test_EventosDFeRepository.pas',
  Test_RegimesSimplesRepository in 'RegimesSimples\Test_RegimesSimplesRepository.pas',
  Test_AliquotasEfetivasSimplesRepository in 'AliquotasSimples\Test_AliquotasEfetivasSimplesRepository.pas',
  Test_MarcoFiscalRepository in 'Fiscal\Test_MarcoFiscalRepository.pas',
  Test_SincronizarMarcosFiscaisTransacao in 'Fiscal\Test_SincronizarMarcosFiscaisTransacao.pas',
  Test_ClassificacaoTributariaSimplesRepository in 'Fiscal\Test_ClassificacaoTributariaSimplesRepository.pas',
  Test_AtividadeSimplesRepository in 'Fiscal\Test_AtividadeSimplesRepository.pas',
  Test_ParametrizacaoSimplesNacionalCarga in 'Fiscal\Test_ParametrizacaoSimplesNacionalCarga.pas',
  Test_TributosDFeRepository in 'TributosDFe\Test_TributosDFeRepository.pas';

{ keep comment here to protect the following conditional from being removed by the IDE when adding a unit }
{$IFNDEF TESTINSIGHT}
var
  runner: ITestRunner;
  results: IRunResults;
  logger: ITestLogger;
  nunitLogger : ITestLogger;
{$ENDIF}
begin
  ReportMemoryLeaksOnShutdown := True;
{$IFDEF TESTINSIGHT}
  TestInsight.DUnitX.RunRegisteredTests;
{$ELSE}
  try
    //Check command line options, will exit if invalid
    TDUnitX.CheckCommandLine;
    //Create the test runner
    runner := TDUnitX.CreateRunner;
    //Tell the runner to use RTTI to find Fixtures
    runner.UseRTTI := True;
    //When true, Assertions must be made during tests;
    runner.FailsOnNoAsserts := False;

    //tell the runner how we will log things
    //Log to the console window if desired
    if TDUnitX.Options.ConsoleMode <> TDunitXConsoleMode.Off then
    begin
      logger := TDUnitXConsoleLogger.Create(TDUnitX.Options.ConsoleMode = TDunitXConsoleMode.Quiet);
      runner.AddLogger(logger);
    end;
    //Generate an NUnit compatible XML File
    nunitLogger := TDUnitXXMLNUnitFileLogger.Create(TDUnitX.Options.XMLOutputFile);
    runner.AddLogger(nunitLogger);

    //Run tests
    results := runner.Execute;
    if not results.AllPassed then
      System.ExitCode := EXIT_ERRORS;

    {$IFNDEF CI}
    //We don't want this happening when running under CI.
    if TDUnitX.Options.ExitBehavior = TDUnitXExitBehavior.Pause then
    begin
      System.Write('Done.. press <Enter> key to quit.');
      System.Readln;
    end;
    {$ENDIF}
  except
    on E: Exception do
      System.Writeln(E.ClassName, ': ', E.Message);
  end;
{$ENDIF}
end.
