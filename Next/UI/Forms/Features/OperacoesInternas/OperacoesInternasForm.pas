unit OperacoesInternasForm;

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.ImageList,
  Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.Buttons, Vcl.Menus, Vcl.ImgList,
  Vcl.ExtCtrls, Vcl.ComCtrls, Data.DB,
  ConsultaBaseForm, PresenterConsultaBase, DataGridFrame, FilterFrame,
  OperacoesInternasPresenter, OperacoesInternasView, OperacoesInternasQueryDefinition,
  NextDatasetDefinition, FilterCriterion, LocalPreferences,
  OperacaoInternaCadastroFrame, OperacaoInternaEtdUnit, EditorCadastro,
  OpInternasTiposVendasView;

type
  TfrmOperacoesInternas = class(TfrmConsultaBase, IOperacoesInternasView)
    chkLixeira: TCheckBox;
    btnVincularTiposVendas: TSpeedButton;
    btnOperacaoPadrao: TSpeedButton;
    popMenuOperacaoPadrao: TPopupMenu;
    miNFCe: TMenuItem;
    miAjusteICMSST: TMenuItem;
    miAjusteEstoque: TMenuItem;
    miNfceComplementar: TMenuItem;
    procedure btnNovoAcoesClick(Sender: TObject);
    procedure btnAlterarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnVincularTiposVendasClick(Sender: TObject);
    procedure btnOperacaoPadraoClick(Sender: TObject);
    procedure miNFCeClick(Sender: TObject);
    procedure miAjusteICMSSTClick(Sender: TObject);
    procedure miAjusteEstoqueClick(Sender: TObject);
    procedure miNfceComplementarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure dbgDadosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FGridKeyDownAnterior: TKeyEvent;
    FVinculosLauncher: IOpInternasTiposVendasLauncher;
  public
    function AbrirEdicao(const AOperacao: OperacaoInternaEtd): Boolean;
    function AbrirInclusao: Boolean;
    procedure AtualizarIndicadoresPadrao;
    procedure AbrirVinculoTiposVendas(const AOperacaoInternaId: string);
    procedure ConfigurarTela(const ADefinition: INextDatasetDefinitionBase;
      const APresenter: TOperacoesInternasPresenter; const APreferences: ILocalPreferences;
      const ACriarEditor: TCriarEditorCadastroComandos;
      const AVinculosLauncher: IOpInternasTiposVendasLauncher);
  end;

implementation

{$R *.dfm}

uses
  System.Types, TipoOperacaoInternaPadraoEnumUnit;

procedure TfrmOperacoesInternas.ConfigurarTela(const ADefinition: INextDatasetDefinitionBase;
  const APresenter: TOperacoesInternasPresenter; const APreferences: ILocalPreferences;
  const ACriarEditor: TCriarEditorCadastroComandos;
  const AVinculosLauncher: IOpInternasTiposVendasLauncher);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador de Operações Internas não foi informado.');
  if ADefinition = nil then
    raise Exception.Create('A definição da consulta não foi informada.');
  if AVinculosLauncher = nil then
    raise Exception.Create('O lançador de vínculos com tipos de venda não foi informado.');

  FVinculosLauncher := AVinculosLauncher;

  Attach(ADefinition, 'Operações Internas');
  AssociarCriteriosAdicionais(
    function: TFilterCriteria
    begin
      Result := TOperacoesInternasQueryDefinition.CriterioAdicional(chkLixeira.Checked);
    end);
  ConfigurarCriacaoEditorAba(ACriarEditor);
  ConfigureFilters(ADefinition.FiltersDef, APreferences, ADefinition.DatasetId);

  RegistrarAcao(btnNovoAcoes);
  RegistrarAcao(btnAlterar, True);
  RegistrarAcao(btnExcluir, True);
  RegistrarAcao(btnVincularTiposVendas, True);
  RegistrarAcao(btnOperacaoPadrao, True);
  btnExcluir.Hint := 'Enviar para a lixeira';

  KeyPreview := True;
  OnKeyDown := FormKeyDown;
  FGridKeyDownAnterior := fraGrid.dbgDados.OnKeyDown;
  fraGrid.dbgDados.OnKeyDown := dbgDadosKeyDown;

  AssociarPresenter(APresenter);
end;

procedure TfrmOperacoesInternas.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (pcAbas.ActivePage = tsConsulta) and (Key = VK_INSERT) and btnNovoAcoes.Enabled then
  begin
    Key := 0;
    btnNovoAcoes.Click;
  end;
end;

