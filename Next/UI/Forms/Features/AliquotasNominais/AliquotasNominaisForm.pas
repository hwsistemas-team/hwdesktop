unit AliquotasNominaisForm;

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.ImageList,
  Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.Buttons, Vcl.Menus, Vcl.ImgList,
  Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.DBCtrls, Data.DB,
  ConsultaBaseForm, DataGridFrame, FilterFrame, NextDatasetDefinition, LocalPreferences,
  EditorCadastro, AliquotasNominaisView, AliquotasNominaisPresenter;

type
  TfrmAliquotasNominais = class(TfrmConsultaBase, IAliquotasNominaisView)
    btnRevisar: TSpeedButton;
    btnSincronizarComAPI1: TMenuItem;
    procedure btnNovoAcoesClick(Sender: TObject);
    procedure btnAlterarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnRevisarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure dbgDadosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnSincronizarComAPI1Click(Sender: TObject);
  private
    FGridKeyDownAnterior: TKeyEvent;
    function Apresentador: TAliquotasNominaisPresenter;
    procedure AtualizarConsulta;
  public
    function AbrirInclusao: Boolean;
    function AbrirEdicao(const AId, ATitulo: string): Boolean;
    procedure ConfigurarTela(const ADefinition: INextDatasetDefinitionBase;
      const APresenter: TAliquotasNominaisPresenter; const APreferences: ILocalPreferences;
      const ACriarEditor: TCriarEditorCadastroComandos);
  end;

implementation

{$R *.dfm}

uses
  AliquotaNominalCadastroFrame;

procedure TfrmAliquotasNominais.ConfigurarTela(const ADefinition: INextDatasetDefinitionBase;
  const APresenter: TAliquotasNominaisPresenter; const APreferences: ILocalPreferences;
  const ACriarEditor: TCriarEditorCadastroComandos);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador de Alíquotas Nominais não foi informado.');
  if ADefinition = nil then
    raise Exception.Create('A definição da consulta não foi informada.');

  Attach(ADefinition, 'Alíquotas Nominais do IBS e CBS');
  ConfigurarCriacaoEditorAba(ACriarEditor);
  ConfigureFilters(ADefinition.FiltersDef, APreferences, ADefinition.DatasetId);

  RegistrarAcao(btnNovoAcoes);
  // A sincronização não depende de linha selecionada: fica disponível com a grade vazia.
  RegistrarAcao(btnSincronizarComAPI1);
  RegistrarAcao(btnAlterar, True);
  RegistrarAcao(btnExcluir, True);
  RegistrarAcao(btnRevisar, True);

  KeyPreview := True;
  OnKeyDown := FormKeyDown;
  FGridKeyDownAnterior := fraGrid.dbgDados.OnKeyDown;
  fraGrid.dbgDados.OnKeyDown := dbgDadosKeyDown;

  AssociarPresenter(APresenter);
end;

function TfrmAliquotasNominais.Apresentador: TAliquotasNominaisPresenter;
begin
  Result := TAliquotasNominaisPresenter(PresenterConsulta);
end;

procedure TfrmAliquotasNominais.AtualizarConsulta;
begin
  try
    RefreshResult();
  except
    btnPesquisar.Click;
  end;
end;

procedure TfrmAliquotasNominais.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (pcAbas.ActivePage = tsConsulta) and (Key = VK_INSERT) and btnNovoAcoes.Enabled then
  begin
    Key := 0;
    btnNovoAcoes.Click;
  end;
end;

procedure TfrmAliquotasNominais.dbgDadosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Assigned(FGridKeyDownAnterior) then
    FGridKeyDownAnterior(Sender, Key, Shift);

  if (Key = VK_RETURN) and btnAlterar.Enabled then
  begin
    Key := 0;
    btnAlterar.Click;
  end;
end;

procedure TfrmAliquotasNominais.btnNovoAcoesClick(Sender: TObject);
begin
  Apresentador.SolicitarInclusao;
end;

procedure TfrmAliquotasNominais.btnSincronizarComAPI1Click(Sender: TObject);
begin
  if Apresentador.Sincronizar then
    AtualizarConsulta;
end;

procedure TfrmAliquotasNominais.btnAlterarClick(Sender: TObject);
begin
  Apresentador.SolicitarEdicao;
end;

procedure TfrmAliquotasNominais.btnExcluirClick(Sender: TObject);
begin
  if Apresentador.Excluir then
    AtualizarConsulta;
end;

procedure TfrmAliquotasNominais.btnRevisarClick(Sender: TObject);
begin
  if Apresentador.Revisar then
    AtualizarConsulta;
end;

function TfrmAliquotasNominais.AbrirInclusao: Boolean;
var
  PreparacaoFalhou: Boolean;
begin
  PreparacaoFalhou := False;
  Result := AbrirAbaPreparada(ChaveAbaInclusao, 'Inclusão',
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmAliquotaNominalCadastroFrame(AEditor).PrepararAbaInclusao;
      if not Result then
        PreparacaoFalhou := True;
    end);

  // A falha de preparação já foi informada pelo apresentador do editor.
  if (not Result) and (not PreparacaoFalhou) then
    ShowError('Não foi possível iniciar a inclusão da alíquota nominal.');
end;

function TfrmAliquotasNominais.AbrirEdicao(const AId, ATitulo: string): Boolean;
var
  PreparacaoFalhou: Boolean;
begin
  PreparacaoFalhou := False;
  Result := AbrirAbaPreparada(AId, 'Alterar - ' + ATitulo,
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmAliquotaNominalCadastroFrame(AEditor).PrepararAbaAlteracao(AId);
      if not Result then
        PreparacaoFalhou := True;
    end);

  if (not Result) and (not PreparacaoFalhou) then
    ShowError('Não foi possível iniciar a alteração da alíquota nominal.');
end;

end.
