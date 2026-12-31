unit OperacaoInternaCadastroFrame;

interface

uses
  System.SysUtils, System.Classes,
  Vcl.StdCtrls, Vcl.ComCtrls, CadastroEditorFrame, EditorCadastro,
  OperacoesInternasCadastroView, OperacoesInternasCadastroPresenter,
  OperacaoInternaEtdUnit, OperacaoInternaTypesUnit, ValidationPanelFrame,
  EmpresaChecklistFrame;

type
  TfrmOperacaoInternaCadastroFrame = class(TfrmCadastroEditor, IOperacoesInternasCadastroView)
    pcSecoes: TPageControl;
    tsCadastro: TTabSheet;
    lblCodigo: TLabel;
    edSeqId: TEdit;
    lbOpPadrao: TLabel;
    lblDescricao: TLabel;
    edDescricao: TEdit;
    lblEmpresas: TLabel;
    fraEmpresas: TfrmEmpresaChecklistFrame;
    tsConfiguracoes: TTabSheet;
    lblSentido: TLabel;
    cbSentido: TComboBox;
    gbCreditoCusto: TGroupBox;
    lblCreditoRegular: TLabel;
    cbCreditoRegular: TComboBox;
    lblCreditoMonofasico: TLabel;
    cbCreditoMonofasico: TComboBox;
    procedure cbSentidoChange(Sender: TObject);
  private
    FRascunho: OperacaoInternaEtd;
    function GetPresenter: TOperacoesInternasCadastroPresenter;
    procedure CarregarOpcoesCombos;
    procedure SelecionarSentido(ASentido: SentidoOperacaoInterna);
    function ObterSentidoSelecionado: SentidoOperacaoInterna;
    procedure SelecionarPermissaoCredito(ACombo: TComboBox;
      AValor: PermissaoCreditoOperacaoInterna);
    function ObterPermissaoCredito(ACombo: TComboBox): PermissaoCreditoOperacaoInterna;
    procedure AtualizarVisibilidadeCredito;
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

const
  OPCOES_SENTIDO: array[0..2] of SentidoOperacaoInterna = (
    soiEntrada,
    soiSaida,
    soiNaoClassificada
  );
  OPCOES_PERMISSAO_CREDITO: array[0..2] of PermissaoCreditoOperacaoInterna = (
    pcoNaoPermite,
    pcoPermite,
    pcoNecessitaAvaliacao
  );

constructor TfrmOperacaoInternaCadastroFrame.Create(AOwner: TComponent;
  const AHost: IEditorCadastroHost);
begin
  inherited Create(AOwner, AHost);
  CarregarOpcoesCombos;
  fraValidacao.Bind(edDescricao);
  fraValidacao.Bind('Sentido', cbSentido, '');
  fraValidacao.Bind('CreditoRegular', cbCreditoRegular, '');
  fraValidacao.Bind('CreditoMonofasico', cbCreditoMonofasico, '');
  pcSecoes.ActivePage := tsCadastro;
end;

destructor TfrmOperacaoInternaCadastroFrame.Destroy;
begin
  FreeAndNil(FRascunho);
  inherited;
end;

procedure TfrmOperacaoInternaCadastroFrame.CarregarOpcoesCombos;
var
  I: Integer;
begin
  cbSentido.Items.Clear;
  for I := Low(OPCOES_SENTIDO) to High(OPCOES_SENTIDO) do
    cbSentido.Items.Add(SentidoOperacaoInternaDescricao(OPCOES_SENTIDO[I]));

  cbCreditoRegular.Items.Clear;
  cbCreditoMonofasico.Items.Clear;
  for I := Low(OPCOES_PERMISSAO_CREDITO) to High(OPCOES_PERMISSAO_CREDITO) do
  begin
    cbCreditoRegular.Items.Add(
      PermissaoCreditoOperacaoInternaDescricao(OPCOES_PERMISSAO_CREDITO[I]));
    cbCreditoMonofasico.Items.Add(
      PermissaoCreditoOperacaoInternaDescricao(OPCOES_PERMISSAO_CREDITO[I]));
  end;
end;

procedure TfrmOperacaoInternaCadastroFrame.SelecionarSentido(ASentido: SentidoOperacaoInterna);
var
  I: Integer;
