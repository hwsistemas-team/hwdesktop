unit AliquotaNominalCadastroFrame;

interface

uses
  System.SysUtils, System.Classes, System.ImageList, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls,
  Vcl.Mask, Vcl.ImgList, Vcl.ExtCtrls, CadastroEditorFrame, EditorCadastro, ValidationPanelFrame,
  SeletorEntidadeFrame, SelecaoEntidadeOption, AliquotasNominaisCadastroView,
  AliquotasNominaisCadastroPresenter, AliquotaNominalEtdUnit, AliquotaNominalTypesUnit,
  TipoTributoEnumUnit;

type
  TfrmAliquotaNominalCadastroFrame = class(TfrmCadastroEditor, IAliquotasNominaisCadastroView)
    lblTipoTributo: TLabel;
    cbTipoTributo: TComboBox;
    lblTipoAliquota: TLabel;
    cbTipoAliquota: TComboBox;
    lblUf: TLabel;
    fraUf: TfrmSeletorEntidadeFrame;
    lblMunicipio: TLabel;
    fraMunicipio: TfrmSeletorEntidadeFrame;
    lblAliquota: TLabel;
    edAliquota: TEdit;
    lblInicioVigencia: TLabel;
    edInicioVigencia: TMaskEdit;
    lblFimVigencia: TLabel;
    edFimVigencia: TMaskEdit;
    lblFonteOficial: TLabel;
    mmFonteOficial: TMemo;
    procedure cbTipoTributoChange(Sender: TObject);
    procedure cbTipoAliquotaChange(Sender: TObject);
  private
    // Cópia do registro em edição; liberada junto com a aba.
    FRascunho: AliquotaNominalEtd;
    // Na alteração, tributo, tipo de alíquota, UF e município não podem ser trocados.
    FIdentificacaoBloqueada: Boolean;
    function GetPresenter: TAliquotasNominaisCadastroPresenter;
    function TributoSelecionado: TipoTributoEnum;
    function TipoAliquotaSelecionado: TipoAliquotaNominalEnum;
    // False quando as opções de UF ou município não puderam ser carregadas.
    function AtualizarCamposDependentes: Boolean;
    function PreencherCampos(const AEntidade: AliquotaNominalEtd): Boolean;
    procedure LimparCampos;
    procedure UfAlterada(Sender: TObject);
    property Presenter: TAliquotasNominaisCadastroPresenter read GetPresenter;
  public
    constructor Create(AOwner: TComponent; const AHost: IEditorCadastroHost); override;
    destructor Destroy; override;
    procedure ConfigurarSeletores(const ACarregarUfs, ACarregarMunicipios: TCarregarSelecaoEntidade);
    // A composição entrega o apresentador ao frame, que passa a liberá-lo.
    procedure ConfigurarPresenter(APresenter: TAliquotasNominaisCadastroPresenter);
    function CodigoUfSelecionado: Integer;
    function CarregarRascunho(const AEntidade: AliquotaNominalEtd): Boolean;
    function HasPendingChanges: Boolean; override;
    function TryFocus: Boolean; override;
  protected
    function Salvar: Boolean; override;
  end;

implementation

{$R *.dfm}

uses
  DateTimeServiceUnit, ValidationEntityOutputUnit, AliquotaNominalCamposRegras,
  AliquotaNominalConstantsUnit;

const
  // O índice do item é a posição neste vetor; o primeiro é a ausência de escolha.
  TributosDoCombo: array[0..3] of TipoTributoEnum = (tbtUnassigned, tbtCBS, tbtIBSUF, tbtIBSMun);

constructor TfrmAliquotaNominalCadastroFrame.Create(AOwner: TComponent; const AHost: IEditorCadastroHost);
var
  Indice: Integer;
  Tipo: TipoAliquotaNominalEnum;
begin
  inherited Create(AOwner, AHost);

  cbTipoTributo.Items.Clear;
  cbTipoTributo.Items.Add('');
  for Indice := 1 to High(TributosDoCombo) do
    cbTipoTributo.Items.Add(DescricaoTipoTributoAliquotaNominal(TributosDoCombo[Indice]));

  // O índice do item é o código do tipo de alíquota.
  cbTipoAliquota.Items.Clear;
  cbTipoAliquota.Items.Add('');
  for Tipo := tanReferencia to tanPadrao do
    cbTipoAliquota.Items.Add(DescricaoTipoAliquotaNominal(Tipo));

  mmFonteOficial.MaxLength := ALIQUOTA_NOMINAL_FONTE_MAX_LEN;
  fraUf.OnSelecaoAlterada := UfAlterada;

  fraValidacao.Bind('TipoTributo', cbTipoTributo, '');
  fraValidacao.Bind('TipoAliquota', cbTipoAliquota, '');
  fraValidacao.Bind('CodigoUfIbge', fraUf.ControleEdicao, '');
  fraValidacao.Bind('CodigoMunIbge', fraMunicipio.ControleEdicao, '');
  fraValidacao.Bind('Aliquota', edAliquota, '');
  fraValidacao.Bind('InicioVigencia', edInicioVigencia, '');
  fraValidacao.Bind('FimVigencia', edFimVigencia, '');
  fraValidacao.Bind('FonteOficial', mmFonteOficial, '');
