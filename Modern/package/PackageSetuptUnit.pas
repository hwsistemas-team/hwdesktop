unit PackageSetuptUnit;

interface

implementation

uses
  Forms, SysUtils, StrUtils,
  uDtmAtivo, hw_win_utils,
  SetupUnit, SetupConfigUnit, FileConfigUnit, ISqlLoggerUnit,
  UCadGruposFiscais, ContainerUnit, FiscalCalculosFactoryUnit,
  ErpFeaturesFactoryUnit, UCadOperacoesInternas, UCadRegrasFiscaisIbsCbs,
  UCadOperacoesFiscaisIbsCbs, UCadOpInternasComTiposVendas,
  SharedFactoryContainerUnit, SharedRepoContainerUnit, FiscalRepoContainerUnit,
  ErpFeaturesRepoContainerUnit, UCentralDadosFiscais, UCadNFSe, ISharedFactoryUnit, ISessionContextUnit,
  UCadRegrasRedBenefPC, UCadAjustesRedBenefPC, AjustesRedBenefPcPresenter,
  OperacoesInternasPresenter, OperacoesFiscaisIbsCbsPresenter,
  ListarOperacoesInternasUseCaseUnit, ListarGruposFiscaisUseCaseUnit,
  ResolverRegraFiscalIbsCbsUseCaseUnit, InicioVigenciaRtcUnit, InicioVigenciaRtcMarcoFiscalProviderUnit;

var
  GFiscalFactoryInst: IFiscalCalculosFactory;
  GErpFeaturesInst: IErpFeaturesFactory;
  formGruposFiscais: TfrmCadGruposFiscais;
  formOperacoInterna: TfrmCadOperacoesInternas;
  formRegrasFiscaisIbsCbs: TfrmCadRegrasFiscaisIbsCbs;
  formOperacoesFiscaisIbsCbs: TfrmCadOperacoesFiscaisIbsCbs;
  formOpInternasComTiposVendas: TfrmCadOpInternasComTiposVendas;

procedure ModernInitialize();
var
  FSharedFactory: ISharedFactory;
  Session: ISessionContext;
