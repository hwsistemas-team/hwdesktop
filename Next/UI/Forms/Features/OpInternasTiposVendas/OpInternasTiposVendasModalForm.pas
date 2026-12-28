unit OpInternasTiposVendasModalForm;

interface

uses
  System.SysUtils, System.Classes,
  Vcl.Controls, Vcl.Forms, Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.CheckLst,
  ValidationPanelFrame, ValidationEntityOutputUnit,
  OpInternasTiposVendasView, OpInternasTiposVendasPresenter;

type
  TfrmOpInternasTiposVendasModal = class(TForm, IOpInternasTiposVendasView)
    pnConteudo: TPanel;
    lblOrigem: TLabel;
    edOrigem: TEdit;
    lblLista: TLabel;
    clbItens: TCheckListBox;
    fraValidacao: TfrmValidationPanelFrame;
    pnRodape: TPanel;
    btnSalvar: TButton;
    btnCancelar: TButton;
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
  private
    FPresenter: TOpInternasTiposVendasPresenter;
    FItens: TVinculoOpInternaTipoVendaItems;
    function ColetarSelecionados: TVinculoOpInternaTipoVendaItems;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure ConfigurarPresenter(APresenter: TOpInternasTiposVendasPresenter);
    procedure ExibirDados(const ATituloOrigem, ADescricaoOrigem, ATituloLista: string;
      const AItens: TVinculoOpInternaTipoVendaItems);
    procedure ShowValidation(const AValidacao: ValidationEntityOutput);
    procedure ShowInformation(const AMessage: string);
    procedure ShowWarning(const AMessage: string);
    procedure ShowError(const AMessage: string);
    function ShowDangerQuestion(const AMessage: string): Boolean;
    function ShowQuestion(const AMessage: string): Boolean;
    procedure StartWaiting(const AMensagem: string = '');
    procedure LogWaiting(const AMensagem: string);
    procedure EndWaiting;
  end;

implementation

{$R *.dfm}

uses
  NextDialogs;

constructor TfrmOpInternasTiposVendasModal.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  fraValidacao.Bind('OpInternaId', edOrigem, 'Operação Interna');
  fraValidacao.Bind('CodTpVenda', edOrigem, 'Tipo de Venda');
  fraValidacao.Bind('TipoTpVenda', edOrigem, 'Tipo de Venda');
end;

destructor TfrmOpInternasTiposVendasModal.Destroy;
begin
  FreeAndNil(FPresenter);
  inherited;
end;

procedure TfrmOpInternasTiposVendasModal.ConfigurarPresenter(APresenter: TOpInternasTiposVendasPresenter);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador de vínculos não foi informado.');

  FPresenter := APresenter;
end;

procedure TfrmOpInternasTiposVendasModal.ExibirDados(
  const ATituloOrigem, ADescricaoOrigem, ATituloLista: string;
  const AItens: TVinculoOpInternaTipoVendaItems);
var
  I: Integer;
begin
  fraValidacao.Limpar;
  lblOrigem.Caption := ATituloOrigem;
  edOrigem.Text := ADescricaoOrigem;
  lblLista.Caption := ATituloLista;

  FItens := Copy(AItens, 0, Length(AItens));
  clbItens.Items.BeginUpdate;
  try
    clbItens.Items.Clear;
    for I := Low(FItens) to High(FItens) do
    begin
      clbItens.Items.Add(FItens[I].RotuloExibicao);
      clbItens.Checked[I] := FItens[I].Marcado;
    end;
  finally
    clbItens.Items.EndUpdate;
  end;
end;

function TfrmOpInternasTiposVendasModal.ColetarSelecionados: TVinculoOpInternaTipoVendaItems;
var
  I: Integer;
  Count: Integer;
begin
  SetLength(Result, Length(FItens));
  Count := 0;
  for I := Low(FItens) to High(FItens) do
    if (I < clbItens.Items.Count) and clbItens.Checked[I] then
    begin
      Result[Count] := FItens[I];
      Result[Count].Marcado := True;
      Inc(Count);
    end;
  SetLength(Result, Count);
end;

procedure TfrmOpInternasTiposVendasModal.btnSalvarClick(Sender: TObject);
begin
  if FPresenter = nil then
    Exit;

  fraValidacao.Limpar;
  if FPresenter.Salvar(ColetarSelecionados) then
    ModalResult := mrOk;
end;

procedure TfrmOpInternasTiposVendasModal.btnCancelarClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TfrmOpInternasTiposVendasModal.ShowValidation(const AValidacao: ValidationEntityOutput);
begin
  fraValidacao.ExibirValidacao(AValidacao);
end;

procedure TfrmOpInternasTiposVendasModal.ShowInformation(const AMessage: string);
begin
  TNextDialogs.ShowInformation(AMessage);
end;

procedure TfrmOpInternasTiposVendasModal.ShowWarning(const AMessage: string);
begin
  TNextDialogs.ShowWarning(AMessage);
end;

procedure TfrmOpInternasTiposVendasModal.ShowError(const AMessage: string);
begin
  TNextDialogs.ShowError(AMessage);
end;

function TfrmOpInternasTiposVendasModal.ShowDangerQuestion(const AMessage: string): Boolean;
begin
  Result := TNextDialogs.ShowDangerQuestion(AMessage);
end;

function TfrmOpInternasTiposVendasModal.ShowQuestion(const AMessage: string): Boolean;
begin
  Result := TNextDialogs.ShowQuestion(AMessage);
end;

procedure TfrmOpInternasTiposVendasModal.StartWaiting(const AMensagem: string);
begin
end;

procedure TfrmOpInternasTiposVendasModal.LogWaiting(const AMensagem: string);
begin
end;

procedure TfrmOpInternasTiposVendasModal.EndWaiting;
begin
end;

end.