end;

destructor TfrmAliquotaNominalCadastroFrame.Destroy;
begin
  FreeAndNil(FRascunho);
  inherited;
end;

procedure TfrmAliquotaNominalCadastroFrame.ConfigurarSeletores(
  const ACarregarUfs, ACarregarMunicipios: TCarregarSelecaoEntidade);
begin
  fraUf.ConfigurarCarregamento(ACarregarUfs, False);
  fraMunicipio.ConfigurarCarregamento(ACarregarMunicipios, False);
end;

procedure TfrmAliquotaNominalCadastroFrame.ConfigurarPresenter(
  APresenter: TAliquotasNominaisCadastroPresenter);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador do cadastro de Alíquotas Nominais não foi informado.');

  AssociarPresenter(APresenter);
end;

function TfrmAliquotaNominalCadastroFrame.GetPresenter: TAliquotasNominaisCadastroPresenter;
begin
  Result := TAliquotasNominaisCadastroPresenter(PresenterCadastro);
end;

function TfrmAliquotaNominalCadastroFrame.TributoSelecionado: TipoTributoEnum;
begin
  if (cbTipoTributo.ItemIndex > 0) and (cbTipoTributo.ItemIndex <= High(TributosDoCombo)) then
    Result := TributosDoCombo[cbTipoTributo.ItemIndex]
  else
    Result := tbtUnassigned;
end;

function TfrmAliquotaNominalCadastroFrame.TipoAliquotaSelecionado: TipoAliquotaNominalEnum;
begin
  Result := TipoAliquotaNominalDeCodigo(cbTipoAliquota.ItemIndex);
end;

function TfrmAliquotaNominalCadastroFrame.CodigoUfSelecionado: Integer;
begin
  Result := StrToIntDef(fraUf.IdSelecionado, 0);
end;

function TfrmAliquotaNominalCadastroFrame.AtualizarCamposDependentes: Boolean;
var
  Estado: TEstadoCamposAliquotaNominal;
begin
  Result := True;
  Estado := TEstadoCamposAliquotaNominal.De(TributoSelecionado, TipoAliquotaSelecionado);

  if Estado.TipoAliquotaFixo then
    cbTipoAliquota.ItemIndex := Ord(Estado.TipoAliquota);
  cbTipoTributo.Enabled := not FIdentificacaoBloqueada;
  cbTipoAliquota.Enabled := not (FIdentificacaoBloqueada or Estado.TipoAliquotaFixo);

  fraUf.ControleEdicao.Enabled := Estado.UfHabilitada and not FIdentificacaoBloqueada;
  if not Estado.UfHabilitada then
    fraUf.Limpar
  else if fraUf.cbSelecao.Items.Count = 0 then
    Result := fraUf.Carregar('');

  fraMunicipio.ControleEdicao.Enabled :=
    Estado.MunicipioHabilitado and not FIdentificacaoBloqueada;
  if not Estado.MunicipioHabilitado then
    fraMunicipio.Limpar
  else if fraMunicipio.cbSelecao.Items.Count = 0 then
    Result := fraMunicipio.Carregar('') and Result;
end;

procedure TfrmAliquotaNominalCadastroFrame.cbTipoTributoChange(Sender: TObject);
begin
  if not AtualizarCamposDependentes then
    ShowWarning('Não foi possível carregar as opções de UF ou município.');
end;

procedure TfrmAliquotaNominalCadastroFrame.cbTipoAliquotaChange(Sender: TObject);
begin
  if not AtualizarCamposDependentes then
    ShowWarning('Não foi possível carregar as opções de UF ou município.');
end;

procedure TfrmAliquotaNominalCadastroFrame.UfAlterada(Sender: TObject);
begin
  if not fraMunicipio.ControleEdicao.Enabled then
    Exit;

  // O município escolhido pertence à UF anterior.
  if not fraMunicipio.Carregar('') then
    ShowWarning('Não foi possível carregar os municípios da UF selecionada.');