begin
  for I := Low(OPCOES_SENTIDO) to High(OPCOES_SENTIDO) do
    if OPCOES_SENTIDO[I] = ASentido then
    begin
      cbSentido.ItemIndex := I;
      Exit;
    end;

  cbSentido.ItemIndex := -1;
end;

function TfrmOperacaoInternaCadastroFrame.ObterSentidoSelecionado: SentidoOperacaoInterna;
begin
  if (cbSentido.ItemIndex >= Low(OPCOES_SENTIDO)) and
     (cbSentido.ItemIndex <= High(OPCOES_SENTIDO)) then
    Result := OPCOES_SENTIDO[cbSentido.ItemIndex]
  else
    Result := soiNaoInformado;
end;

procedure TfrmOperacaoInternaCadastroFrame.SelecionarPermissaoCredito(ACombo: TComboBox;
  AValor: PermissaoCreditoOperacaoInterna);
var
  I: Integer;
begin
  for I := Low(OPCOES_PERMISSAO_CREDITO) to High(OPCOES_PERMISSAO_CREDITO) do
    if OPCOES_PERMISSAO_CREDITO[I] = AValor then
    begin
      ACombo.ItemIndex := I;
      Exit;
    end;

  ACombo.ItemIndex := -1;
end;

function TfrmOperacaoInternaCadastroFrame.ObterPermissaoCredito(
  ACombo: TComboBox): PermissaoCreditoOperacaoInterna;
begin
  if (ACombo.ItemIndex >= Low(OPCOES_PERMISSAO_CREDITO)) and
     (ACombo.ItemIndex <= High(OPCOES_PERMISSAO_CREDITO)) then
    Result := OPCOES_PERMISSAO_CREDITO[ACombo.ItemIndex]
  else
    raise Exception.Create('A permissão de crédito selecionada é inválida.');
end;

procedure TfrmOperacaoInternaCadastroFrame.AtualizarVisibilidadeCredito;
begin
  gbCreditoCusto.Visible :=
    SentidoOperacaoInternaPermiteConfiguracaoCredito(ObterSentidoSelecionado);
end;

procedure TfrmOperacaoInternaCadastroFrame.cbSentidoChange(Sender: TObject);
begin
  AtualizarVisibilidadeCredito;
end;

procedure TfrmOperacaoInternaCadastroFrame.ConfigurarPresenter(
  APresenter: TOperacoesInternasCadastroPresenter);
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
  cbSentido.ItemIndex := -1;
  SelecionarPermissaoCredito(cbCreditoRegular, CREDITO_REGULAR_OP_INTERNA_PADRAO);
  SelecionarPermissaoCredito(cbCreditoMonofasico, CREDITO_MONOFASICO_OP_INTERNA_PADRAO);
  gbCreditoCusto.Visible := False;
  pcSecoes.ActivePage := tsCadastro;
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

function TfrmOperacaoInternaCadastroFrame.PrepararAlteracao(
  const AOperacao: OperacaoInternaEtd): Boolean;
begin
  Result := False;
  if AOperacao = nil then
    raise Exception.Create('A operação interna da alteração não foi informada.');

  FreeAndNil(FRascunho);
  FRascunho := OperacaoInternaEtd(AOperacao.Clone());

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
  SelecionarSentido(FRascunho.Sentido);
  SelecionarPermissaoCredito(cbCreditoRegular,
    FRascunho.ConfiguracaoCusto.CreditoRegularEfetivo);
  SelecionarPermissaoCredito(cbCreditoMonofasico,
    FRascunho.ConfiguracaoCusto.CreditoMonofasicoEfetivo);
  AtualizarVisibilidadeCredito;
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
  FRascunho.Sentido := ObterSentidoSelecionado;
  if SentidoOperacaoInternaPermiteConfiguracaoCredito(FRascunho.Sentido) then
    FRascunho.ConfiguracaoCusto := ConfiguracaoCustoOperacaoInterna.Create(
      PermissaoCreditoNullable.Create(ObterPermissaoCredito(cbCreditoRegular)),
      PermissaoCreditoNullable.Create(ObterPermissaoCredito(cbCreditoMonofasico))
    )
  else
    FRascunho.ConfiguracaoCusto := ConfiguracaoCustoOperacaoInterna.Vazia;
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

  pcSecoes.ActivePage := tsCadastro;
  if edDescricao.CanFocus then
  begin
    edDescricao.SetFocus;
    Result := True;
  end;
end;

end.
