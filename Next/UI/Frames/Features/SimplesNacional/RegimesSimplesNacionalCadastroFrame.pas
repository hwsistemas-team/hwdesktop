unit RegimesSimplesNacionalCadastroFrame;

interface

uses
  System.SysUtils, System.Classes, Vcl.StdCtrls, Vcl.Mask, CadastroEditorFrame, EditorCadastro,
  RegimesSimplesNacionalCadastroView, RegimesSimplesNacionalCadastroPresenter, RegimeSimplesEtdUnit,
  RegimeSimplesTypesUnit, ValidationPanelFrame, Vcl.Controls, System.ImageList, Vcl.ImgList, Vcl.Forms, Vcl.ExtCtrls;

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
  private
    // A alteração recebe uma cópia independente do registro carregado; o frame libera o rascunho ao ser destruído,
    // junto com a aba.
    FRascunho: RegimeSimplesEtd;
    procedure CarregarOpcoesRegime;
    procedure CarregarOpcoesTpRegimeIbsCbs;
    function GetPresenter: TRegimesSimplesNacionalCadastroPresenter;
    // Não valida nem grava: validação pertence ao domínio, a gravação ao apresentador.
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
  DateAndTimeNullableUnit, DateTimeServiceUnit;

constructor TfrmRegimesSimplesNacionalCadastroFrame.Create(AOwner: TComponent; const AHost: IEditorCadastroHost);
begin
  inherited Create(AOwner, AHost);

  // A base carrega o DFM antes deste trecho, portanto as opções podem ser montadas aqui.
  CarregarOpcoesRegime;
  CarregarOpcoesTpRegimeIbsCbs;

  fraValidacao.Bind('InicioVigencia', edInicioVigencia, '');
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

  // O fim é apenas informativo: o sistema o define ao registrar uma nova vigência.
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
  LimparCampos;

  FRascunho := RegimeSimplesEtd.Create;
  Result := True;
end;

function TfrmRegimesSimplesNacionalCadastroFrame.PrepararAlteracao(const AVigencia: RegimeSimplesEtd;
  AEstado: EstadoVigenciaSimples): Boolean;
begin
  Result := False;
  if AVigencia = nil then
    raise Exception.Create('A vigência da alteração não foi informada.');

  // Somente vigência futura é editável; a iniciada não pode mais ser alterada.
  if AEstado <> evsFutura then
    Exit;

  FreeAndNil(FRascunho);
  FRascunho := RegimeSimplesEtd.Create(AVigencia.Id, AVigencia.CodEmpresa, AVigencia.InicioVigencia,
    AVigencia.FimVigencia, AVigencia.Regime, AVigencia.DataCadastro, AVigencia.DataAlteracao);
  FRascunho.TpRegimeIbsCbs := AVigencia.TpRegimeIbsCbs;

  LimparCampos;
  PreencherCampos(FRascunho);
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
  Regime: RegimeApuracaoSimples;
  TpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
begin
  Result := False;
  if FRascunho = nil then
    Exit;

  // Data incompleta vira zero e o domínio reporta o campo; a tela não corrige o que foi digitado.
  Inicio := DateService.FromLocalToDateDef(edInicioVigencia.Text, 0);
  Regime := RegimeApuracaoSimplesDeCodigo(cbRegime.ItemIndex);
  TpRegimeIbsCbs := TipoRegimeIbsCbsSimplesDeCodigo(cbTpRegimeIBSCBS.ItemIndex);

  // O rascunho só é alterado depois que todos os campos foram lidos: uma leitura recusada não pode ser gravada.
  FRascunho.InicioVigencia := Inicio;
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
  else if cbRegime.CanFocus then
    cbRegime.SetFocus
  else if cbTpRegimeIBSCBS.CanFocus then
    cbTpRegimeIBSCBS.SetFocus
  else
    Exit;

  Result := True;
end;

end.