end;

procedure TfrmAliquotaNominalCadastroFrame.LimparCampos;
begin
  cbTipoTributo.ItemIndex := 0;
  cbTipoAliquota.ItemIndex := 0;
  fraUf.Limpar;
  fraMunicipio.Limpar;
  edAliquota.Clear;
  edInicioVigencia.Clear;
  edFimVigencia.Clear;
  mmFonteOficial.Clear;
  fraValidacao.Limpar;
end;

function TfrmAliquotaNominalCadastroFrame.PreencherCampos(const AEntidade: AliquotaNominalEtd): Boolean;
var
  Indice: Integer;
  Estado: TEstadoCamposAliquotaNominal;
begin
  Result := False;
  FIdentificacaoBloqueada := AEntidade.Id <> '';

  for Indice := 1 to High(TributosDoCombo) do
    if TributosDoCombo[Indice] = AEntidade.TipoTributo then
      cbTipoTributo.ItemIndex := Indice;
  cbTipoAliquota.ItemIndex := Ord(AEntidade.TipoAliquota);

  if not AtualizarCamposDependentes then
    Exit;

  Estado := TEstadoCamposAliquotaNominal.De(TributoSelecionado, TipoAliquotaSelecionado);
  if Estado.UfHabilitada and AEntidade.CodigoUfIbge.HasValue then
  begin
    if not fraUf.Carregar(IntToStr(AEntidade.CodigoUfIbge.Value)) then
      Exit;

    if Estado.MunicipioHabilitado and AEntidade.CodigoMunIbge.HasValue then
      if not fraMunicipio.Carregar(IntToStr(AEntidade.CodigoMunIbge.Value)) then
        Exit;
  end;

  // Na inclusão a alíquota fica em branco: zero é um valor válido e precisa ser digitado.
  if AEntidade.Id <> '' then
    edAliquota.Text := FormatarAliquotaNominal(AEntidade.Aliquota);

  if AEntidade.InicioVigencia > 0 then
    edInicioVigencia.Text := DateService.ParseLocal(AEntidade.InicioVigencia);

  if AEntidade.FimVigencia.HasValue then
    edFimVigencia.Text := DateService.ParseLocal(AEntidade.FimVigencia.Value);

  mmFonteOficial.Text := AEntidade.FonteOficial;
  Result := True;
end;

function TfrmAliquotaNominalCadastroFrame.CarregarRascunho(
  const AEntidade: AliquotaNominalEtd): Boolean;
begin
  if AEntidade = nil then
    raise Exception.Create('A alíquota nominal do cadastro não foi informada.');

  FreeAndNil(FRascunho);
  LimparCampos;

  Result := PreencherCampos(AEntidade);
  if Result then
    FRascunho := AliquotaNominalEtd(AEntidade.Clone);
end;

function TfrmAliquotaNominalCadastroFrame.Salvar: Boolean;
var
  Campos: TCamposAliquotaNominal;
  Validacao: ValidationEntityOutput;
begin
  Result := False;
  if FRascunho = nil then
    Exit;

  fraValidacao.Limpar;

  Campos.TipoTributo := TributoSelecionado;
  Campos.TipoAliquota := TipoAliquotaSelecionado;
  Campos.CodigoUf := fraUf.IdSelecionado;
  Campos.CodigoMunicipio := fraMunicipio.IdSelecionado;
  Campos.Aliquota := edAliquota.Text;
  Campos.InicioVigencia := edInicioVigencia.Text;
  Campos.FimVigencia := edFimVigencia.Text;
  Campos.FonteOficial := mmFonteOficial.Text;

  if not Campos.AplicarEm(FRascunho, Validacao) then
  begin
    ShowValidation(Validacao);
    TryFocus;
    Exit;
  end;

  Result := Presenter.Salvar(FRascunho);
end;

function TfrmAliquotaNominalCadastroFrame.HasPendingChanges: Boolean;
begin
  Result := FRascunho <> nil;
end;

function TfrmAliquotaNominalCadastroFrame.TryFocus: Boolean;
begin
  Result := fraValidacao.FocarPrimeiroErro;
  if Result then
    Exit;

  // Sem erro vinculado, o primeiro campo editável recebe o foco.
  if cbTipoTributo.CanFocus then
    cbTipoTributo.SetFocus
  else if edAliquota.CanFocus then
    edAliquota.SetFocus
  else
    Exit;

  Result := True;
end;

end.
