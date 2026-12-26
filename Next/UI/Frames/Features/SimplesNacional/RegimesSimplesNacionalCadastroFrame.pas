unit RegimesSimplesNacionalCadastroFrame;

interface

uses
  System.SysUtils, System.Classes, Vcl.StdCtrls, Vcl.Mask, CadastroEditorFrame, EditorCadastro,
  RegimesSimplesNacionalCadastroView, RegimesSimplesNacionalCadastroPresenter, RegimeSimplesEtdUnit,
  RegimeSimplesTypesUnit, DateAndTimeNullableUnit, ValidationPanelFrame, Vcl.Controls,
  System.ImageList, Vcl.ImgList, Vcl.Forms, Vcl.ExtCtrls;

type
  TfrmRegimesSimplesNacionalCadastroFrame = class(TfrmCadastroEditor, IRegimesSimplesNacionalCadastroView)
    lblInicioVigencia: TLabel;
    edInicioVigencia: TMaskEdit;
    lblFimVigencia: TLabel;
    edFimVigencia: TMaskEdit;
    lblRegime: TLabel;
    cbRegime: TComboBox;
    lblTpRegimeIBSCBS: TLabel;
    cbTpRegimeIBSCBS: TComboBox;
    btnEncerrarVigencia: TButton;
    btnRemoverFimVigencia: TButton;
    procedure btnEncerrarVigenciaClick(Sender: TObject);
    procedure btnRemoverFimVigenciaClick(Sender: TObject);
  private
    // A alteração recebe uma cópia independente do registro carregado; o frame libera o rascunho ao ser destruído,
    // junto com a aba.
    FRascunho: RegimeSimplesEtd;
    FFimVigenciaOriginal: DateNullable;
    FEditandoFimVigencia: Boolean;
    FRemoverFimVigencia: Boolean;
    procedure CarregarOpcoesRegime;
    procedure CarregarOpcoesTpRegimeIbsCbs;
    procedure AtualizarControlesFimVigencia;
    function GetPresenter: TRegimesSimplesNacionalCadastroPresenter;
    // Não grava: validação de regra pertence ao domínio; aqui apenas confere formato de data quando o fim foi habilitado.
    function AplicarCamposAoRascunho: Boolean;
    procedure PreencherCampos(const AVigencia: RegimeSimplesEtd);
    // Não libera o rascunho, que pertence ao ciclo da aba.
    procedure LimparCampos;
    property Presenter: TRegimesSimplesNacionalCadastroPresenter read GetPresenter;
  public
    constructor Create(AOwner: TComponent; const AHost: IEditorCadastroHost); override;
    destructor Destroy; override;
    // A composição entrega o apresentador ao frame, que passa a liberá-lo.
    procedure ConfigurarPresenter(APresenter: TRegimesSimplesNacionalCadastroPresenter);
    function PrepararInclusao: Boolean;
    // A vigência recebida não é assumida: o frame guarda uma cópia própria.
    function PrepararAlteracao(const AVigencia: RegimeSimplesEtd; AEstado: EstadoVigenciaSimples): Boolean;
    function HasPendingChanges: Boolean; override;
    function TryFocus: Boolean; override;
  protected
    function Salvar: Boolean; override;
  end;

implementation

{$R *.dfm}

uses
  DateTimeServiceUnit, ValidationEntityOutputUnit, RegimeSimplesMetadataUnit;

function TryLerDataEstrita(const ATexto: string; out AData: TDate): Boolean;
var
  Texto: string;
  Indice: Integer;
begin
  AData := 0;
  Result := False;
  Texto := Trim(ATexto);

  if (Length(Texto) <> 10) or (Texto[3] <> '/') or (Texto[6] <> '/') then
    Exit;

  for Indice := 1 to 10 do
    if (Indice <> 3) and (Indice <> 6) and not CharInSet(Texto[Indice], ['0'..'9']) then
      Exit;

  AData := DateService.FromLocalToDateDef(Texto, 0);
  Result := AData > 0;
end;

constructor TfrmRegimesSimplesNacionalCadastroFrame.Create(AOwner: TComponent; const AHost: IEditorCadastroHost);
begin
  inherited Create(AOwner, AHost);

  // A base carrega o DFM antes deste trecho, portanto as opções podem ser montadas aqui.
  CarregarOpcoesRegime;
  CarregarOpcoesTpRegimeIbsCbs;

  fraValidacao.Bind('InicioVigencia', edInicioVigencia, '');
  fraValidacao.Bind('FimVigencia', edFimVigencia, '');
  fraValidacao.Bind('Regime', cbRegime, '');
  fraValidacao.Bind('TpRegimeIbsCbs', cbTpRegimeIBSCBS, '');
end;

