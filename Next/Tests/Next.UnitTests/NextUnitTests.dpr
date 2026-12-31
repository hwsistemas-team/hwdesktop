program NextUnitTests;

{$IFDEF TESTINSIGHT}
  {$IFNDEF CI}
    {$DEFINE USE_TESTINSIGHT}
  {$ENDIF}
{$ENDIF}

{$IFNDEF USE_TESTINSIGHT}
{$APPTYPE CONSOLE}
{$ENDIF}
{$STRONGLINKTYPES ON}

uses
  FastMM5,
  DUnitX.MemoryLeakMonitor.FastMM5,
  System.SysUtils,
  {$IFDEF USE_TESTINSIGHT}
  TestInsight.DUnitX,
  {$ELSE}
  DUnitX.Loggers.Console,
  DUnitX.Loggers.XML.NUnit,
  {$ENDIF }
  DUnitX.TestFramework,
  Test_HwNextCallFormat in 'Contracts\Test_HwNextCallFormat.pas',
  Test_NextCallMarcoFiscal in 'Contracts\Test_NextCallMarcoFiscal.pas',
  Test_NextCallFiscalSincDados in 'Contracts\Test_NextCallFiscalSincDados.pas',
  Test_NextAuthorizationAdapter in 'Contracts\Test_NextAuthorizationAdapter.pas',
  Test_OperacoesInternasPresenters in 'Features\Test_OperacoesInternasPresenters.pas',
  Test_OperacoesInternasQueryDefinition in 'Features\Test_OperacoesInternasQueryDefinition.pas',
  Test_OpInternasTiposVendasPresenter in 'Features\Test_OpInternasTiposVendasPresenter.pas',
  Test_NextCallOpInternasTiposVendas in 'Contracts\Test_NextCallOpInternasTiposVendas.pas',
  Test_NextCallAliquotaNominal in 'Contracts\Test_NextCallAliquotaNominal.pas',
  FakeMunicipiosRepositoryUnit in '..\..\..\Modern\Tests\ERP.UnitTests\Support\Fakes\FakeMunicipiosRepositoryUnit.pas',
  Test_AliquotasNominaisPresenters in 'Features\Test_AliquotasNominaisPresenters.pas',
  Test_AliquotasNominaisApoio in 'Features\Test_AliquotasNominaisApoio.pas';

{ Keep this comment to prevent the IDE from removing the conditional below when adding a unit. }
{$IFNDEF USE_TESTINSIGHT}
var
  Runner: ITestRunner;
  Results: IRunResults;
  Logger: ITestLogger;
  NUnitLogger: ITestLogger;
{$ENDIF}

begin
  ReportMemoryLeaksOnShutdown := True;
{$IFDEF USE_TESTINSIGHT}
  TestInsight.DUnitX.RunRegisteredTests;
{$ELSE}
  try
    TDUnitX.CheckCommandLine;
    Runner := TDUnitX.CreateRunner;
    Runner.UseRTTI := True;
    Runner.FailsOnNoAsserts := False;

    if TDUnitX.Options.ConsoleMode <> TDUnitXConsoleMode.Off then
    begin
      Logger := TDUnitXConsoleLogger.Create(
        TDUnitX.Options.ConsoleMode = TDUnitXConsoleMode.Quiet
      );
      Runner.AddLogger(Logger);
    end;

    NUnitLogger := TDUnitXXMLNUnitFileLogger.Create(TDUnitX.Options.XMLOutputFile);
    Runner.AddLogger(NUnitLogger);

    Results := Runner.Execute;
    if not Results.AllPassed then
      System.ExitCode := EXIT_ERRORS;

    {$IFNDEF CI}
    if TDUnitX.Options.ExitBehavior = TDUnitXExitBehavior.Pause then
    begin
      System.Write('Done.. press <Enter> key to quit.');
      System.Readln;
    end;
    {$ENDIF}
  except
    on E: Exception do
    begin
      System.Writeln(E.ClassName, ': ', E.Message);
      System.ExitCode := EXIT_ERRORS;
    end;
  end;
{$ENDIF}
end.
