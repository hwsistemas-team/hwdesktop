unit ClassificacaoTributariaSelecaoFrame;

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls,
  Vcl.Mask, Vcl.Buttons, Vcl.Graphics, ClassificacaoTributariaSelecaoOption,
  DateTimeServiceUnit, Vcl.ExtCtrls, NextDialogs;

type
  TfrmClassificacaoTributariaSelecaoFrame = class(TFrame)
    edCodigo: TMaskEdit;
    cbDescricao: TComboBox;
    btDetalhes: TSpeedButton;
    lblVigencia: TLabel;
    pnVigencia: TPanel;
    pnTop: TPanel;
    procedure edCodigoExit(Sender: TObject);
    procedure cbDescricaoChange(Sender: TObject);
    procedure btDetalhesClick(Sender: TObject);
  private
    // Opcoes na mesma ordem dos itens exibidos; a vigencia acompanha a selecao.
    FOpcoes: TClassificacaoTributariaSelecaoOptions;
    // Referencia gerenciada pela composicao: o seletor nunca a libera.
    FCarregar: TCarregarClassificacaoTributariaSelecao;
    FSilencioso: Boolean;
    FCodigoNotificado: string;
    // O codigo gravado e aceito como esta: a lista filtra tratamento e tipo e nao condena o vinculo salvo.
    FCodigoCarregado: string;
    FOnSelecaoAlterada: TNotifyEvent;
    FOnSaiu: TNotifyEvent;
    FConsultarDetalhes: TConsultarDetalhesClassificacao;
    FDataReferencia: TDate;
    function CodigoEditado: string;
    function IndiceDoCodigo(const ACodigo: string): Integer;
    procedure AtualizarVigencia;
    procedure NotificarSelecao;
    function TextoVigencia(const AOpcao: TClassificacaoTributariaSelecaoOption): string;
  public
    procedure ConfigurarCarregamento(const ACarregar: TCarregarClassificacaoTributariaSelecao);
    // Uma classificacao fora da lista devolve True com o codigo digitado preservado, como no cadastro legado.
    function Carregar(const ACodigoAtual: string): Boolean;
    // Indica se o codigo atual corresponde a uma opcao carregada.
    function TemSelecao: Boolean;
    function CodigoSelecionado: string;
    function DescricaoSelecionada: string;
    function OpcaoSelecionada: TClassificacaoTributariaSelecaoOption;
    function TextoSelecionado: string;
    procedure Limpar;
    // Controle que recebe o foco e o vinculo do painel de validacao.
    function ControleEdicao: TWinControl;
    // Liga o botao de detalhes; sem consulta o botao permanece oculto.
    procedure ConfigurarDetalhes(const AConsultar: TConsultarDetalhesClassificacao);
    // Data da consulta de detalhes, capturada na preparacao do cadastro.
    procedure ConfigurarDataReferencia(AData: TDate);
    // Notifica apenas a mudanca feita pelo usuario; a carga e a limpeza nao notificam.
    property OnSelecaoAlterada: TNotifyEvent read FOnSelecaoAlterada write FOnSelecaoAlterada;
    property OnSaiu: TNotifyEvent read FOnSaiu write FOnSaiu;
  end;

implementation

{$R *.dfm}

function TfrmClassificacaoTributariaSelecaoFrame.CodigoEditado: string;
var
  Caractere: Char;
begin
  Result := '';
  for Caractere in edCodigo.EditText do
    if CharInSet(Caractere, ['0'..'9']) then
      Result := Result + Caractere;
end;

function TfrmClassificacaoTributariaSelecaoFrame.IndiceDoCodigo(const ACodigo: string): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to High(FOpcoes) do
    if FOpcoes[I].Codigo = ACodigo then
      Exit(I);
end;

procedure TfrmClassificacaoTributariaSelecaoFrame.ConfigurarCarregamento(
  const ACarregar: TCarregarClassificacaoTributariaSelecao);
begin
  FCarregar := ACarregar;
end;

function TfrmClassificacaoTributariaSelecaoFrame.Carregar(const ACodigoAtual: string): Boolean;
var
  Opcoes: TClassificacaoTributariaSelecaoOptions;
  I: Integer;
begin
  Result := False;

  // A falha nao deixa opcoes parciais nem a selecao da preparacao anterior.
  Limpar;
  if not Assigned(FCarregar) then
    Exit;
  if not FCarregar(ACodigoAtual, Opcoes) then
    Exit;

  FSilencioso := True;
  try
    FOpcoes := Copy(Opcoes, 0, Length(Opcoes));

    cbDescricao.Items.BeginUpdate;
    try
      for I := 0 to High(FOpcoes) do
        cbDescricao.Items.Add(FOpcoes[I].Texto);
    finally
      cbDescricao.Items.EndUpdate;
    end;

    edCodigo.Text := Trim(ACodigoAtual);
    FCodigoNotificado := Trim(ACodigoAtual);
    FCodigoCarregado := Trim(ACodigoAtual);

    if Trim(ACodigoAtual) <> '' then
      cbDescricao.ItemIndex := IndiceDoCodigo(Trim(ACodigoAtual));

    AtualizarVigencia;
    Result := True;
  finally
    FSilencioso := False;
  end;
end;

function TfrmClassificacaoTributariaSelecaoFrame.ControleEdicao: TWinControl;
begin
  Result := edCodigo;
end;

function TfrmClassificacaoTributariaSelecaoFrame.TemSelecao: Boolean;
begin
  Result := (cbDescricao.ItemIndex >= 0) and (cbDescricao.ItemIndex <= High(FOpcoes));
end;

