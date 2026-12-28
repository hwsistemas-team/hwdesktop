unit OpInternasTiposVendasComposition;

interface

uses
  System.SysUtils, OpInternasTiposVendasView, Spring.Container;

type
  TOpInternasTiposVendasComposition = class(TInterfacedObject, IOpInternasTiposVendasLauncher)
  private
    procedure ExecutarModal(const APreparar: TFunc<TObject, Boolean>);
  public
    class procedure Registrar(const AContainer: TContainer); static;
    procedure AbrirPorOperacaoInterna(const AOperacaoInternaId: string);
    procedure AbrirPorTipoVenda(ACodTipoVenda: Integer; const ATipoVenda: string);
  end;

implementation

uses
  NextSetup, AuthorizationService, OpInternasTiposVendasModalForm, OpInternasTiposVendasPresenter,
  ListarOpIntComTpVendasUseCaseUnit, ObterOperacaoInternaPorIdUseCaseUnit,
  ListarOperacoesInternasUseCaseUnit, ObterTiposVendasUseCaseUnit, ListarTiposVendasUseCaseUnit,
  VincularTiposVendasAOpInternaUseCaseUnit, VincularOpInternasATipoVendaUseCaseUnit,
  IOpInternasComTpVendasRepositoryUnit, OpInternasComTpVendasRepositoryUnit,
  ITiposVendasRepositoryUnit, TiposVendasRepositoryUnit, NextCallContract,
  NextCallOpInternasTiposVendas, IDataBaseConnectionUnit;

class procedure TOpInternasTiposVendasComposition.Registrar(const AContainer: TContainer);
begin
  AContainer.RegisterType<IOpInternasComTpVendasRepository, OpInternasComTpVendasRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<ITiposVendasRepository, TiposVendasRepository>
    .InjectConstructor([TypeInfo(IDataBaseConnection)]).AsSingleton;
  AContainer.RegisterType<ListarOpInternasComTpVendasUseCase>.AsSingleton;
  AContainer.RegisterType<VincularTiposVendasAOpInternaUseCase>.AsSingleton;
  AContainer.RegisterType<VincularOpInternasATipoVendaUseCase>.AsSingleton;
  AContainer.RegisterType<IListarTiposVendasPermitidasUseCase,
    ListarTiposVendasUseCase>.AsTransient;
  AContainer.RegisterType<IObterTipoVendaPorIdUseCase, ObterTiposVendasUseCase>.AsTransient;
  AContainer.RegisterType<IOpInternasTiposVendasLauncher,
    TOpInternasTiposVendasComposition>.AsSingleton;
  AContainer.RegisterType<INextCall, TNextCallOpInternasTiposVendas>(
    NEXT_CALL_OP_INTERNAS_VINCULAR_TIPO_VENDA).AsTransient;
end;

procedure TOpInternasTiposVendasComposition.ExecutarModal(const APreparar: TFunc<TObject, Boolean>);
var
  Modal: TfrmOpInternasTiposVendasModal;
  Presenter: TOpInternasTiposVendasPresenter;
begin
  Modal := TfrmOpInternasTiposVendasModal.Create(nil);
  try
    Presenter := TOpInternasTiposVendasPresenter.Create(
      Modal,
      NextSetupInstance.Resolve<IAuthorizationService>,
      NextSetupInstance.Resolve<ListarOpInternasComTpVendasUseCase>,
      NextSetupInstance.Resolve<ObterOperacaoInternaPorIdUseCase>,
      NextSetupInstance.Resolve<ListarOperacoesInternasUseCase>,
      NextSetupInstance.Resolve<IObterTipoVendaPorIdUseCase>,
      NextSetupInstance.Resolve<IListarTiposVendasPermitidasUseCase>,
      NextSetupInstance.Resolve<VincularTiposVendasAOpInternaUseCase>,
      NextSetupInstance.Resolve<VincularOpInternasATipoVendaUseCase>
    );
    try
      Modal.ConfigurarPresenter(Presenter);
    except
      Presenter.Free;
      raise;
    end;

    if APreparar(Presenter) then
      Modal.ShowModal;
  finally
    Modal.Free;
  end;
end;

procedure TOpInternasTiposVendasComposition.AbrirPorOperacaoInterna(const AOperacaoInternaId: string);
begin
  ExecutarModal(
    function(APresenterObj: TObject): Boolean
    begin
      Result := TOpInternasTiposVendasPresenter(APresenterObj).CarregarPorOperacaoInterna(AOperacaoInternaId);
    end);
end;

procedure TOpInternasTiposVendasComposition.AbrirPorTipoVenda(ACodTipoVenda: Integer; const ATipoVenda: string);
begin
  ExecutarModal(
    function(APresenterObj: TObject): Boolean
    begin
      Result := TOpInternasTiposVendasPresenter(APresenterObj).CarregarPorTipoVenda(ACodTipoVenda, ATipoVenda);
    end);
end;

end.
