unit OpInternasTiposVendasComposition;

interface

uses
  System.SysUtils, OpInternasTiposVendasView;

type
  TOpInternasTiposVendasComposition = class(TInterfacedObject, IOpInternasTiposVendasLauncher)
  private
    procedure ExecutarModal(const APreparar: TFunc<TObject, Boolean>);
  public
    procedure AbrirPorOperacaoInterna(const AOperacaoInternaId: string);
    procedure AbrirPorTipoVenda(ACodTipoVenda: Integer; const ATipoVenda: string);
  end;

implementation

uses
  NextSetup, AuthorizationService,
  OpInternasTiposVendasModalForm, OpInternasTiposVendasPresenter,
  ListarOpIntComTpVendasUseCaseUnit, ObterOperacaoInternaPorIdUseCaseUnit,
  ListarOperacoesInternasUseCaseUnit, ObterTiposVendasUseCaseUnit,
  ListarTiposVendasUseCaseUnit, VincularTiposVendasAOpInternaUseCaseUnit,
  VincularOpInternasATipoVendaUseCaseUnit;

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