destructor TfrmRegimesSimplesNacionalCadastroFrame.Destroy;
begin
  FreeAndNil(FRascunho);
  inherited;
end;

procedure TfrmRegimesSimplesNacionalCadastroFrame.ConfigurarPresenter(
  APresenter: TRegimesSimplesNacionalCadastroPresenter);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador do cadastro de Regimes do Simples Nacional não foi informado.');

  AssociarPresenter(APresenter);
end;

function TfrmRegimesSimplesNacionalCadastroFrame.GetPresenter: TRegimesSimplesNacionalCadastroPresenter;
begin
  Result := TRegimesSimplesNacionalCadastroPresenter(PresenterCadastro);
end;

procedure TfrmRegimesSimplesNacionalCadastroFrame.CarregarOpcoesRegime;
var
  Regime: RegimeApuracaoSimples;
begin
  cbRegime.Items.Clear;
  // O índice do item é o código do regime; o item vazio é a ausência de escolha.
  for Regime := rasNaoDefinido to rasAmbosRegulares do
    cbRegime.Items.Add(RegimeApuracaoSimplesDescricao(Regime));
  cbRegime.ItemIndex := Ord(rasNaoDefinido);
end;

procedure TfrmRegimesSimplesNacionalCadastroFrame.CarregarOpcoesTpRegimeIbsCbs;
var
  TipoRegime: TipoRegimeIbsCbsSimples;
begin
  cbTpRegimeIBSCBS.Items.Clear;
  // O índice do item é o código do tipo; o item vazio representa "não informado".
  cbTpRegimeIBSCBS.Items.Add('');
  for TipoRegime := trisSnRegimeRegular to trisPendenteRegimeRegular do
    cbTpRegimeIBSCBS.Items.Add(TipoRegimeIbsCbsSimplesDescricao(TipoRegime));
  cbTpRegimeIBSCBS.ItemIndex := Ord(trisNaoInformado);
end;

procedure TfrmRegimesSimplesNacionalCadastroFrame.AtualizarControlesFimVigencia;
var
  EmAlteracao: Boolean;
begin
  EmAlteracao := (FRascunho <> nil) and (FRascunho.Id <> '');

  edFimVigencia.Enabled := EmAlteracao and FEditandoFimVigencia;
  edFimVigencia.ReadOnly := not edFimVigencia.Enabled;
  edFimVigencia.TabStop := edFimVigencia.Enabled;

  btnEncerrarVigencia.Visible := EmAlteracao;
  btnEncerrarVigencia.Enabled := EmAlteracao and (not FEditandoFimVigencia);

  btnRemoverFimVigencia.Visible := EmAlteracao;
  btnRemoverFimVigencia.Enabled := EmAlteracao and (not FRemoverFimVigencia) and
    (FFimVigenciaOriginal.HasValue or FEditandoFimVigencia);
end;

procedure TfrmRegimesSimplesNacionalCadastroFrame.btnEncerrarVigenciaClick(Sender: TObject);
begin
  if (FRascunho = nil) or (FRascunho.Id = '') then
    Exit;

  FEditandoFimVigencia := True;
  FRemoverFimVigencia := False;
  AtualizarControlesFimVigencia;

  if edFimVigencia.CanFocus then
    edFimVigencia.SetFocus;
end;

procedure TfrmRegimesSimplesNacionalCadastroFrame.btnRemoverFimVigenciaClick(Sender: TObject);
begin
  if (FRascunho = nil) or (FRascunho.Id = '') then
    Exit;

  FEditandoFimVigencia := False;
  FRemoverFimVigencia := FFimVigenciaOriginal.HasValue;
  edFimVigencia.Clear;
  AtualizarControlesFimVigencia;
end;

procedure TfrmRegimesSimplesNacionalCadastroFrame.LimparCampos;
begin
  edInicioVigencia.Enabled := True;
  edInicioVigencia.Clear;

  edFimVigencia.Clear;

  cbRegime.Enabled := True;
  cbRegime.ItemIndex := Ord(rasNaoDefinido);

  cbTpRegimeIBSCBS.Enabled := True;
  cbTpRegimeIBSCBS.ItemIndex := Ord(trisNaoInformado);

  fraValidacao.Limpar;
end;

procedure TfrmRegimesSimplesNacionalCadastroFrame.PreencherCampos(const AVigencia: RegimeSimplesEtd);
begin
  // O início é obrigatório: uma data zerada permanece em branco e o domínio reporta o campo.
  if AVigencia.InicioVigencia > 0 then
    edInicioVigencia.Text := DateService.ParseLocal(AVigencia.InicioVigencia);

  if AVigencia.FimVigencia.HasValue then
    edFimVigencia.Text := DateService.ParseLocal(AVigencia.FimVigencia.Value)
  else
    edFimVigencia.Clear;

  cbRegime.ItemIndex := RegimeApuracaoSimplesCodigo(AVigencia.Regime);
  cbTpRegimeIBSCBS.ItemIndex := TipoRegimeIbsCbsSimplesCodigo(AVigencia.TpRegimeIbsCbs);