function TfrmClassificacaoTributariaSelecaoFrame.CodigoSelecionado: string;
begin
  if TemSelecao then
    Result := FOpcoes[cbDescricao.ItemIndex].Codigo
  else
    Result := CodigoEditado;
end;

function TfrmClassificacaoTributariaSelecaoFrame.DescricaoSelecionada: string;
begin
  Result := '';
  if (cbDescricao.ItemIndex >= 0) and (cbDescricao.ItemIndex <= High(FOpcoes)) then
    Result := FOpcoes[cbDescricao.ItemIndex].Descricao;
end;

function TfrmClassificacaoTributariaSelecaoFrame.OpcaoSelecionada:
  TClassificacaoTributariaSelecaoOption;
begin
  Result := Default(TClassificacaoTributariaSelecaoOption);
  if (cbDescricao.ItemIndex >= 0) and (cbDescricao.ItemIndex <= High(FOpcoes)) then
    Result := FOpcoes[cbDescricao.ItemIndex];
end;

function TfrmClassificacaoTributariaSelecaoFrame.TextoSelecionado: string;
begin
  Result := '';
  if (cbDescricao.ItemIndex >= 0) and (cbDescricao.ItemIndex <= High(FOpcoes)) then
    Result := FOpcoes[cbDescricao.ItemIndex].Texto;
end;

procedure TfrmClassificacaoTributariaSelecaoFrame.Limpar;
var
  Anterior: Boolean;
begin
  Anterior := FSilencioso;
  FSilencioso := True;
  try
    cbDescricao.Items.Clear;
    cbDescricao.ItemIndex := -1;
    edCodigo.Clear;
    SetLength(FOpcoes, 0);
    FCodigoNotificado := '';
    FCodigoCarregado := '';
    lblVigencia.Caption := '';
    lblVigencia.Visible := False;
  finally
    FSilencioso := Anterior;
  end;
end;

procedure TfrmClassificacaoTributariaSelecaoFrame.AtualizarVigencia;
begin
  if (cbDescricao.ItemIndex >= 0) and (cbDescricao.ItemIndex <= High(FOpcoes)) then
  begin
    lblVigencia.Caption := TextoVigencia(FOpcoes[cbDescricao.ItemIndex]);
    lblVigencia.Visible := True;
  end
  else if (Length(CodigoEditado) = 6) and (CodigoEditado <> FCodigoCarregado) then
  begin
    lblVigencia.Caption := 'Classificação não encontrada';
    lblVigencia.Visible := True;
  end
  else
  begin
    lblVigencia.Caption := '';
    lblVigencia.Visible := False;
  end;
end;

procedure TfrmClassificacaoTributariaSelecaoFrame.NotificarSelecao;
begin
  if FSilencioso then
    Exit;

  FCodigoNotificado := CodigoSelecionado;
  if Assigned(FOnSelecaoAlterada) then
    FOnSelecaoAlterada(Self);
end;

function TfrmClassificacaoTributariaSelecaoFrame.TextoVigencia(
  const AOpcao: TClassificacaoTributariaSelecaoOption): string;
begin
  if AOpcao.TemFimVigencia then
    Result := Format('Vigência: De %s até %s',
      [DateService.ParseLocal(AOpcao.InicioVigencia), DateService.ParseLocal(AOpcao.FimVigencia)])
  else
    Result := Format('Início Vigência: %s', [DateService.ParseLocal(AOpcao.InicioVigencia)]);
end;

procedure TfrmClassificacaoTributariaSelecaoFrame.edCodigoExit(Sender: TObject);
begin
  if FSilencioso then
    Exit;

  cbDescricao.ItemIndex := IndiceDoCodigo(CodigoEditado);
  AtualizarVigencia;

  if Assigned(FOnSaiu) then
    FOnSaiu(Self);

  if CodigoSelecionado <> FCodigoNotificado then
    NotificarSelecao;
end;

procedure TfrmClassificacaoTributariaSelecaoFrame.cbDescricaoChange(Sender: TObject);
begin
  if FSilencioso then
    Exit;

  if (cbDescricao.ItemIndex >= 0) and (cbDescricao.ItemIndex <= High(FOpcoes)) then
    edCodigo.Text := FOpcoes[cbDescricao.ItemIndex].Codigo;

  AtualizarVigencia;
  NotificarSelecao;
end;

procedure TfrmClassificacaoTributariaSelecaoFrame.ConfigurarDetalhes(
  const AConsultar: TConsultarDetalhesClassificacao);
begin
  FConsultarDetalhes := AConsultar;
  btDetalhes.Visible := Assigned(FConsultarDetalhes);
end;

procedure TfrmClassificacaoTributariaSelecaoFrame.ConfigurarDataReferencia(AData: TDate);
begin
  FDataReferencia := AData;
end;

procedure TfrmClassificacaoTributariaSelecaoFrame.btDetalhesClick(Sender: TObject);
var
  Texto: string;
begin
  if not Assigned(FConsultarDetalhes) then
    Exit;

  if not TemSelecao then
  begin
    TNextDialogs.ShowInformation('Selecione uma classificação para visualizar os detalhes.');
    Exit;
  end;

  try
    Texto := FConsultarDetalhes(FOpcoes[cbDescricao.ItemIndex].Codigo, FDataReferencia);
    if Texto = '' then
      TNextDialogs.ShowInformation('A classificação não foi encontrada.')
    else
      TNextDialogs.ShowInformation('Detalhes da Classificação Tributária' + sLineBreak + sLineBreak + Texto);
  except
    TNextDialogs.ShowError('Não foi possível obter os detalhes da classificação.');
  end;
end;

end.
