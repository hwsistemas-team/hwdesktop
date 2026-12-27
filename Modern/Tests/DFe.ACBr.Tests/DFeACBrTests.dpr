program DFeACBrTests;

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
  PresencaGruposXmlNFeServiceUnit in '..\..\ERP.Features\Core\Domain\Services\TributosDFe\PresencaGruposXmlNFeServiceUnit.pas',
  TributosDFeFactoryUnit in '..\..\..\HWNFeDX\Modern\Services\TributosDFeFactoryUnit.pas',
  Test_ConversaoXmlNFeComPresenca in 'Domain\Services\TributosDFe\Test_ConversaoXmlNFeComPresenca.pas',
  Test_NFSeConverterIbsCbs in 'Domain\Services\Test_NFSeConverterIbsCbs.pas',
  Test_NFSeConverterPisCofinsXml in 'Domain\Services\Test_NFSeConverterPisCofinsXml.pas';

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