procedure TfrmOperacoesInternas.dbgDadosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Assigned(FGridKeyDownAnterior) then
    FGridKeyDownAnterior(Sender, Key, Shift);

  if (Key = VK_RETURN) and btnAlterar.Enabled then
  begin
    Key := 0;
    btnAlterar.Click;
  end;
end;

procedure TfrmOperacoesInternas.btnNovoAcoesClick(Sender: TObject);
begin
  TOperacoesInternasPresenter(PresenterConsulta).SolicitarInclusao;
end;

procedure TfrmOperacoesInternas.btnAlterarClick(Sender: TObject);
begin
  TOperacoesInternasPresenter(PresenterConsulta).SolicitarEdicao;
end;

procedure TfrmOperacoesInternas.btnExcluirClick(Sender: TObject);
begin
  if not TOperacoesInternasPresenter(PresenterConsulta).EnviarParaLixeira then
    Exit;

  try
    RefreshResult();
  except
    btnPesquisar.Click;
  end;
end;

procedure TfrmOperacoesInternas.btnVincularTiposVendasClick(Sender: TObject);
begin
  TOperacoesInternasPresenter(PresenterConsulta).SolicitarVinculoTiposVendas;
end;

procedure TfrmOperacoesInternas.btnOperacaoPadraoClick(Sender: TObject);
var
  Posicao: TPoint;
begin
  if not TemRegistroCorrente then
    Exit;

  Posicao := btnOperacaoPadrao.ClientToScreen(Point(0, btnOperacaoPadrao.Height));
  popMenuOperacaoPadrao.Popup(Posicao.X, Posicao.Y);
end;

procedure TfrmOperacoesInternas.miNFCeClick(Sender: TObject);
begin
  TOperacoesInternasPresenter(PresenterConsulta).DefinirComoPadrao(toipNFCe);
end;

procedure TfrmOperacoesInternas.miAjusteICMSSTClick(Sender: TObject);
begin
  TOperacoesInternasPresenter(PresenterConsulta).DefinirComoPadrao(toipAjusteICMSST);
end;

procedure TfrmOperacoesInternas.miAjusteEstoqueClick(Sender: TObject);
begin
  TOperacoesInternasPresenter(PresenterConsulta).DefinirComoPadrao(toipAjusteEstoque);
end;

procedure TfrmOperacoesInternas.miNfceComplementarClick(Sender: TObject);
begin
  TOperacoesInternasPresenter(PresenterConsulta).DefinirComoPadrao(toipNFCeComplementar);
end;

procedure TfrmOperacoesInternas.AbrirVinculoTiposVendas(const AOperacaoInternaId: string);
begin
  FVinculosLauncher.AbrirPorOperacaoInterna(AOperacaoInternaId);
end;

procedure TfrmOperacoesInternas.AtualizarIndicadoresPadrao;
var
  Indice: Integer;
  Editor: TWinControl;
begin
  for Indice := 0 to TotalAbasCadastro - 1 do
  begin
    Editor := EditorAbaCadastro(Indice);
    if Editor is TfrmOperacaoInternaCadastroFrame then
      TfrmOperacaoInternaCadastroFrame(Editor).AtualizarIndicadorPadrao;
  end;
end;

function TfrmOperacoesInternas.AbrirEdicao(const AOperacao: OperacaoInternaEtd): Boolean;
var
  Id: string;
  PreparacaoFalhou: Boolean;
begin
  Result := False;
  Id := Trim(AOperacao.Id);
  if Id = '' then
    Exit;

  PreparacaoFalhou := False;
  Result := AbrirAbaPreparada(Id, 'Alterar - ' + AOperacao.Descricao,
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmOperacaoInternaCadastroFrame(AEditor).PrepararAlteracao(AOperacao);
      if not Result then
        PreparacaoFalhou := True;
    end);

  if Result then
    Exit;

  if PreparacaoFalhou then
    ShowWarning('Não foi possível carregar as empresas para a alteração.')
  else
    ShowError('Não foi possível iniciar a alteração da operação interna.');
end;

function TfrmOperacoesInternas.AbrirInclusao: Boolean;
var
  PreparacaoFalhou: Boolean;
begin
  PreparacaoFalhou := False;
  Result := AbrirAbaPreparada(ChaveAbaInclusao, 'Inclusão',
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmOperacaoInternaCadastroFrame(AEditor).PrepararInclusao;
      if not Result then
        PreparacaoFalhou := True;
    end);

  if Result then
    Exit;

  if PreparacaoFalhou then
    ShowWarning('Não foi possível carregar as empresas para a inclusão.')
  else
    ShowError('Não foi possível iniciar a inclusão da operação interna.');
end;

end.
