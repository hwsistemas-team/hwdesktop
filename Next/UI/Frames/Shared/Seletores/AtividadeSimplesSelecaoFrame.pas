unit AtividadeSimplesSelecaoFrame;

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls,
  Vcl.Buttons, Vcl.ExtCtrls, AtividadeSimplesSelecaoOption,
  DateTimeServiceUnit;

type
  TfrmAtividadeSimplesSelecaoFrame = class(TFrame)
    pnTop: TPanel;
    btTodas: TSpeedButton;
    cbAtividade: TComboBox;
    pnInfo: TPanel;
    lblInfo: TLabel;
    procedure btTodasClick(Sender: TObject);
  private
    FOpcoes: TAtividadeSimplesSelecaoOptions;
    // Referencia gerenciada pela composicao: o frame nunca a libera.
    FCarregar: TCarregarAtividadeSimplesSelecao;
    FDataReferencia: TDate;
    FRegraFiscalId: string;
    FCodigoForaDaLista: string;
    FSilencioso: Boolean;
    function IndiceDoCodigo(const ACodigo: string): Integer;
    function CodigoNaLista: string;
    procedure AtualizarRotulo(ADataUsada: TDate; const AMensagem: string);
    procedure AjustarAlturaInfo;
    procedure Recarregar;
  public
    procedure ConfigurarCarregamento(
      const ACarregar: TCarregarAtividadeSimplesSelecao);
    function Carregar(ADataReferencia: TDate;
      const ARegraFiscalId, ACodigoAtual: string): Boolean;
    function CodigoSelecionado: string;
    function TemSelecao: Boolean;
    function ControleEdicao: TWinControl;
    procedure Limpar;
  end;

implementation

{$R *.dfm}

function TfrmAtividadeSimplesSelecaoFrame.IndiceDoCodigo(
  const ACodigo: string): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to High(FOpcoes) do
    if FOpcoes[I].Codigo = ACodigo then
      Exit(I + 1);
end;

function TfrmAtividadeSimplesSelecaoFrame.CodigoNaLista: string;
begin
  Result := '';
  if (cbAtividade.ItemIndex > 0) and
    (cbAtividade.ItemIndex <= Length(FOpcoes)) then
    Result := FOpcoes[cbAtividade.ItemIndex - 1].Codigo;
end;

procedure TfrmAtividadeSimplesSelecaoFrame.ConfigurarCarregamento(
  const ACarregar: TCarregarAtividadeSimplesSelecao);
begin
  FCarregar := ACarregar;
end;

function TfrmAtividadeSimplesSelecaoFrame.Carregar(ADataReferencia: TDate;
  const ARegraFiscalId, ACodigoAtual: string): Boolean;
var
  Opcoes: TAtividadeSimplesSelecaoOptions;
  DataUsada: TDate;
  Mensagem: string;
  Codigo: string;
  I: Integer;
begin
  Result := False;
  if not Assigned(FCarregar) then
    Exit;

  FDataReferencia := ADataReferencia;
  FRegraFiscalId := ARegraFiscalId;
  Codigo := Trim(ACodigoAtual);
  FCodigoForaDaLista := '';

  FSilencioso := True;
  try
    cbAtividade.Items.Clear;
    cbAtividade.ItemIndex := -1;
    cbAtividade.Items.Add('Sem atividade');
    SetLength(FOpcoes, 0);

    Mensagem := FCarregar(FDataReferencia, FRegraFiscalId, btTodas.Down,
      Opcoes, DataUsada);
    if Mensagem <> '' then
    begin
      if Codigo <> '' then
      begin
        FCodigoForaDaLista := Codigo;
        cbAtividade.Items.Add(FCodigoForaDaLista + ' - (fora da lista)');
        cbAtividade.ItemIndex := cbAtividade.Items.Count - 1;
      end
      else
        cbAtividade.ItemIndex := 0;
      AtualizarRotulo(DataUsada, Mensagem);
      Exit(True);
    end;

    FOpcoes := Copy(Opcoes, 0, Length(Opcoes));

    cbAtividade.Items.BeginUpdate;
    try
      for I := 0 to High(FOpcoes) do
        cbAtividade.Items.Add(FOpcoes[I].Texto);

      if (Codigo <> '') and (IndiceDoCodigo(Codigo) < 0) then
      begin
        FCodigoForaDaLista := Codigo;
        cbAtividade.Items.Add(FCodigoForaDaLista + ' - (fora da lista)');
      end;
    finally
      cbAtividade.Items.EndUpdate;
    end;

    if Codigo = '' then
      cbAtividade.ItemIndex := 0
    else if FCodigoForaDaLista <> '' then
      cbAtividade.ItemIndex := cbAtividade.Items.Count - 1
    else
      cbAtividade.ItemIndex := IndiceDoCodigo(Codigo);

    AtualizarRotulo(DataUsada, '');
    Result := True;
  finally
    FSilencioso := False;
  end;
end;

procedure TfrmAtividadeSimplesSelecaoFrame.AtualizarRotulo(ADataUsada: TDate;
  const AMensagem: string);
var
  Data: string;
begin
  Data := DateService.ParseLocal(ADataUsada);
  // O AutoSize encolhe o rotulo; a medicao parte da largura do painel.
  lblInfo.Width := pnInfo.ClientWidth;
  if AMensagem <> '' then
    lblInfo.Caption := 'Data de referência: ' + Data + '.' + sLineBreak + AMensagem
  else if Length(FOpcoes) = 0 then
    lblInfo.Caption := 'Sem atividades do Simples vigentes em ' + Data
  else if btTodas.Down then
    lblInfo.Caption := 'Todas as atividades vigentes em ' + Data
  else
    lblInfo.Caption := 'Atividades vigentes em ' + Data;
  lblInfo.Visible := True;
  AjustarAlturaInfo;
end;

procedure TfrmAtividadeSimplesSelecaoFrame.AjustarAlturaInfo;
begin
  pnInfo.Height := lblInfo.Height;
  Height := pnTop.Height + pnInfo.Height;
end;

function TfrmAtividadeSimplesSelecaoFrame.CodigoSelecionado: string;
begin
  if (FCodigoForaDaLista <> '') and
    (cbAtividade.ItemIndex = cbAtividade.Items.Count - 1) then
    Result := FCodigoForaDaLista
  else
    Result := CodigoNaLista;
end;

function TfrmAtividadeSimplesSelecaoFrame.TemSelecao: Boolean;
begin
  Result := CodigoSelecionado <> '';
end;

function TfrmAtividadeSimplesSelecaoFrame.ControleEdicao: TWinControl;
begin
  Result := cbAtividade;
end;

procedure TfrmAtividadeSimplesSelecaoFrame.Limpar;
begin
  FSilencioso := True;
  try
    cbAtividade.Items.Clear;
    cbAtividade.ItemIndex := -1;
    SetLength(FOpcoes, 0);
    FCodigoForaDaLista := '';
    FDataReferencia := 0;
    FRegraFiscalId := '';
    btTodas.Down := False;
    lblInfo.Caption := '';
    lblInfo.Visible := False;
    AjustarAlturaInfo;
  finally
    FSilencioso := False;
  end;
end;

procedure TfrmAtividadeSimplesSelecaoFrame.Recarregar;
var
  Codigo: string;
begin
  Codigo := CodigoSelecionado;
  Carregar(FDataReferencia, FRegraFiscalId, Codigo);
end;

procedure TfrmAtividadeSimplesSelecaoFrame.btTodasClick(Sender: TObject);
begin
  if not FSilencioso then
    Recarregar;
end;

end.
