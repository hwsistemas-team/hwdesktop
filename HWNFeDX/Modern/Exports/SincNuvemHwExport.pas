unit SincNuvemHwExport;

interface

implementation

uses
  SetupDFeUnit, SetupUnit, ContainerDFeUnit, IProgressObserverUnit,
  UIFormObserverFactoryUnit;

procedure ErpSincConsultasSQL(Silent: Boolean); stdcall;
var
  observer: IProgressObserver;
begin
  SetupDFeInitialize();
  try
    observer := UIFormObserverFactory.CreateSimple('Sincronizando', Silent);

    ContainerDFe.GetInstance().DFeFeaturesFactory.CreateSincronizarConsultasSqlUseCase(observer)
      .Executar();

  finally
    observer := nil;
    AppSetup.DatabaseConnection.Disconnect();
    SetupDFeShutDown();
  end;
end;

function ErpSincConsultasExisteAtualizacao(Silent: Boolean): Boolean; stdcall;
var
  observer: IProgressObserver;
begin
  SetupDFeInitialize();
  try
    observer := UIFormObserverFactory.CreateSimple('Verificando', Silent);

    Result := ContainerDFe.GetInstance().DFeFeaturesFactory.CreateExisteAtualizacaoConsultasSqlUseCase(observer)
      .Executar();

  finally
    observer := nil;
    AppSetup.DatabaseConnection.Disconnect();
    SetupDFeShutDown();
  end;
end;

exports
  ErpSincConsultasSQL,
  ErpSincConsultasExisteAtualizacao;

end.
