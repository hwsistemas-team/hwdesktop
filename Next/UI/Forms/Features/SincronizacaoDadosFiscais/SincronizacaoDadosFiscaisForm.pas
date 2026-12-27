unit SincronizacaoDadosFiscaisForm;

interface

uses
  System.Classes, Vcl.Controls, Vcl.Forms, Vcl.ExtCtrls, Vcl.StdCtrls,
  Vcl.ComCtrls, Vcl.Samples.Gauges,
  IProgressObserverUnit,
  AtualizacaoCalculadoraModelUnit,
  ObterArquivosFiscaisModificadosUseCaseUnit,
  ISincronizarDadosFiscaisUseCaseUnit,
  ISincronizarCalculadoraUseCaseUnit;

type
  TfrmSincronizacaoDadosFiscais = class(TForm)
    pnTitulo: TPanel;
    lbTitulo: TLabel;
    pnCentral: TPanel;
    edLog: TMemo;
    Gauge1: TGauge;
    ProgressBar1: TProgressBar;
    pnBotoes: TPanel;
    btnVoltar: TButton;
    btnCopiar: TButton;
    tmrIniciar: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormDestroy(Sender: TObject);
    procedure tmrIniciarTimer(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure btnCopiarClick(Sender: TObject);
  private
    FUIProgressObserver: IProgressObserver;
    FSincronizarFiscalDist: ISincronizarDadosFiscaisUseCase;
    FSincronizarCalculadora: ISincronizarCalculadoraUseCase;
    FFiscalDist: TArquivosDownload;
    FAtualizacaoCalculadora: AtualizacaoCalculadoraModel;
    FIniciado: Boolean;
    FExecutando: Boolean;
    FFatalError: string;

    procedure ExecutarAtualizacao;
    procedure IniciarProgresso;
    procedure FinalizarProgresso;
    procedure OnLogMessage(const AValue: string);
    procedure OnLogWarning(const AWarning: string);
    procedure OnLogError(const AError: string);
    procedure OnLogProgress(AProgress: Integer);
    procedure OnLogCounter(ACurrent, ATotal: Integer);
  public
    procedure Setup(
      const ASincronizarFiscalDist: ISincronizarDadosFiscaisUseCase;
      const ASincronizarCalculadora: ISincronizarCalculadoraUseCase;
      const AFiscalDist: TArquivosDownload;
      const AAtualizacaoCalculadora: AtualizacaoCalculadoraModel);

    property UIProgress: IProgressObserver read FUIProgressObserver;
    property FatalError: string read FFatalError;
  end;

implementation

{$R *.dfm}

uses
  System.SysUtils, Vcl.Clipbrd,
  UIProgressObserverUnit, NextDialogs;

procedure TfrmSincronizacaoDadosFiscais.FormCreate(Sender: TObject);
begin
  FUIProgressObserver := UIProgressObserver.Create(
    OnLogMessage,
    OnLogWarning,
    OnLogError,
    OnLogProgress,
    OnLogCounter,
    IniciarProgresso,
    FinalizarProgresso,
    FinalizarProgresso
  );
end;

procedure TfrmSincronizacaoDadosFiscais.FormShow(Sender: TObject);
begin
  if not FIniciado then
  begin
    FIniciado := True;
    tmrIniciar.Enabled := True;
  end;
end;

procedure TfrmSincronizacaoDadosFiscais.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  CanClose := not FExecutando;
end;

procedure TfrmSincronizacaoDadosFiscais.FormDestroy(Sender: TObject);
begin
  FSincronizarFiscalDist := nil;
  FSincronizarCalculadora := nil;
  FUIProgressObserver := nil;
end;

procedure TfrmSincronizacaoDadosFiscais.Setup(
  const ASincronizarFiscalDist: ISincronizarDadosFiscaisUseCase;
  const ASincronizarCalculadora: ISincronizarCalculadoraUseCase;
  const AFiscalDist: TArquivosDownload;
  const AAtualizacaoCalculadora: AtualizacaoCalculadoraModel);
begin
  FSincronizarFiscalDist := ASincronizarFiscalDist;
  FSincronizarCalculadora := ASincronizarCalculadora;
  FFiscalDist := AFiscalDist;
  FAtualizacaoCalculadora := AAtualizacaoCalculadora;
end;

procedure TfrmSincronizacaoDadosFiscais.tmrIniciarTimer(Sender: TObject);
begin
  tmrIniciar.Enabled := False;
  FFatalError := '';
  IniciarProgresso;
  FExecutando := True;
  try
    try
      ExecutarAtualizacao;
    except
      on E: Exception do
      begin
        FFatalError := E.Message;
        FUIProgressObserver.OnError(E.Message);
      end;
    end;
  finally
    FExecutando := False;
    FinalizarProgresso;
  end;
end;

procedure TfrmSincronizacaoDadosFiscais.ExecutarAtualizacao;
begin
  if Length(FFiscalDist) > 0 then
    FSincronizarFiscalDist.Executar(FFiscalDist);

  // Falha da calculadora nao interrompe a conclusao do fluxo de arquivos fiscais.
  try
    FSincronizarCalculadora.Executar(FAtualizacaoCalculadora);
  except
    on E: Exception do
      FUIProgressObserver.OnMessage('Falha na calculadora SERPRO');
  end;
end;

procedure TfrmSincronizacaoDadosFiscais.IniciarProgresso;
begin
  btnVoltar.Visible := False;
  btnCopiar.Visible := False;
  ProgressBar1.Visible := False;
  Gauge1.Visible := False;
  edLog.Lines.Clear;
end;

procedure TfrmSincronizacaoDadosFiscais.FinalizarProgresso;
begin
  btnVoltar.Visible := True;
  btnCopiar.Visible := True;
  ProgressBar1.Visible := False;
  Gauge1.Visible := False;
end;

procedure TfrmSincronizacaoDadosFiscais.OnLogMessage(const AValue: string);
begin
  edLog.Lines.Add(AValue);
end;

procedure TfrmSincronizacaoDadosFiscais.OnLogWarning(const AWarning: string);
begin
  if (edLog.Lines.Count > 0) and (edLog.Lines[edLog.Lines.Count - 1] <> '-') then
    edLog.Lines.Add('-');

  edLog.Lines.Add('Atenção');
  edLog.Lines.Add(AWarning);
  edLog.Lines.Add('-');
end;

procedure TfrmSincronizacaoDadosFiscais.OnLogError(const AError: string);
begin
  if (edLog.Lines.Count > 0) and (edLog.Lines[edLog.Lines.Count - 1] <> '-') then
    edLog.Lines.Add('-');

  edLog.Lines.Add('>>> ERRO <<<');
  edLog.Lines.Add('>>> ' + AError);
  edLog.Lines.Add('-');
end;

procedure TfrmSincronizacaoDadosFiscais.OnLogProgress(AProgress: Integer);
begin
  if not Gauge1.Visible then
    Gauge1.Visible := True;

  Gauge1.Progress := AProgress;
  Application.ProcessMessages;
end;

procedure TfrmSincronizacaoDadosFiscais.OnLogCounter(ACurrent, ATotal: Integer);
begin
  if ProgressBar1.Max <> ATotal then
    ProgressBar1.Max := ATotal;

  if not ProgressBar1.Visible then
    ProgressBar1.Visible := True;

  ProgressBar1.Position := ACurrent;
  Application.ProcessMessages;
end;

procedure TfrmSincronizacaoDadosFiscais.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmSincronizacaoDadosFiscais.btnCopiarClick(Sender: TObject);
begin
  try
    Clipboard.AsText := edLog.Lines.Text;
  except
    TNextDialogs.ShowError('Não foi possível copiar o log.');
  end;
end;

end.