begin
  Session := Container.GetInstance().GetSessionContext();

  Session.SetEnviroment(vDadosIni.bancoConectado, GetPathTemp('modern'));

  AppSetup.Initialize(
    dtmAtivo.bancoHw,
    SetupConfig.Create(
      FileConfig.Create(IfThen(vDadosIni.loggeral = 'S', ExtractFilePath(ParamStr(0)) + 'log\'), ''),
      FileConfig.Create(ExtractFilePath(ParamStr(0)), 'erros.log')
  ));

  AppSetup.SqlLogger.SetOptions([loQuery, loParam]);

  FSharedFactory := SharedFactory.Create(AppSetup.DatabaseConnection, Session);

  GFiscalFactoryInst := FiscalCalculosFactory.Create(AppSetup.DatabaseConnection, FSharedFactory);
  GErpFeaturesInst := ErpFeaturesFactory.Create(AppSetup.DatabaseConnection, FSharedFactory, Session);
  InicioVigenciaRtc.Registrar(InicioVigenciaRtcMarcoFiscalProvider.Create);

  Container.GetInstance().RegisterFiscalCalculosFactory(GFiscalFactoryInst);
  Container.GetInstance().RegisterErpFeatures(GErpFeaturesInst);
end;

procedure ModernShutDown();
begin
  InicioVigenciaRtc.Registrar(nil);
  Container.ReleaseInstance();
  ErpFeaturesRepoContainer.ReleaseInstance();
  SharedRepoContainer.ReleaseInstance();
  FiscalRepoContainer.ReleaseInstance();

  GErpFeaturesInst := nil;
  GFiscalFactoryInst := nil;

  AppSetupShutdown();
end;

function GetFeaturesFactory(): IErpFeaturesFactory;
begin
  Result := Container.GetInstance().ErpFeaturesFactory;
end;

procedure ShowGruposFiscais(Amodal: Boolean);
begin
  if not Assigned(formGruposFiscais) then
  begin
    vDadosIni.vModalOuChild := IfThen(Amodal, 'M', 'C');
    Application.CreateForm( TfrmCadGruposFiscais, formGruposFiscais );
  end;

  if Amodal then
    formGruposFiscais.ShowModal()
  else
    formGruposFiscais.Show();
end;

procedure ShowOperacoesInternas(Amodal: Boolean);
var
  SalvarUseCase: ISalvarOperacaoInternaUseCase;
  ObterUseCase: IObterOperacaoInternaPorIdUseCase;
  RemoverUseCase: IRemoverOperacaoInternaUseCase;
  Presenter: TOperacoesInternasPresenter;
begin
  if not Assigned(formOperacoInterna) then
  begin
    vDadosIni.vModalOuChild := IfThen(Amodal, 'M', 'C');

    SalvarUseCase := nil;
    ObterUseCase := nil;
    RemoverUseCase := nil;
    Presenter := nil;

    try
      Application.CreateForm( TfrmCadOperacoesInternas, formOperacoInterna );

      SalvarUseCase := GetFeaturesFactory().CreateSalvarOperacaoInternaUseCase();
      ObterUseCase := GetFeaturesFactory().CreateObterOperacaoInternaPorIdUseCase();
      RemoverUseCase := GetFeaturesFactory().CreateRemoverOperacaoInternaUseCase();

      Presenter := TOperacoesInternasPresenter.Create(
        formOperacoInterna,
        SalvarUseCase,
        ObterUseCase,
        RemoverUseCase
      );

      SalvarUseCase := nil;
      ObterUseCase := nil;
      RemoverUseCase := nil;

      formOperacoInterna.SetupPresenter(Presenter);
      Presenter := nil;
    except
      FreeAndNil(Presenter);

      if Assigned(SalvarUseCase) then
      begin
        SalvarUseCase.FreeSafe();
        SalvarUseCase := nil;
      end;

      if Assigned(ObterUseCase) then
      begin
        ObterUseCase.FreeSafe();
        ObterUseCase := nil;
      end;

      if Assigned(RemoverUseCase) then
      begin
        RemoverUseCase.FreeSafe();
        RemoverUseCase := nil;
      end;

      FreeAndNil(formOperacoInterna);
      raise;
    end;
  end;

  if Amodal then
    formOperacoInterna.ShowModal()
  else
    formOperacoInterna.Show();
end;

procedure ShowRegrasFiscaisIbsCbs(Amodal: Boolean);
begin
  if not Assigned(formRegrasFiscaisIbsCbs) then
  begin
    vDadosIni.vModalOuChild := IfThen(Amodal, 'M', 'C');
    Application.CreateForm( TfrmCadRegrasFiscaisIbsCbs, formRegrasFiscaisIbsCbs );
  end;

  if Amodal then
    formRegrasFiscaisIbsCbs.ShowModal()
  else
    formRegrasFiscaisIbsCbs.Show();
end;

procedure ShowOperacoesFiscaisIbsCbs(Amodal: Boolean);
var
  SalvarUseCase: ISalvarOperacaoFiscalIbsCbsUseCase;
  ObterUseCase: IObterOperacaoFiscalIbsCbsPorIdUseCase;
  RemoverUseCase: IRemoverOperacaoFiscalIbsCbsUseCase;
  ListarOperacoesUseCase: IListarAtualeTodasOperacoesInternasUseCase;
  ListarGruposUseCase: IListarAtualeTodosGruposFiscaisUseCase;
  ResolverUseCase: IResolverRegraFiscalIbsCbsUseCase;
  Presenter: TOperacoesFiscaisIbsCbsPresenter;
begin
  if not Assigned(formOperacoesFiscaisIbsCbs) then
  begin
    vDadosIni.vModalOuChild := IfThen(Amodal, 'M', 'C');

    SalvarUseCase := nil;
    ObterUseCase := nil;
    RemoverUseCase := nil;
    ListarOperacoesUseCase := nil;
    ListarGruposUseCase := nil;
    ResolverUseCase := nil;
    Presenter := nil;

    try
      Application.CreateForm( TfrmCadOperacoesFiscaisIbsCbs, formOperacoesFiscaisIbsCbs );

      SalvarUseCase := GetFeaturesFactory().CreateSalvarOperacaoFiscalIbsCbsUseCase();
      ObterUseCase := GetFeaturesFactory().CreateObterOperacaoFiscalIbsCbsPorIdUseCase();
      RemoverUseCase := GetFeaturesFactory().CreateRemoverOperacaoFiscalIbsCbsUseCase();
      ListarOperacoesUseCase := GetFeaturesFactory().CreateListarAtualeTodasOperacoesInternasUseCase();
      ListarGruposUseCase := GetFeaturesFactory().CreateListarAtualeTodosGruposFiscaisUseCase();
      ResolverUseCase := GetFeaturesFactory().CreateResolverRegraFiscalIbsCbsUseCase();

      Presenter := TOperacoesFiscaisIbsCbsPresenter.Create(
        formOperacoesFiscaisIbsCbs,
        SalvarUseCase,
        ObterUseCase,
        RemoverUseCase,
        ListarOperacoesUseCase,
        ListarGruposUseCase,
        ResolverUseCase
      );

      SalvarUseCase := nil;
      ObterUseCase := nil;
      RemoverUseCase := nil;
      ListarOperacoesUseCase := nil;
      ListarGruposUseCase := nil;
      ResolverUseCase := nil;

      formOperacoesFiscaisIbsCbs.SetupPresenter(Presenter);
      Presenter := nil;
    except
      FreeAndNil(Presenter);

      if Assigned(SalvarUseCase) then
      begin
        SalvarUseCase.FreeSafe();
        SalvarUseCase := nil;
      end;

      if Assigned(ObterUseCase) then
      begin
        ObterUseCase.FreeSafe();
        ObterUseCase := nil;
      end;

      if Assigned(RemoverUseCase) then
      begin
        RemoverUseCase.FreeSafe();
        RemoverUseCase := nil;
      end;

      if Assigned(ListarOperacoesUseCase) then
      begin
        ListarOperacoesUseCase.FreeSafe();
        ListarOperacoesUseCase := nil;
      end;

      if Assigned(ListarGruposUseCase) then
      begin
        ListarGruposUseCase.FreeSafe();
        ListarGruposUseCase := nil;
      end;

      if Assigned(ResolverUseCase) then
      begin
        ResolverUseCase.FreeSafe();
        ResolverUseCase := nil;
      end;

      FreeAndNil(formOperacoesFiscaisIbsCbs);
      raise;
    end;
  end;

  if Amodal then
    formOperacoesFiscaisIbsCbs.ShowModal()
  else
    formOperacoesFiscaisIbsCbs.Show();
end;

procedure ShowVinculosComTipoVenda(CodTipoVenda: Integer; const TipoVenda: string);
begin
  Application.CreateForm( TfrmCadOpInternasComTiposVendas, formOpInternasComTiposVendas );
  try
    formOpInternasComTiposVendas.Inicializar(CodTipoVenda, TipoVenda);
    formOpInternasComTiposVendas.ShowModal()
  finally
    formOpInternasComTiposVendas.Free();
  end;
end;

procedure ShowCentralDeDadosFiscais(Amodal: Boolean);
begin
   //Menu: RTC_CentraldeInformacoesFiscais1 / 9 / Central de Informações Fiscais
  if not Assigned(FrmCentralDadosFiscais) then
  begin
    vDadosIni.vModalOuChild := IfThen(Amodal, 'M', 'C');
    Application.CreateForm( TFrmCentralDadosFiscais, FrmCentralDadosFiscais );
  end;

  if Amodal then
    FrmCentralDadosFiscais.ShowModal()
  else
    FrmCentralDadosFiscais.Show();
end;

procedure ShowDPS(Amodal: Boolean);
begin
  if not Assigned(FrmCadNFSe) then
  begin
    vDadosIni.vModalOuChild := IfThen(Amodal, 'M', 'C');
    Application.CreateForm( TFrmCadNFSe, FrmCadNFSe );
  end;

  if Amodal then
    FrmCadNFSe.ShowModal()
  else
    FrmCadNFSe.Show();
end;

procedure ShowRegrasRedBenefPC(Amodal: Boolean);
begin
  if not Assigned(FrmCadRegrasRedBenefPC) then
  begin
    vDadosIni.vModalOuChild := IfThen(Amodal, 'M', 'C');
    Application.CreateForm( TFrmCadRegrasRedBenefPC, FrmCadRegrasRedBenefPC );
  end;

  if Amodal then
    FrmCadRegrasRedBenefPC.ShowModal()
  else
    FrmCadRegrasRedBenefPC.Show();
end;

procedure ShowAjustesRedBenefPC(Amodal: Boolean);
begin
  if not Assigned(FrmCadAjustesRedBenefPC) then
  begin
    vDadosIni.vModalOuChild := IfThen(Amodal, 'M', 'C');
    Application.CreateForm( TFrmCadAjustesRedBenefPC, FrmCadAjustesRedBenefPC );
          
    FrmCadAjustesRedBenefPC.SetupPresenter(
      TAjustesRedBenefPcPresenter.Create(
        FrmCadAjustesRedBenefPC,
        GetFeaturesFactory().CreateSalvarAjusteRedBenefPcUseCase(),
        GetFeaturesFactory().CreateRemoverAjusteRedBenefPcUseCase(),
        GetFeaturesFactory().CreateListarRegrasRedBenefPcVigentesEAtualUseCase(),
        GetFeaturesFactory().CreateObterAjusteRedBenefPcPorIdUseCase()
      )
    );
  end;

  if Amodal then
    FrmCadAjustesRedBenefPC.ShowModal()
  else
    FrmCadAjustesRedBenefPC.Show();
end;

exports
  ModernInitialize,
  ModernShutDown,
  ShowGruposFiscais,
  ShowOperacoesInternas,
  ShowRegrasFiscaisIbsCbs,
  ShowOperacoesFiscaisIbsCbs,
  ShowVinculosComTipoVenda,
  ShowCentralDeDadosFiscais,
  ShowDPS,
  ShowRegrasRedBenefPC,
  ShowAjustesRedBenefPC;
end.
