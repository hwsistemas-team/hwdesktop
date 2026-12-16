unit FilterFrame;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  System.UITypes, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.Mask,
  Vcl.Menus, Vcl.ExtCtrls, Vcl.Graphics, Vcl.Buttons,
  FilterDefinition, FilterCriterion, LocalPreferences;

const
  // A abertura pelo teclado e adiada para depois do hook de mensagens do host.
  WM_ABRIR_SELECAO = WM_APP + 312;

type
  // Contrato minimo frame -> host para o host apresentar a mensagem. O frame reutilizavel nao cria dialogo proprio.
  TFrameFeedbackEvent = procedure(Sender: TObject; const AMensagem: string) of object;

  TfrmFilterFrame = class(TFrame)
    pnFilterCampo: TPanel;
    lbCampo: TLabel;
    cbCampo: TComboBox;
    pnFilterCondicao: TPanel;
    lbCondicao: TLabel;
    cbCondicao: TComboBox;
    pnFilterBottom: TPanel;
    lbValor1: TLabel;
    edValor1: TMaskEdit;
    cbValor: TComboBox;
    edSelecao: TEdit;
    btnSelecionar: TSpeedButton;
    lbValor2: TLabel;
    edValor2: TMaskEdit;
    pnBotoes: TPanel;
    lblContador: TLabel;
    btnAdicionar: TSpeedButton;
    SplitterCampo: TSplitter;
    SplitterConteudo: TSplitter;
    pnConteudo1: TPanel;
    pnConteudo2: TPanel;
    spliterBtn: TSplitter;
    pnFilterTop: TPanel;
  private
    FDefinition: TFilterDefinition;
    FPreferences: ILocalPreferences;
    FIdentity: string;
    FPath: TFilterPath;
    FOnFeedback: TFrameFeedbackEvent;
    FAccumulated: TFilterCriteria;
    FSelectedValues: TFilterValues;
    FContadorMenu: TPopupMenu;
    FTodosSelected: Boolean;
    FConfigured: Boolean;
    FSingleMode: Boolean;
    FUpdating: Boolean;
    FSelectionOpenHandle: HWND;
    FSelectionOpenFieldId: string;
    // Fracao do primeiro painel definida no primeiro arrasto do divisor; zero antes disso.
    FContentRatio: Double;
    // Largura real aplicada ao primeiro painel; a comparacao no OnMoved evita tratar clique ou Esc como arrasto.
    FAppliedContentWidth: Integer;
    // Campo real correspondente ao estado atual dos editores. O OnChange do combo ja entrega o novo item selecionado,
    // por isso a persistencia do campo anterior se apoia nesta identidade.
    FActiveFieldId: string;
    function FieldKey(const AFieldId, ASuffix: string): string;
    procedure RestorePreferences;
    procedure PersistCurrentIfValid;
    procedure PersistFieldIfValid(const AField: TFilterFieldDefinition; const AOperator: TFilterOperator);
    procedure LoadFieldPreferences(const AField: TFilterFieldDefinition);
    procedure LoadFieldValues(const AField: TFilterFieldDefinition; const AOperator: TFilterOperator);
    function TryBuildCriterionFor(const AField: TFilterFieldDefinition; const AOperator: TFilterOperator;
      const AValue1, AValue2: string; out ACriterion: TFilterCriterion; out AHasInput, AIsValid: Boolean;
      out AMessage: string): Boolean;
    function CurrentField(out AField: TFilterFieldDefinition): Boolean;
    function CurrentOperator(out AOperator: TFilterOperator): Boolean;
    procedure ApplyOperator(const AOperator: TFilterOperator);
    procedure ApplyField(const AField: TFilterFieldDefinition);
    procedure SelectOperator(const AOperator: TFilterOperator);
    procedure UpdateArity;
    procedure SetSecondValueVisible(AVisible: Boolean);
    function AvailableContentWidth: Integer;
    function ContentFirstWidth(const AAvailableWidth: Integer): Integer;
    procedure ApplyContentRatio;
    procedure UpdateCounter;
    procedure PopulateOperators(const AField: TFilterFieldDefinition);
    procedure PopulateValueOptions(const AField: TFilterFieldDefinition);
    procedure ApplyCriterionValues(const AField: TFilterFieldDefinition; const ACriterion: TFilterCriterion);
    function FormatCriterionValue(const AValue: TFilterValue; const AValueType: TFilterFieldType): string;
    procedure ClearValues;
    procedure UpdateSelectionSummary;
    function ReadCurrentCriterion(out ACriterion: TFilterCriterion; out AMessage: string): Boolean;
    function TryBuildCurrentCriterion(out ACriterion: TFilterCriterion;
      out AHasInput, AIsValid: Boolean; out AMessage: string): Boolean;
    function IsEditorBlank(const AText, AMask: string): Boolean;
    // Evento atribuido em codigo; nao precisa de visibilidade publicada.
    procedure RemoverItemClick(Sender: TObject);
    procedure PersistActiveField;
    procedure SelectFieldIndex(AFieldIndex: Integer);
    procedure FocusFirstContentField;
    procedure ReportarFeedback(const AMensagem: string);
    procedure WMAbrirSelecao(var AMessage: TMessage); message WM_ABRIR_SELECAO;
  protected
    procedure DestroyHandle; override;
  published
    // Eventos referenciados pelo DFM precisam ser publicados para que o streaming do VCL resolva os metodos ao carregar
    // o frame.
    procedure CampoChange(Sender: TObject);
    procedure CondicaoChange(Sender: TObject);
    procedure ValorExit(Sender: TObject);
    procedure SelecionarClick(Sender: TObject);
    procedure SelecaoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure AdicionarClick(Sender: TObject);
    procedure ContadorClick(Sender: TObject);
    procedure SplitterConteudoMoved(Sender: TObject);
    procedure FilterBottomResize(Sender: TObject);
  public
    procedure Configure(const ADefinition: TFilterDefinition; const APreferences: ILocalPreferences;
      const AIdentity: string; APath: TFilterPath);
    procedure ConfigureSingle(const ADefinition: TFilterDefinition;
      const ACriterion: TFilterCriterion; APath: TFilterPath);
    // Apenas seleciona o campo; nao coleta nem altera os criterios adicionados.
    function TrySelectField(const AFieldId: string): Boolean;
    function CollectCriteria: TFilterCriteriaResult;
    function CollectSingleCriterion(out ACriterion: TFilterCriterion; out AMessage: string): Boolean;
    property Definition: TFilterDefinition read FDefinition;
    property Identity: string read FIdentity;
    property OnFeedback: TFrameFeedbackEvent read FOnFeedback write FOnFeedback;
  end;

implementation

uses
  System.MaskUtils, ColumnSelectionForm, ColumnSelectionFrame;

{$R *.dfm}