end;

function TfrmRegimesSimplesNacionalCadastroFrame.PrepararInclusao: Boolean;
begin
  FreeAndNil(FRascunho);
  FFimVigenciaOriginal := DateNullable.NullInstance();
  FEditandoFimVigencia := False;
  FRemoverFimVigencia := False;
  LimparCampos;

  FRascunho := RegimeSimplesEtd.Create;
  AtualizarControlesFimVigencia;
  Result := True;
end;

function TfrmRegimesSimplesNacionalCadastroFrame.PrepararAlteracao(const AVigencia: RegimeSimplesEtd;
  AEstado: EstadoVigenciaSimples): Boolean;
begin
  if AVigencia = nil then
    raise Exception.Create('A vigência da alteração não foi informada.');

  FreeAndNil(FRascunho);
  FRascunho := RegimeSimplesEtd.Create(AVigencia.Id, AVigencia.CodEmpresa, AVigencia.InicioVigencia,
    AVigencia.FimVigencia, AVigencia.Regime, AVigencia.DataCadastro, AVigencia.DataAlteracao);
  FRascunho.TpRegimeIbsCbs := AVigencia.TpRegimeIbsCbs;
  FFimVigenciaOriginal := AVigencia.FimVigencia;
  FEditandoFimVigencia := False;
  FRemoverFimVigencia := False;

  LimparCampos;
  PreencherCampos(FRascunho);
  AtualizarControlesFimVigencia;
  Result := True;
end;

function TfrmRegimesSimplesNacionalCadastroFrame.Salvar: Boolean;
begin
  Result := False;

  fraValidacao.Limpar;
  if not AplicarCamposAoRascunho then
    Exit;

  Result := Presenter.Salvar(FRascunho);
end;

function TfrmRegimesSimplesNacionalCadastroFrame.AplicarCamposAoRascunho: Boolean;
var
  Inicio: TDate;
  Fim: TDate;
  FimVigencia: DateNullable;
  Regime: RegimeApuracaoSimples;
  TpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
  Validacao: ValidationEntityOutput;
begin
  Result := False;
  if FRascunho = nil then
    Exit;

  // Data incompleta ou fora do formato dd/mm/aaaa vira zero e o domínio reporta o campo.
  if not TryLerDataEstrita(edInicioVigencia.Text, Inicio) then
    Inicio := 0;

  if FEditandoFimVigencia then
  begin
    if not TryLerDataEstrita(edFimVigencia.Text, Fim) then
    begin
      Validacao := ValidationEntityOutput.Create(TRegimeSimplesMetadata.GetMetadata);
      Validacao.Add('FimVigencia', 'Informe uma data válida para o fim da vigência.');
      ShowValidation(Validacao);
      TryFocus;
      Exit;
    end;
    FimVigencia := DateNullable.Create(Fim);
  end
  else if FRemoverFimVigencia then
    FimVigencia := DateNullable.NullInstance()
  else
    FimVigencia := FFimVigenciaOriginal;

  Regime := RegimeApuracaoSimplesDeCodigo(cbRegime.ItemIndex);
  TpRegimeIbsCbs := TipoRegimeIbsCbsSimplesDeCodigo(cbTpRegimeIBSCBS.ItemIndex);

  // O rascunho só é alterado depois que todos os campos foram lidos: uma leitura recusada não pode ser gravada.
  FRascunho.InicioVigencia := Inicio;
  FRascunho.FimVigencia := FimVigencia;
  FRascunho.Regime := Regime;
  FRascunho.TpRegimeIbsCbs := TpRegimeIbsCbs;
  Result := True;
end;

function TfrmRegimesSimplesNacionalCadastroFrame.HasPendingChanges: Boolean;
begin
  Result := FRascunho <> nil;
end;

function TfrmRegimesSimplesNacionalCadastroFrame.TryFocus: Boolean;
begin
  Result := fraValidacao.FocarPrimeiroErro;
  if Result then
    Exit;

  // Sem erro vinculado, o primeiro campo editável recebe o foco.
  if edInicioVigencia.CanFocus then
    edInicioVigencia.SetFocus
  else if edFimVigencia.CanFocus then
    edFimVigencia.SetFocus
  else if cbRegime.CanFocus then
    cbRegime.SetFocus
  else if cbTpRegimeIBSCBS.CanFocus then
    cbTpRegimeIBSCBS.SetFocus
  else
    Exit;

  Result := True;
end;

end.
