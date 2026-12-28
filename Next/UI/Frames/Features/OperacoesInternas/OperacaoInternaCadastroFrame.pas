unit OperacaoInternaCadastroFrame;

interface

uses
  System.SysUtils, System.Classes,
  Vcl.StdCtrls, CadastroEditorFrame, EditorCadastro,
  OperacoesInternasCadastroView, OperacoesInternasCadastroPresenter,
  OperacaoInternaEtdUnit, ValidationPanelFrame, EmpresaChecklistFrame;

type
  TfrmOperacaoInternaCadastroFrame = class(TfrmCadastroEditor, IOperacoesInternasCadastroView)
    lblCodigo: TLabel;
    edSeqId: TEdit;
    lbOpPadrao: TLabel;
    lblDescricao: TLabel;
    edDescricao: TEdit;
    lblEmpresas: TLabel;
    fraEmpresas: TfrmEmpresaChecklistFrame;
  private
    FRascunho: OperacaoInternaEtd;
    function GetPresenter: TOperacoesInternasCadastroPresenter;
    function AplicarCamposAoRascunho: Boolean;
    procedure LimparCampos;
    procedure LimparValidacao;
    property Presenter: TOperacoesInternasCadastroPresenter read GetPresenter;
  protected
    function Salvar: Boolean; override;
  public
    constructor Create(AOwner: TComponent; const AHost: IEditorCadastroHost); override;
    destructor Destroy; override;
    procedure ConfigurarPresenter(APresenter: TOperacoesInternasCadastroPresenter);
    function PrepararInclusao: Boolean;
    function PrepararAlteracao(const AOperacao: OperacaoInternaEtd): Boolean;
    procedure AtualizarIndicadorPadrao;
    function HasPendingChanges: Boolean; override;
    function TryFocus: Boolean; override;
  end;

implementation

{$R *.dfm}

uses
  OperacoesInternasView;

constructor TfrmOperacaoInternaCadastroFrame.Create(AOwner: TComponent; const AHost: IEditorCadastroHost);
begin
  inherited Create(AOwner, AHost);
  fraValidacao.Bind(edDescricao);
end;

destructor TfrmOperacaoInternaCadastroFrame.Destroy;
begin
  FreeAndNil(FRascunho);
  inherited;
end;

procedure TfrmOperacaoInternaCadastroFrame.ConfigurarPresenter(APresenter: TOperacoesInternasCadastroPresenter);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador do cadastro de Operações Internas não foi informado.');

  AssociarPresenter(APresenter);
end;

procedure TfrmOperacaoInternaCadastroFrame.LimparValidacao;
begin
  fraValidacao.Limpar;
end;

procedure TfrmOperacaoInternaCadastroFrame.LimparCampos;
begin
  edSeqId.Clear;
  lbOpPadrao.Caption := '';
  lbOpPadrao.Visible := False;
  edDescricao.Clear;
  fraEmpresas.Limpar;
end;

function TfrmOperacaoInternaCadastroFrame.PrepararInclusao: Boolean;
begin
  Result := False;

  FreeAndNil(FRascunho);
  LimparCampos;
  LimparValidacao;

  if not fraEmpresas.CarregarInclusao then
    Exit;

  FRascunho := OperacaoInternaEtd.Create;
  Result := True;
end;

function TfrmOperacaoInternaCadastroFrame.PrepararAlteracao(const AOperacao: OperacaoInternaEtd): Boolean;
var
  Copia: OperacaoInternaEtd;
begin
  Result := False;
  if AOperacao = nil then
    raise Exception.Create('A operação interna da alteração não foi informada.');

  Copia := OperacaoInternaEtd(AOperacao.Clone());
  try
    Copia.EmpresasId := Copy(AOperacao.EmpresasId, 0, Length(AOperacao.EmpresasId));
  except
    Copia.Free;
    raise;
  end;

  FreeAndNil(FRascunho);
  FRascunho := Copia;

  LimparCampos;
  LimparValidacao;

  if not fraEmpresas.CarregarAlteracao(FRascunho.EmpresasId) then
  begin
    FreeAndNil(FRascunho);
    LimparCampos;
    Exit;
  end;

  edSeqId.Text := IntToStr(FRascunho.SeqId);
  edDescricao.Text := FRascunho.Descricao;
  AtualizarIndicadorPadrao;
  Result := True;
end;

procedure TfrmOperacaoInternaCadastroFrame.AtualizarIndicadorPadrao;
var
  UsosTexto: string;
begin
  lbOpPadrao.Caption := '';
  lbOpPadrao.Visible := False;

  if (FRascunho = nil) or (Trim(FRascunho.Id) = '') or (Presenter = nil) then
    Exit;

  UsosTexto := FormatarUsosOperacaoInternaPadrao(Presenter.ObterUsosPadrao(FRascunho.Id));
  if UsosTexto <> '' then
  begin
    lbOpPadrao.Caption := '**Esta operação interna está configurada como padrão para ' + UsosTexto + '**';
    lbOpPadrao.Visible := True;
  end;
end;

function TfrmOperacaoInternaCadastroFrame.Salvar: Boolean;
begin
  Result := False;

  LimparValidacao;
  if not AplicarCamposAoRascunho then
    Exit;

  Result := Presenter.Salvar(FRascunho);
end;

function TfrmOperacaoInternaCadastroFrame.GetPresenter: TOperacoesInternasCadastroPresenter;
begin
  Result := TOperacoesInternasCadastroPresenter(PresenterCadastro);
end;

function TfrmOperacaoInternaCadastroFrame.AplicarCamposAoRascunho: Boolean;
begin
  Result := FRascunho <> nil;
  if not Result then
    Exit;

  FRascunho.Descricao := Trim(edDescricao.Text);
  FRascunho.EmpresasId := fraEmpresas.EmpresasSelecionadas;
end;

function TfrmOperacaoInternaCadastroFrame.HasPendingChanges: Boolean;
begin
  Result := FRascunho <> nil;
end;

function TfrmOperacaoInternaCadastroFrame.TryFocus: Boolean;
begin
  Result := fraValidacao.FocarPrimeiroErro;
  if Result then
    Exit;

  if edDescricao.CanFocus then
  begin
    edDescricao.SetFocus;
    Result := True;
  end;
end;

end.