const
  // Espacos nunca representam conteudo digitado em um valor mascarado.
  MaskWhitespaceChars: TSysCharSet = [' ', #9, #10, #13];
  DefaultContentWidth = 207;
  MinPanelWidth = 140;

function FrameFieldCaption(const AField: TFilterFieldDefinition): string;
begin
  Result := Trim(AField.Label_);
  if Result = '' then
    Result := AField.Id;
end;

function FilterValuesContain(const AValues: TFilterValues; ACode: Integer): Boolean;
var
  Value: TFilterValue;
begin
  for Value in AValues do
    if Value.IntegerValue = ACode then
      Exit(True);

  Result := False;
end;

function StoredSelectionHasCode(const AText: string; ACode: Integer): Boolean;
var
  I: Integer;
  PartStart: Integer;
  StoredCode: Integer;
begin
  PartStart := 1;
  for I := 1 to Length(AText) + 1 do
    if (I > Length(AText)) or (AText[I] = ',') then
    begin
      if TryStrToInt(Trim(Copy(AText, PartStart, I - PartStart)), StoredCode) and (StoredCode = ACode) then
        Exit(True);

      PartStart := I + 1;
    end;

  Result := False;
end;

function FilterMaskFillChar(const AMask: string): Char;
begin
  // O terceiro campo da mascara VCL (formato mascara;salvar;preenchimento) define o caractere exibido nas posicoes
  // ainda nao preenchidas. Quando o campo nao existe, o VCL usa sublinhado.
  Result := MaskGetMaskBlank(AMask);
end;

function FilterMaskIsBlankChar(const AChar, AFillChar: Char): Boolean;
begin
  Result := (AChar = AFillChar) or (AChar = #0) or (AChar = ' ') or (AChar = #9) or (AChar = #10) or (AChar = #13);
end;

function FilterMaskTextIsBlank(const AMask, AText: string): Boolean;
var
  I: Integer;
  DisplayOffset: Integer;
  CharType: TMaskCharType;
  FillChar: Char;
  TextChar: Char;
begin
  Result := True;

  if AMask = '' then
  begin
    for I := 1 to Length(AText) do
      if not CharInSet(AText[I], MaskWhitespaceChars) then
        Exit(False);

    Exit;
  end;

  FillChar := FilterMaskFillChar(AMask);

  // Percorre a mascara ativa. Um literal so e ignorado na posicao em que a mascara o define; nas posicoes editaveis o
  // caractere e conteudo, mesmo que coincida com um literal existente em outro ponto da mascara.
  for I := 1 to Length(AMask) do
  begin
    CharType := MaskGetCharType(AMask, I);
    if not (CharType in [mcLiteral, mcIntlLiteral, mcMask, mcMaskOpt]) then
      Continue;

    DisplayOffset := MaskOffsetToOffset(AMask, I);
    if (DisplayOffset < 1) or (DisplayOffset > Length(AText)) then
      Continue;

    TextChar := AText[DisplayOffset];

    case CharType of
      mcLiteral:
        if TextChar <> AMask[I] then
          Exit(False);
      mcIntlLiteral:
        if TextChar <> MaskIntlLiteralToChar(AMask[I]) then
          Exit(False);
    else
      if not FilterMaskIsBlankChar(TextChar, FillChar) then
        Exit(False);
    end;
  end;

  // Caracteres alem do ultimo offset da mascara tambem sao conteudo.
  for I := MaskOffsetToOffset(AMask, Length(AMask)) + 1 to Length(AText) do
    if not CharInSet(AText[I], MaskWhitespaceChars) then
      Exit(False);
end;

function FilterMaskComplete(const AEdit: TMaskEdit): Boolean;
var
  I: Integer;
  DisplayOffset: Integer;
  FillChar: Char;
  CharType: TMaskCharType;
  Text: string;
begin
  Result := True;

  if AEdit.EditMask = '' then
    Exit;

  Text := AEdit.EditText;
  FillChar := FilterMaskFillChar(AEdit.EditMask);

  // Cada posicao de conteudo da mascara precisa estar preenchida, inclusive as opcionais do VCL, para manter a data
  // completa. O preenchimento configuravel indica posicao ainda vazia, seja qual for o caractere escolhido.
  for I := 1 to Length(AEdit.EditMask) do
  begin
    CharType := MaskGetCharType(AEdit.EditMask, I);
    if not (CharType in [mcMask, mcMaskOpt]) then
      Continue;

    DisplayOffset := MaskOffsetToOffset(AEdit.EditMask, I);
    if (DisplayOffset < 1) or (DisplayOffset > Length(Text)) then
      Exit(False);

    if FilterMaskIsBlankChar(Text[DisplayOffset], FillChar) then
      Exit(False);
  end;
end;

procedure AssignPreferenceText(const AEdit: TMaskEdit; const AText: string);
begin
  try
    if AText = '' then
      AEdit.Clear
    else
      AEdit.EditText := AText;
  except
    // Preferencia local nao critica: texto incompativel com a mascara atual volta ao vazio, sem interromper a
    // restauracao do frame.
    AEdit.Clear;
  end;
end;

procedure AssignVerifiedPreference(const AEdit: TMaskEdit; const AValueType: TFilterFieldType; const AText: string);
var
  ParsedValue: TFilterValue;
begin
  AssignPreferenceText(AEdit, AText);

  // O texto restaurado so permanece quando, apos aplicar a mascara ativa, forma um valor completo e compativel com o
  // tipo do campo. Caso contrario, o editor volta ao vazio para nao falhar apenas na coleta.
  if AText = '' then
    Exit;

  if (AEdit.EditMask <> '') and (not FilterMaskComplete(AEdit)) then
  begin
    AEdit.Clear;
    Exit;
  end;

  if not TryParseFilterValue(AEdit.EditText, AValueType, ParsedValue) then
    AEdit.Clear;
end;

procedure AssignCriterionText(const AEdit: TMaskEdit; const AText: string);
begin
  // O criterio ja validado e apenas transportado para o editor; um valor incompativel com a mascara ativa nao
  // interrompe a abertura do modal.
  try
    if AText = '' then
      AEdit.Clear
    else
      AEdit.EditText := AText;
  except
    AEdit.Clear;
  end;
end;

function TfrmFilterFrame.FieldKey(const AFieldId, ASuffix: string): string;
begin
  // O id e estavel; o rotulo exibido pelo combo nao participa da chave.
  Result := 'Field.' + AFieldId;
  if ASuffix <> '' then
    Result := Result + '.' + ASuffix;
end;

procedure TfrmFilterFrame.RestorePreferences;
var
  StoredFieldId: string;
  Field: TFilterFieldDefinition;
  FieldIndex: Integer;
  PreviousUpdating: Boolean;
begin
  // A secao logica e a identidade estavel do frame. Todos e a lista acumulada nao sao persistidos e nunca sao
  // restaurados.
  FTodosSelected := False;

  StoredFieldId := '';
  if FPreferences <> nil then
    StoredFieldId := FPreferences.ReadString(FIdentity, 'Field', '');

  FieldIndex := FDefinition.FieldIndex(StoredFieldId);
  if FieldIndex < 0 then
    FieldIndex := FDefinition.FirstFieldIndex;

  if FieldIndex < 0 then
  begin
    FActiveFieldId := '';
    PreviousUpdating := FUpdating;
    FUpdating := True;
    try
      cbCondicao.Items.Clear;
      cbCondicao.ItemIndex := -1;
    finally
      FUpdating := PreviousUpdating;
    end;

    edValor1.EditMask := '';
    edValor2.EditMask := '';
    lbValor1.Caption := 'Conteúdo';
    lbValor2.Caption := 'Conteúdo';
    ClearValues;
    UpdateArity;
    Exit;
  end;

  Field := FDefinition.Fields[FieldIndex];

  PreviousUpdating := FUpdating;
  FUpdating := True;
  try
    cbCampo.ItemIndex := FieldIndex;
  finally
    FUpdating := PreviousUpdating;
  end;

  ApplyField(Field);
end;

procedure TfrmFilterFrame.PersistCurrentIfValid;
var
  Field: TFilterFieldDefinition;
  Operator: TFilterOperator;
begin
  if (FPreferences = nil) or (not FConfigured) or FTodosSelected then
    Exit;

  if not CurrentField(Field) then
    Exit;

  if not CurrentOperator(Operator) then
    Exit;

  PersistFieldIfValid(Field, Operator);
end;

procedure TfrmFilterFrame.PersistFieldIfValid(const AField: TFilterFieldDefinition; const AOperator: TFilterOperator);
var
  Criterion: TFilterCriterion;
  HasInput: Boolean;
  IsValid: Boolean;
  Message: string;
  Arity: Integer;
  I: Integer;
  Value1: string;
  Value2: string;
begin
  if (FPreferences = nil) or (FIdentity = '') then
    Exit;

  Criterion := Default(TFilterCriterion);
  HasInput := False;
  IsValid := False;
  Message := '';

  TryBuildCriterionFor(AField, AOperator, edValor1.EditText, edValor2.EditText, Criterion, HasInput, IsValid, Message);

  if (not HasInput) or (not IsValid) then
    Exit;

  if AField.IsEnumerated then
  begin
    Value1 := '';
    for I := 0 to High(Criterion.Values) do
    begin
      if I > 0 then
        Value1 := Value1 + ',';
      Value1 := Value1 + IntToStr(Criterion.Values[I].IntegerValue);
    end;
    Value2 := '';
  end
  else
  begin
    Arity := FilterOperatorArity(AOperator);
    if Arity >= 1 then
      Value1 := edValor1.EditText
    else
      Value1 := '';

    if Arity >= 2 then
      Value2 := edValor2.EditText
    else
      Value2 := '';
  end;

  FPreferences.WriteString(FIdentity, 'Field', AField.Id);
  FPreferences.WriteString(FIdentity, FieldKey(AField.Id, 'Operator'), FilterOperatorCode(AOperator));
  FPreferences.WriteString(FIdentity, FieldKey(AField.Id, 'Value1'), Value1);
  FPreferences.WriteString(FIdentity, FieldKey(AField.Id, 'Value2'), Value2);
end;

procedure TfrmFilterFrame.LoadFieldPreferences(const AField: TFilterFieldDefinition);
var
  Operators: TFilterOperatorSet;
  Operator: TFilterOperator;
  Preferred: TFilterOperator;
  StoredCode: string;
begin
  if FPreferences = nil then
    Exit;

  Operators := FilterPathFieldOperators(FPath, AField);
  if Operators = [] then
    Exit;

  StoredCode := FPreferences.ReadString(FIdentity, FieldKey(AField.Id, 'Operator'), '');

  // A condicao gravada so e usada quando existe e pertence ao campo atual; caso contrario, aplica o padrao do tipo ou a
  // primeira condicao permitida.
  if not (TryFilterOperatorFromCode(StoredCode, Preferred) and (Preferred in Operators)) then
  begin
    Preferred := FilterDefaultOperator(AField.ValueType);
    if not (Preferred in Operators) then
    begin
      Preferred := Low(TFilterOperator);
      for Operator := Low(TFilterOperator) to High(TFilterOperator) do
        if Operator in Operators then
        begin
          Preferred := Operator;
          Break;
        end;
    end;
  end;

  if not (Preferred in Operators) then
    Exit;

  SelectOperator(Preferred);
  LoadFieldValues(AField, Preferred);
end;

procedure TfrmFilterFrame.LoadFieldValues(const AField: TFilterFieldDefinition; const AOperator: TFilterOperator);
var
  Arity: Integer;
  I: Integer;
  StoredValue: string;
  ParsedValue: TFilterValue;
  Option: TFilterOption;
  SelectedValues: TFilterValues;
  Value1: string;
  Value2: string;
begin
  if AField.IsEnumerated then
  begin
    ClearValues;
    if FPreferences <> nil then
    begin
      StoredValue := FPreferences.ReadString(FIdentity, FieldKey(AField.Id, 'Value1'), '');
      SelectedValues := nil;
      for Option in AField.Options do
        if StoredSelectionHasCode(StoredValue, Option.Code) then
          SelectedValues := SelectedValues + [TFilterValue.FromInteger(Option.Code)];

      if AField.SelectionMode = fsmMultiple then
      begin
        FSelectedValues := SelectedValues;
        UpdateSelectionSummary;
      end
      else if Length(SelectedValues) = 1 then
        for I := 0 to High(AField.Options) do
          if AField.Options[I].Code = SelectedValues[0].IntegerValue then
          begin
            cbValor.ItemIndex := I + 1;
            Break;
          end;
    end;
    Exit;
  end;

  Arity := FilterOperatorArity(AOperator);
  Value1 := '';
  Value2 := '';

  if FPreferences <> nil then
  begin
    if Arity >= 1 then
    begin
      StoredValue := FPreferences.ReadString(FIdentity, FieldKey(AField.Id, 'Value1'), '');
      if (not IsEditorBlank(StoredValue, edValor1.EditMask)) and
        TryParseFilterValue(StoredValue, AField.ValueType, ParsedValue) then
        Value1 := StoredValue;
    end;

    if Arity >= 2 then
    begin
      StoredValue := FPreferences.ReadString(FIdentity, FieldKey(AField.Id, 'Value2'), '');
      if (not IsEditorBlank(StoredValue, edValor2.EditMask)) and
        TryParseFilterValue(StoredValue, AField.ValueType, ParsedValue) then
        Value2 := StoredValue;
    end;
  end;

  AssignVerifiedPreference(edValor1, AField.ValueType, Value1);
  AssignVerifiedPreference(edValor2, AField.ValueType, Value2);

  if Arity = 0 then
    ClearValues;
end;

function TfrmFilterFrame.CurrentField(out AField: TFilterFieldDefinition): Boolean;
var
  RawIndex: NativeInt;
begin
  AField := Default(TFilterFieldDefinition);
  Result := False;

  if (cbCampo.ItemIndex < 0) or (cbCampo.ItemIndex >= Length(FDefinition.Fields)) then
    Exit;

  RawIndex := NativeInt(cbCampo.Items.Objects[cbCampo.ItemIndex]);
  if (RawIndex < 0) or (RawIndex > High(FDefinition.Fields)) then
    Exit;

  AField := FDefinition.Fields[Integer(RawIndex)];
  Result := True;
end;

function TfrmFilterFrame.CurrentOperator(out AOperator: TFilterOperator): Boolean;
var
  RawOperator: NativeInt;
begin
  AOperator := Low(TFilterOperator);
  Result := False;

  if (cbCondicao.ItemIndex < 0) or (cbCondicao.ItemIndex >= cbCondicao.Items.Count) then
    Exit;

  RawOperator := NativeInt(cbCondicao.Items.Objects[cbCondicao.ItemIndex]);
  if (RawOperator < Ord(Low(TFilterOperator))) or (RawOperator > Ord(High(TFilterOperator))) then
    Exit;

  AOperator := TFilterOperator(RawOperator);
  Result := True;
end;

procedure TfrmFilterFrame.ApplyOperator(const AOperator: TFilterOperator);
var
  Field: TFilterFieldDefinition;
  Mask: string;
  Arity: Integer;
begin
  if not CurrentField(Field) then
  begin
    edValor1.EditMask := '';
    edValor2.EditMask := '';
    lbValor1.Caption := 'Conteúdo';
    lbValor2.Caption := 'Conteúdo';
    UpdateArity;
    Exit;
  end;

  Mask := FilterMaskForOperator(Field, AOperator);
  if edValor1.EditMask <> Mask then
    edValor1.EditMask := Mask;
  if edValor2.EditMask <> Mask then
    edValor2.EditMask := Mask;

  Arity := FilterOperatorArity(AOperator);
  if Arity = 2 then
  begin
    if Field.ValueType in [fftDate, fftDateTime] then
    begin
      lbValor1.Caption := 'Data Inicial';
      lbValor2.Caption := 'Data Final';
    end
    else
    begin
      lbValor1.Caption := 'Valor Inicial';
      lbValor2.Caption := 'Valor Final';
    end;
  end
  else
  begin
    lbValor1.Caption := 'Conteúdo';
    lbValor2.Caption := 'Conteúdo';
  end;

  UpdateArity;

  // Operadores sem valor nao mantem conteudo nos editores.
  if Arity = 0 then
    ClearValues;
end;

procedure TfrmFilterFrame.PopulateOperators(const AField: TFilterFieldDefinition);
var
  Operators: TFilterOperatorSet;
  Operator: TFilterOperator;
  PreviousUpdating: Boolean;
begin
  Operators := FilterPathFieldOperators(FPath, AField);

  PreviousUpdating := FUpdating;
  FUpdating := True;
  try
    cbCondicao.Items.BeginUpdate;
    try
      cbCondicao.Items.Clear;
      for Operator := Low(TFilterOperator) to High(TFilterOperator) do
        if Operator in Operators then
          cbCondicao.Items.AddObject(FilterOperatorLabel(Operator), TObject(NativeInt(Ord(Operator))));
    finally
      cbCondicao.Items.EndUpdate;
    end;
  finally
    FUpdating := PreviousUpdating;
  end;
end;

procedure TfrmFilterFrame.PopulateValueOptions(const AField: TFilterFieldDefinition);
var
  Option: TFilterOption;
  PreviousUpdating: Boolean;
begin
  PreviousUpdating := FUpdating;
  FUpdating := True;
  try
    cbValor.Items.BeginUpdate;
    try
      cbValor.Items.Clear;
      if AField.IsEnumerated then
      begin
        cbValor.Items.Add('');
        for Option in AField.Options do
          cbValor.Items.Add(Option.Label_);
      end;
    finally
      cbValor.Items.EndUpdate;
    end;

    if cbValor.Items.Count > 0 then
      cbValor.ItemIndex := 0
    else
      cbValor.ItemIndex := -1;
  finally
    FUpdating := PreviousUpdating;
  end;
end;

procedure TfrmFilterFrame.ApplyField(const AField: TFilterFieldDefinition);
var
  PreviousUpdating: Boolean;
begin
  PopulateOperators(AField);
  PopulateValueOptions(AField);
  ClearValues;

  if cbCondicao.Items.Count = 0 then
  begin
    FActiveFieldId := '';
    PreviousUpdating := FUpdating;
    FUpdating := True;
    try
      cbCondicao.ItemIndex := -1;
    finally
      FUpdating := PreviousUpdating;
    end;

    edValor1.EditMask := '';
    edValor2.EditMask := '';
    lbValor1.Caption := 'Conteúdo';
    lbValor2.Caption := 'Conteúdo';
    ClearValues;
    UpdateArity;
    Exit;
  end;

  LoadFieldPreferences(AField);
  FActiveFieldId := AField.Id;
end;

procedure TfrmFilterFrame.SelectOperator(const AOperator: TFilterOperator);
var
  Index: Integer;
  I: Integer;
  PreviousUpdating: Boolean;
begin
  Index := -1;

  for I := 0 to cbCondicao.Items.Count - 1 do
    if TFilterOperator(NativeInt(cbCondicao.Items.Objects[I])) = AOperator then
    begin
      Index := I;
      Break;
    end;

  if Index < 0 then
  begin
    UpdateArity;
    Exit;
  end;

  PreviousUpdating := FUpdating;
  FUpdating := True;
  try
    cbCondicao.ItemIndex := Index;
  finally
    FUpdating := PreviousUpdating;
  end;

  ApplyOperator(AOperator);
end;

procedure TfrmFilterFrame.UpdateArity;
var
  Field: TFilterFieldDefinition;
  Operator: TFilterOperator;
  Arity: Integer;
begin
  cbValor.Visible := False;
  cbValor.Enabled := False;
  edSelecao.Visible := False;
  edSelecao.Enabled := False;
  btnSelecionar.Visible := False;
  btnSelecionar.Enabled := False;

  if FTodosSelected then
  begin
    cbCondicao.Enabled := False;
    edValor1.Visible := True;
    edValor1.Enabled := False;
    edValor2.Enabled := False;
    btnAdicionar.Enabled := False;
    SetSecondValueVisible(False);
    Exit;
  end;

  if not CurrentField(Field) or not CurrentOperator(Operator) then
  begin
    cbCondicao.Enabled := False;
    edValor1.Visible := True;
    edValor1.Enabled := False;
    edValor2.Enabled := False;
    btnAdicionar.Enabled := False;
    SetSecondValueVisible(False);
    Exit;
  end;

  Arity := FilterOperatorArity(Operator);
  cbCondicao.Enabled := True;
  btnAdicionar.Enabled := True;
  lbValor1.Visible := True;

  if Field.IsEnumerated then
  begin
    edValor1.Visible := False;
    edValor1.Enabled := False;
    edValor2.Enabled := False;
    SetSecondValueVisible(False);

    if Field.SelectionMode = fsmMultiple then
    begin
      edSelecao.Visible := True;
      edSelecao.Enabled := True;
      btnSelecionar.Visible := True;
      btnSelecionar.Enabled := True;
    end
    else
    begin
      cbValor.Visible := True;
      cbValor.Enabled := True;
    end;
    Exit;
  end;

  case Arity of
    0:
      begin
        edValor1.Visible := True;
        edValor1.Enabled := False;
        edValor2.Enabled := False;
        SetSecondValueVisible(False);
        ClearValues;
      end;
    1:
      begin
        edValor1.Visible := True;
        edValor1.Enabled := True;
        edValor2.Enabled := False;
        SetSecondValueVisible(False);
      end;
  else
    begin
      edValor1.Visible := True;
      edValor1.Enabled := True;
      edValor2.Enabled := True;
      SetSecondValueVisible(True);
    end;
  end;
end;

function TfrmFilterFrame.AvailableContentWidth: Integer;
begin
  Result := pnFilterBottom.ClientWidth;
  if SplitterConteudo.Visible then
    Dec(Result, SplitterConteudo.Width);
  if pnBotoes.Visible then
    Dec(Result, pnBotoes.Width);
  if spliterBtn.Visible then
    Dec(Result, spliterBtn.Width);
end;

function TfrmFilterFrame.ContentFirstWidth(const AAvailableWidth: Integer): Integer;
begin
  if AAvailableWidth < 2 * MinPanelWidth then
    Exit(AAvailableWidth div 2);

  if FContentRatio > 0 then
    Result := Round(AAvailableWidth * FContentRatio)
  else
  begin
    // Sem arrasto, o primeiro painel fica alinhado ao divisor superior, em 207 px.
    if AAvailableWidth >= DefaultContentWidth + MinPanelWidth then
      Result := DefaultContentWidth
    else
      Result := AAvailableWidth - MinPanelWidth;
  end;

  if Result < MinPanelWidth then
    Result := MinPanelWidth;
  if Result > AAvailableWidth - MinPanelWidth then
    Result := AAvailableWidth - MinPanelWidth;
end;

procedure TfrmFilterFrame.ApplyContentRatio;
var
  AvailableWidth: Integer;
begin
  AvailableWidth := AvailableContentWidth;
  if AvailableWidth <= 0 then
    Exit;

  pnConteudo1.Width := ContentFirstWidth(AvailableWidth);
  FAppliedContentWidth := pnConteudo1.Width;
  SplitterConteudo.Left := pnConteudo1.Width;
end;

procedure TfrmFilterFrame.SetSecondValueVisible(AVisible: Boolean);
begin
  pnFilterBottom.DisableAlign;
  try
    if AVisible then
      pnConteudo1.Align := alLeft
    else
      pnConteudo1.Align := alClient;

    SplitterConteudo.Visible := AVisible;
    pnConteudo2.Visible := AVisible;

    if AVisible then
      ApplyContentRatio;
  finally
    pnFilterBottom.EnableAlign;
  end;
end;

procedure TfrmFilterFrame.UpdateCounter;
var
  Count: Integer;
  I: Integer;
  HintText: string;
begin
  lblContador.ShowHint := True;
  Count := Length(FAccumulated);

  if Count = 0 then
  begin
    lblContador.Caption := ' ';
    lblContador.Hint := 'Nenhum filtro adicionado.';
    Exit;
  end;

  lblContador.Caption := Format('+%d', [Count]);

  // O hint reproduz a lista acumulada, como referencia do filtro legado.
  HintText := '';
  for I := 0 to High(FAccumulated) do
  begin
    if I > 0 then
      HintText := HintText + sLineBreak + '-' + sLineBreak;

    HintText := HintText + FilterCriterionDisplayText(FAccumulated[I], FDefinition);
  end;

  lblContador.Hint := HintText;
end;

procedure TfrmFilterFrame.ClearValues;
begin
  edValor1.Clear;
  edValor2.Clear;
  FSelectedValues := nil;
  if cbValor.Items.Count > 0 then
    cbValor.ItemIndex := 0
  else
    cbValor.ItemIndex := -1;
  UpdateSelectionSummary;
end;

procedure TfrmFilterFrame.UpdateSelectionSummary;
var
  Field: TFilterFieldDefinition;
  Value: TFilterValue;
  Text: string;
begin
  Text := '';
  if CurrentField(Field) then
    for Value in FSelectedValues do
    begin
      if Text <> '' then
        Text := Text + ', ';
      Text := Text + Field.OptionLabel(Value.IntegerValue);
    end;

  edSelecao.Text := Text;
  edSelecao.Hint := Text;
end;

function TfrmFilterFrame.FormatCriterionValue(const AValue: TFilterValue; const AValueType: TFilterFieldType): string;
begin
  Result := '';
  if not FilterValueMatchesFieldType(AValue, AValueType) then
    Exit;

  case AValueType of
    fftString:
      Result := AValue.StringValue;
    fftInteger:
      Result := IntToStr(AValue.IntegerValue);
    fftInt64:
      Result := IntToStr(AValue.Int64Value);
    fftCurrency:
      Result := CurrToStr(AValue.CurrencyValue);
    fftDate:
      Result := FormatDateTime('dd/mm/yyyy', AValue.DateTimeValue);
    fftDateTime:
      Result := FormatDateTime('dd/mm/yyyy hh:nn:ss', AValue.DateTimeValue);
  else
    Result := '';
  end;
end;

procedure TfrmFilterFrame.ApplyCriterionValues(
  const AField: TFilterFieldDefinition; const ACriterion: TFilterCriterion);
var
  Arity: Integer;
  ValueText: string;
begin
  // O campo enumerado usa a aridade variavel do operador na lista.
  if AField.IsEnumerated then
  begin
    FSelectedValues := Copy(ACriterion.Values);
    UpdateSelectionSummary;
    Exit;
  end;

  Arity := FilterOperatorArity(ACriterion.Operator);
  if Length(ACriterion.Values) <> Arity then
  begin
    ClearValues;
    Exit;
  end;

  if Arity >= 1 then
  begin
    ValueText := FormatCriterionValue(ACriterion.Values[0], AField.ValueType);
    AssignCriterionText(edValor1, ValueText);
  end
  else
    edValor1.Clear;

  if Arity >= 2 then
  begin
    ValueText := FormatCriterionValue(ACriterion.Values[1], AField.ValueType);
    AssignCriterionText(edValor2, ValueText);
  end
  else
    edValor2.Clear;

  if Arity = 0 then
    ClearValues;
end;

function TfrmFilterFrame.ReadCurrentCriterion(out ACriterion: TFilterCriterion; out AMessage: string): Boolean;
var
  AHasInput: Boolean;
  AIsValid: Boolean;
begin
  TryBuildCurrentCriterion(ACriterion, AHasInput, AIsValid, AMessage);
  Result := AIsValid;
end;

function TfrmFilterFrame.TryBuildCriterionFor(const AField: TFilterFieldDefinition; const AOperator: TFilterOperator;
  const AValue1, AValue2: string; out ACriterion: TFilterCriterion; out AHasInput, AIsValid: Boolean;
  out AMessage: string): Boolean;
var
  Arity: Integer;
  I: Integer;
  RequiredTexts: array of string;
  Values: TFilterValues;
  ParsedValue: TFilterValue;
  HasAnyInput: Boolean;
  FieldCaptionText: string;
  Mask: string;
begin
  ACriterion := Default(TFilterCriterion);
  AHasInput := False;
  AIsValid := False;
  AMessage := '';
  Result := False;

  Arity := FilterOperatorArity(AOperator);
  ACriterion.FieldId := AField.Id;
  ACriterion.Operator := AOperator;

  // Operadores sem valor (Vazio, Nao vazio, Nulo, Nao nulo) formam um criterio completo assim que o campo e a condicao
  // estao definidos.
  if Arity = 0 then
  begin
    AHasInput := True;
    AIsValid := ValidateFilterCriterion(ACriterion, FDefinition, FPath, AMessage);
    Result := AIsValid;
    Exit;
  end;

  if AField.IsEnumerated then
  begin
    if AField.SelectionMode = fsmMultiple then
    begin
      if Length(FSelectedValues) = 0 then
        Exit;

      ACriterion.Values := Copy(FSelectedValues);
    end
    else if (cbValor.ItemIndex > 0) and (cbValor.ItemIndex <= Length(AField.Options)) then
      ACriterion.Values := [TFilterValue.FromInteger(AField.Options[cbValor.ItemIndex - 1].Code)]
    else
      Exit;

    AHasInput := True;
    AIsValid := ValidateFilterCriterion(ACriterion, FDefinition, FPath, AMessage);
    Result := AIsValid;
    Exit;
  end;

  FieldCaptionText := FrameFieldCaption(AField);

  SetLength(RequiredTexts, Arity);
  RequiredTexts[0] := AValue1;
  if Arity >= 2 then
    RequiredTexts[1] := AValue2;

  HasAnyInput := False;
  for I := 0 to High(RequiredTexts) do
  begin
    if I = 0 then
      Mask := edValor1.EditMask
    else
      Mask := edValor2.EditMask;

    if not IsEditorBlank(RequiredTexts[I], Mask) then
      HasAnyInput := True;
  end;

  // Editores completamente vazios representam ausencia de criterio corrente.
  if not HasAnyInput then
    Exit;

  AHasInput := True;

  for I := 0 to High(RequiredTexts) do
  begin
    if I = 0 then
      Mask := edValor1.EditMask
    else
      Mask := edValor2.EditMask;

    if IsEditorBlank(RequiredTexts[I], Mask) then
    begin
      if Arity = 2 then
      begin
        if I = 0 then
          AMessage := 'Informe o valor inicial.'
        else
          AMessage := 'Informe o valor final.';
      end
      else
        AMessage := 'Informe o valor do filtro.';

      Exit;
    end;
  end;

  // Mascara ativa com posicoes nao preenchidas caracteriza valor incompleto.
  if (not FilterMaskComplete(edValor1)) or ((Arity >= 2) and (not FilterMaskComplete(edValor2))) then
  begin
    AMessage := Format('O valor informado está incompleto para o campo "%s".', [FieldCaptionText]);
    Exit;
  end;

  SetLength(Values, Arity);
  for I := 0 to High(RequiredTexts) do
  begin
    if not TryParseFilterValue(RequiredTexts[I], AField.ValueType, ParsedValue) then
    begin
      AMessage := Format('O valor informado não é válido para o campo "%s".', [FieldCaptionText]);
      Exit;
    end;

    Values[I] := ParsedValue;
  end;

  ACriterion.Values := Values;
  AIsValid := ValidateFilterCriterion(ACriterion, FDefinition, FPath, AMessage);
  Result := AIsValid;
end;

function TfrmFilterFrame.TryBuildCurrentCriterion(out ACriterion: TFilterCriterion; out AHasInput, AIsValid: Boolean;
  out AMessage: string): Boolean;
var
  Field: TFilterFieldDefinition;
  Operator: TFilterOperator;
  Value1: string;
  Value2: string;
begin
  ACriterion := Default(TFilterCriterion);
  AHasInput := False;
  AIsValid := False;
  AMessage := '';
  Result := False;

  if FTodosSelected or (not CurrentField(Field)) or (not CurrentOperator(Operator)) then
    Exit;

  Value1 := edValor1.EditText;
  if FilterOperatorArity(Operator) >= 2 then
    Value2 := edValor2.EditText
  else
    Value2 := '';

  Result := TryBuildCriterionFor(Field, Operator, Value1, Value2, ACriterion, AHasInput, AIsValid, AMessage);
end;

function TfrmFilterFrame.IsEditorBlank(const AText, AMask: string): Boolean;
begin
  Result := FilterMaskTextIsBlank(AMask, AText);
end;

procedure TfrmFilterFrame.PersistActiveField;
var
  Field: TFilterFieldDefinition;
  Operator: TFilterOperator;
begin
  // O OnChange ja aponta para o novo campo, mas os editores e a condicao ainda representam o campo anterior. Persiste
  // esse estado antes de trocar.
  if FConfigured and (not FTodosSelected) and FDefinition.FindField(FActiveFieldId, Field) and
    CurrentOperator(Operator) then
    PersistFieldIfValid(Field, Operator);
end;

procedure TfrmFilterFrame.SelectFieldIndex(AFieldIndex: Integer);
var
  PreviousUpdating: Boolean;
begin
  PreviousUpdating := FUpdating;
  FUpdating := True;
  try
    cbCampo.ItemIndex := AFieldIndex;
  finally
    FUpdating := PreviousUpdating;
  end;
end;

procedure TfrmFilterFrame.FocusFirstContentField;
begin
  // O foco vai para o primeiro campo de conteudo disponivel; operadores sem valor mantem o foco onde estava.
  if cbValor.Visible and cbValor.Enabled and cbValor.CanFocus then
    cbValor.SetFocus
  else if edSelecao.Visible and edSelecao.Enabled and edSelecao.CanFocus then
    edSelecao.SetFocus
  else if edValor1.Visible and edValor1.Enabled and edValor1.CanFocus then
    edValor1.SetFocus;
end;

procedure TfrmFilterFrame.ReportarFeedback(const AMensagem: string);
begin
  if Assigned(FOnFeedback) then
    FOnFeedback(Self, AMensagem);
end;

function TfrmFilterFrame.TrySelectField(const AFieldId: string): Boolean;
var
  FieldIndex: Integer;
  Field: TFilterFieldDefinition;
begin
  Result := False;

  if (not FConfigured) or FSingleMode then
    Exit;

  FieldIndex := FDefinition.FieldIndex(AFieldId);
  if FieldIndex < 0 then
    Exit;

  // O mesmo campo preserva o conteudo digitado e apenas recebe o foco.
  if cbCampo.ItemIndex = FieldIndex then
  begin
    FocusFirstContentField;
    Exit(True);
  end;

  PersistActiveField;
  FTodosSelected := False;
  SelectFieldIndex(FieldIndex);
  if CurrentField(Field) then
    ApplyField(Field)
  else
    UpdateArity;

  FocusFirstContentField;
  Result := True;
end;

procedure TfrmFilterFrame.CampoChange(Sender: TObject);
var
  Field: TFilterFieldDefinition;
  Selected: Integer;
begin
  if FUpdating then
    Exit;

  PersistActiveField;

  Selected := cbCampo.ItemIndex;

  if (Selected >= 0) and (Selected < Length(FDefinition.Fields)) then
  begin
    FTodosSelected := False;
    if CurrentField(Field) then
      ApplyField(Field)
    else
      UpdateArity;
  end
  else if FDefinition.AllowAll and (Selected = Length(FDefinition.Fields)) then
  begin
    FTodosSelected := True;
    UpdateArity;
  end
  else
  begin
    FTodosSelected := False;
    UpdateArity;
  end;
end;

procedure TfrmFilterFrame.CondicaoChange(Sender: TObject);
var
  Field: TFilterFieldDefinition;
  Operator: TFilterOperator;
begin
  if FUpdating then
    Exit;

  if not CurrentOperator(Operator) then
  begin
    UpdateArity;
    Exit;
  end;

  ApplyOperator(Operator);

  // Persiste o estado corrente antes de recarregar os valores gravados.
  PersistCurrentIfValid;

  if CurrentField(Field) then
    LoadFieldValues(Field, Operator)
  else
    UpdateArity;
end;

procedure TfrmFilterFrame.ValorExit(Sender: TObject);
begin
  PersistCurrentIfValid;
end;

procedure TfrmFilterFrame.SelecionarClick(Sender: TObject);
var
  Field: TFilterFieldDefinition;
  Dialog: TfrmColumnSelection;
  Entries: TColumnSelectionEntries;
  Selection: TColumnSelectionResults;
  Option: TFilterOption;
  SelectedValues: TFilterValues;
  I: Integer;
begin
  if (not FConfigured) or (not CurrentField(Field)) or (not Field.IsEnumerated) then
    Exit;

  SetLength(Entries, Length(Field.Options));
  for I := 0 to High(Field.Options) do
  begin
    Option := Field.Options[I];
    Entries[I].Key := IntToStr(Option.Code);
    Entries[I].Title := Option.Label_;
    Entries[I].Checked := FilterValuesContain(FSelectedValues, Option.Code);
    Entries[I].Enabled := True;
  end;

  Dialog := TfrmColumnSelection.Create(nil);
  try
    Dialog.Caption := 'Filtro - ' + FrameFieldCaption(Field);
    Dialog.Configure(Entries);
    if Dialog.ShowModal <> mrOk then
      Exit;

    Selection := Dialog.CollectSelection;
    SelectedValues := nil;
    for Option in Field.Options do
      for I := 0 to High(Selection) do
        if (Selection[I].Key = IntToStr(Option.Code)) and Selection[I].Checked then
        begin
          SelectedValues := SelectedValues + [TFilterValue.FromInteger(Option.Code)];
          Break;
        end;

    FSelectedValues := SelectedValues;
    UpdateSelectionSummary;
    PersistCurrentIfValid;
  finally
    Dialog.Free;
  end;
end;

procedure TfrmFilterFrame.SelecaoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  Field: TFilterFieldDefinition;
begin
  if ((Key = VK_F4) and (Shift = [])) or ((Key = VK_DOWN) and (Shift = [ssAlt])) then
  begin
    Key := 0;
    if not CurrentField(Field) then
      Exit;

    if (FSelectionOpenHandle = Handle) and (FSelectionOpenFieldId = Field.Id) then
      Exit;

    FSelectionOpenHandle := Handle;
    FSelectionOpenFieldId := Field.Id;
    if not PostMessage(Handle, WM_ABRIR_SELECAO, 0, 0) then
    begin
      FSelectionOpenHandle := 0;
      FSelectionOpenFieldId := '';
    end;
  end;
end;

procedure TfrmFilterFrame.DestroyHandle;
begin
  FSelectionOpenHandle := 0;
  FSelectionOpenFieldId := '';
  inherited;
end;

procedure TfrmFilterFrame.WMAbrirSelecao(var AMessage: TMessage);
var
  Field: TFilterFieldDefinition;
  FieldId: string;
begin
  AMessage.Result := 0;

  // O pedido entregue so vale para o handle e o campo que o originaram.
  if FSelectionOpenHandle <> Handle then
    Exit;

  FSelectionOpenHandle := 0;
  FieldId := FSelectionOpenFieldId;
  FSelectionOpenFieldId := '';

  if (not CurrentField(Field)) or (Field.Id <> FieldId) then
    Exit;

  if (not edSelecao.HandleAllocated) or (not IsWindowVisible(edSelecao.Handle)) then
    Exit;

  SelecionarClick(edSelecao);
end;

procedure TfrmFilterFrame.SplitterConteudoMoved(Sender: TObject);
var
  AvailableWidth: Integer;
begin
  if not pnConteudo2.Visible then
    Exit;

  AvailableWidth := AvailableContentWidth;
  if AvailableWidth <= 0 then
    Exit;

  // Abaixo do minimo dos dois paineis a divisao fica ao meio, mesmo apos um clique no divisor.
  if AvailableWidth < 2 * MinPanelWidth then
  begin
    ApplyContentRatio;
    Exit;
  end;

  // O StopSizing dispara OnMoved sem arrasto; so a largura diferente da real aplicada confirma a mudanca.
  if pnConteudo1.Width = FAppliedContentWidth then
    Exit;

  FContentRatio := pnConteudo1.Width / AvailableWidth;
  FAppliedContentWidth := pnConteudo1.Width;
end;

procedure TfrmFilterFrame.FilterBottomResize(Sender: TObject);
begin
  if pnConteudo2.Visible then
    ApplyContentRatio;
end;

procedure TfrmFilterFrame.AdicionarClick(Sender: TObject);
var
  Criterion: TFilterCriterion;
  HasInput: Boolean;
  IsValid: Boolean;
  Message: string;
  I: Integer;
begin
  if FSingleMode then
    Exit;

  PersistCurrentIfValid;

  Criterion := Default(TFilterCriterion);
  HasInput := False;
  IsValid := False;
  Message := '';
  TryBuildCurrentCriterion(Criterion, HasInput, IsValid, Message);

  if not HasInput then
    Exit;

  if not IsValid then
  begin
    if Trim(Message) = '' then
      Message := 'O filtro informado não é válido.';

    ReportarFeedback(Message);
    Exit;
  end;

  // A duplicidade usa igualdade tipada, nao o texto exibido no menu.
  for I := 0 to High(FAccumulated) do
    if SameFilterCriterion(FAccumulated[I], Criterion) then
      Exit;

  // A lista guarda copias; os editores nao sao aliases dos itens.
  SetLength(FAccumulated, Length(FAccumulated) + 1);
  FAccumulated[High(FAccumulated)] := CloneFilterCriterion(Criterion);

  UpdateCounter;
end;

procedure TfrmFilterFrame.ContadorClick(Sender: TObject);
var
  Item: TMenuItem;
  I: Integer;
begin
  if Length(FAccumulated) = 0 then
    Exit;

  // O menu pertence ao frame para manter seus eventos validos apos Popup.
  if FContadorMenu = nil then
    FContadorMenu := TPopupMenu.Create(Self);

  FContadorMenu.Items.Clear;
  for I := 0 to High(FAccumulated) do
  begin
    Item := TMenuItem.Create(FContadorMenu);
    Item.Caption := FilterCriterionDisplayText(FAccumulated[I], FDefinition);
    Item.Tag := I;
    Item.OnClick := RemoverItemClick;
    FContadorMenu.Items.Add(Item);
  end;

  Item := TMenuItem.Create(FContadorMenu);
  Item.Caption := '-';
  FContadorMenu.Items.Add(Item);

  Item := TMenuItem.Create(FContadorMenu);
  Item.Caption := 'Limpar todos';
  Item.Tag := -1;
  Item.OnClick := RemoverItemClick;
  FContadorMenu.Items.Add(Item);

  FContadorMenu.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
end;

procedure TfrmFilterFrame.RemoverItemClick(Sender: TObject);
var
  Index: Integer;
  I: Integer;
begin
  if not (Sender is TMenuItem) then
    Exit;

  Index := Integer(TMenuItem(Sender).Tag);

  if Index < -1 then
    Exit;

  // Tag -1 representa a acao de limpar toda a lista acumulada.
  if Index = -1 then
  begin
    SetLength(FAccumulated, 0);
    UpdateCounter;
    Exit;
  end;

  if Index > High(FAccumulated) then
    Exit;

  for I := Index to High(FAccumulated) - 1 do
    FAccumulated[I] := FAccumulated[I + 1];

  SetLength(FAccumulated, Length(FAccumulated) - 1);
  UpdateCounter;
end;

procedure TfrmFilterFrame.Configure(const ADefinition: TFilterDefinition; const APreferences: ILocalPreferences;
  const AIdentity: string; APath: TFilterPath);
var
  I: Integer;
  PreviousUpdating: Boolean;
begin
  if FConfigured then
    raise Exception.Create('O frame de filtros já foi configurado.');

  if APreferences = nil then
    raise Exception.Create('As preferências locais do frame de filtros não foram informadas.');

  if Trim(AIdentity) = '' then
    raise Exception.Create('A identidade do frame de filtros não foi informada.');

  FDefinition := ADefinition;
  FPreferences := APreferences;
  FIdentity := AIdentity;
  FPath := APath;
  FActiveFieldId := '';
  FSingleMode := False;

  PreviousUpdating := FUpdating;
  FUpdating := True;
  try
    cbCampo.Items.BeginUpdate;
    try
      cbCampo.Items.Clear;
      for I := 0 to High(FDefinition.Fields) do
        cbCampo.Items.AddObject(FrameFieldCaption(FDefinition.Fields[I]), TObject(NativeInt(I)));

      if FDefinition.AllowAll then
        cbCampo.Items.AddObject('Todos', nil);
    finally
      cbCampo.Items.EndUpdate;
    end;
  finally
    FUpdating := PreviousUpdating;
  end;

  RestorePreferences;

  FConfigured := True;
end;

procedure TfrmFilterFrame.ConfigureSingle(const ADefinition: TFilterDefinition;
  const ACriterion: TFilterCriterion; APath: TFilterPath);
var
  I: Integer;
  FieldIndex: Integer;
  Field: TFilterFieldDefinition;
  PreviousUpdating: Boolean;
begin
  if FConfigured then
    raise Exception.Create('O frame de filtros já foi configurado.');

  FieldIndex := ADefinition.FieldIndex(ACriterion.FieldId);
  if FieldIndex < 0 then
    raise Exception.Create('O campo do filtro não pertence à definição informada.');

  FDefinition := ADefinition;
  FPreferences := nil;
  FIdentity := '';
  FPath := APath;
  FActiveFieldId := '';
  FSingleMode := True;
  FTodosSelected := False;
  FAccumulated := nil;

  PreviousUpdating := FUpdating;
  FUpdating := True;
  try
    cbCampo.Items.BeginUpdate;
    try
      cbCampo.Items.Clear;
      for I := 0 to High(FDefinition.Fields) do
        cbCampo.Items.AddObject(FrameFieldCaption(FDefinition.Fields[I]), TObject(NativeInt(I)));

      cbCampo.ItemIndex := FieldIndex;
    finally
      cbCampo.Items.EndUpdate;
    end;
  finally
    FUpdating := PreviousUpdating;
  end;

  // O campo e fixo: o modal representa um criterio vinculado a celula ou ao criterio existente. A inclusao acumulada e
  // o contador nao se aplicam.
  cbCampo.Enabled := False;
  btnAdicionar.Visible := False;
  btnAdicionar.Enabled := False;
  lblContador.Visible := False;
  pnBotoes.Visible := False;
  spliterBtn.Visible := False;

  Field := FDefinition.Fields[FieldIndex];
  if not (ACriterion.Operator in FilterPathFieldOperators(FPath, Field)) then
    raise Exception.Create('A condição do filtro não é permitida para o campo informado.');

  PopulateOperators(Field);
  SelectOperator(ACriterion.Operator);
  ApplyCriterionValues(Field, ACriterion);
  FActiveFieldId := Field.Id;
  FConfigured := True;
end;

function TfrmFilterFrame.CollectCriteria: TFilterCriteriaResult;
var
  CurrentCriterion: TFilterCriterion;
  HasInput: Boolean;
  IsValid: Boolean;
  Message: string;
  Collected: TFilterCriteria;
  I: Integer;
  IsDuplicate: Boolean;
begin
  if not FConfigured then
    raise Exception.Create('O frame de filtros ainda não foi configurado.');

  if FSingleMode then
    raise Exception.Create('O frame de filtros está no modo de critério único.');

  // A coleta tambem grava o criterio corrente valido, mesmo sem "+".
  PersistCurrentIfValid;

  if FTodosSelected then
    Exit(TFilterCriteriaResult.NoUserFilters(True));

  CurrentCriterion := Default(TFilterCriterion);
  HasInput := False;
  IsValid := False;
  Message := '';
  TryBuildCurrentCriterion(CurrentCriterion, HasInput, IsValid, Message);

  // Entrada parcial ou invalida nunca e mascarada pela lista acumulada.
  if HasInput and (not IsValid) then
    Exit(TFilterCriteriaResult.Invalid(Message));

  Collected := CloneFilterCriteria(FAccumulated);

  if IsValid then
  begin
    IsDuplicate := False;
    for I := 0 to High(FAccumulated) do
      if SameFilterCriterion(FAccumulated[I], CurrentCriterion) then
      begin
        IsDuplicate := True;
        Break;
      end;

    if not IsDuplicate then
    begin
      SetLength(Collected, Length(Collected) + 1);
      Collected[High(Collected)] := CloneFilterCriterion(CurrentCriterion);
    end;
  end;

  if Length(Collected) = 0 then
    Result := TFilterCriteriaResult.NoUserFilters(False)
  else
    Result := TFilterCriteriaResult.Valid(Collected);
end;

function TfrmFilterFrame.CollectSingleCriterion(out ACriterion: TFilterCriterion; out AMessage: string): Boolean;
begin
  if not FConfigured then
    raise Exception.Create('O frame de filtros ainda não foi configurado.');

  // No modo de criterio unico a coleta usa somente os editores correntes; a lista acumulada e as preferencias locais
  // nao participam.
  Result := ReadCurrentCriterion(ACriterion, AMessage);
  if (not Result) and (Trim(AMessage) = '') then
    AMessage := 'Informe o valor do filtro.';
end;

end.
