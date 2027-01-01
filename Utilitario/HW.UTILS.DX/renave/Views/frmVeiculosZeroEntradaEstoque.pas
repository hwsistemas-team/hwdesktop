unit frmVeiculosZeroEntradaEstoque;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Data.DB, Vcl.Grids,
  Vcl.DBGrids, Vcl.Buttons, DataSnap.DBClient, Vcl.ComCtrls, Vcl.StdCtrls,
  uClasseConexao, BaseUseCaseRenave, System.Net.URLClient,
  System.Net.HttpClient, System.Net.HttpClientComponent, Vcl.Menus, RenaveRepo,
  Vcl.DBCtrls, Vcl.Mask, IdBaseComponent,
  IdCoder, IdCoder3to4, IdCoderMIME, AuxiliarCidadeModel;

type
  TformVeiculosZeroEntradaEstoque = class(TForm)
    TimerEstoque: TTimer;
    popMenu: TPopupMenu;
    Ajustardadoshodometro1: TMenuItem;
    Atualizarestoquerenave1: TMenuItem;
    page: TPageControl;
    ts_estoque: TTabSheet;
    ts_renave: TTabSheet;
    pn_estoque: TPanel;
    Panel2: TPanel;
    bt_check_all: TSpeedButton;
    bt_uncheck_all: TSpeedButton;
    bt_actions: TSpeedButton;
    btEntrarComEstoque: TBitBtn;
    Panel3: TPanel;
    Splitter1: TSplitter;
    grid_est: TDBGrid;
    pnProgress: TPanel;
    lbProgress: TLabel;
    ProgressBar: TProgressBar;
    pn_error: TPanel;
    memoLog: TMemo;
    Panel1: TPanel;
    bt_close_pnerro: TSpeedButton;
    Panel4: TPanel;
    Panel5: TPanel;
    Panel6: TPanel;
    grid_est_renave: TDBGrid;
    N1: TMenuItem;
    ts_cidade: TTabSheet;
    Panel7: TPanel;
    Panel8: TPanel;
    Panel9: TPanel;
    btSairComEstoque: TBitBtn;
    Label1: TLabel;
    lb_mun_renave: TLabel;
    Label3: TLabel;
    btConfirmarMunicipio: TBitBtn;
    Panel10: TPanel;
    bt_cidade_voltar_para_estoque: TBitBtn;
    combo_cidades: TComboBox;
    Panel11: TPanel;
    bt_renave_voltar_para_estoque: TBitBtn;
    ts_solicitacao_saida: TTabSheet;
    Panel12: TPanel;
    Panel13: TPanel;
    bt_solicitar_saida_confirmar_para_estoque: TBitBtn;
    Panel14: TPanel;
    bt_solicitar_saida_voltar_para_estoque: TBitBtn;
    Panel15: TPanel;
    Label2: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    ComboBox1: TComboBox;
    Label6: TLabel;
    MaskEdit1: TMaskEdit;
    Label7: TLabel;
    MaskEdit2: TMaskEdit;
    Label8: TLabel;
    MaskEdit3: TMaskEdit;
    Label9: TLabel;
    MaskEdit4: TMaskEdit;
    AjustarcidadeRENAVEdocliente1: TMenuItem;
    VisualizarestoqueRENAVEdoitem1: TMenuItem;
    btPdfAtpv: TBitBtn;
    btCancelarEntrada: TBitBtn;
    btCancelarSaida: TBitBtn;
    N2: TMenuItem;
    VeculosZeropendentesdeentrada1: TMenuItem;
    N3: TMenuItem;
    Meusdadosecertificado1: TMenuItem;
    btDevolucaoMontadora: TBitBtn;
    Configuraoresponsvel1: TMenuItem;
    btFecharAplicativoComEstoque: TBitBtn;
    ts_estoque_empl: TTabSheet;
    pn_estoque_empl: TPanel;
    Panel34: TPanel;
    bt_check_all_empl: TSpeedButton;
    bt_uncheck_all_empl: TSpeedButton;
    SpeedButton6: TSpeedButton;
    btFecharAplicativoComEstoqueUsado: TBitBtn;
    Panel35: TPanel;
    Splitter5: TSplitter;
    grid_est_empl: TDBGrid;
    pnProgressEmpl: TPanel;
    ProgressBarEmpl: TProgressBar;
    pn_error_empl: TPanel;
    memoLogEmpl: TMemo;
    Panel38: TPanel;
    bt_close_pnerro_empl: TSpeedButton;
    btEntrarComEstoqueEmpl: TBitBtn;
    btPdfAtpvEmpl: TBitBtn;
    btSairComEstoqueEmpl: TBitBtn;
    btAssinarAtpvEmpl: TBitBtn;
    btTermoEntradaEmpl: TBitBtn;
    btTermoSaidaEmpl: TBitBtn;
    lbProgressEmpl: TLabel;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
    procedure TimerEstoqueTimer(Sender: TObject);
    procedure btEntrarComEstoqueClick(Sender: TObject);
    procedure memoLogChange(Sender: TObject);
    procedure bt_close_pnerroClick(Sender: TObject);
    procedure grid_estDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure grid_estMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure grid_estKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure grid_estDblClick(Sender: TObject);
    procedure grid_estCellClick(Column: TColumn);
    procedure bt_check_allClick(Sender: TObject);
    procedure bt_uncheck_allClick(Sender: TObject);
    procedure Ajustardadoshodometro1Click(Sender: TObject);
    procedure bt_actionsClick(Sender: TObject);
    procedure bt_renave_voltar_para_estoqueClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure btSairComEstoqueClick(Sender: TObject);
    procedure btConfirmarMunicipioClick(Sender: TObject);
    procedure AjustarcidadeRENAVEdocliente1Click(Sender: TObject);
    procedure VisualizarestoqueRENAVEdoitem1Click(Sender: TObject);
    procedure Atualizarestoquerenave1Click(Sender: TObject);
    procedure btPdfAtpvClick(Sender: TObject);
    procedure btCancelarEntradaClick(Sender: TObject);
    procedure VeculosZeropendentesdeentrada1Click(Sender: TObject);
    procedure Meusdadosecertificado1Click(Sender: TObject);
    procedure btDevolucaoMontadoraClick(Sender: TObject);
    procedure Configuraoresponsvel1Click(Sender: TObject);
    procedure bt_cidade_voltar_para_estoqueClick(Sender: TObject);
    procedure bt_solicitar_saida_voltar_para_estoqueClick(Sender: TObject);
    procedure btFecharAplicativoComEstoqueClick(Sender: TObject);
    procedure bt_close_pnerro_emplClick(Sender: TObject);
    procedure memoLogEmplChange(Sender: TObject);
    procedure bt_check_all_emplClick(Sender: TObject);
    procedure bt_uncheck_all_emplClick(Sender: TObject);
    procedure btCancelarSaidaClick(Sender: TObject);
    procedure grid_est_emplCellClick(Column: TColumn);
    procedure grid_est_emplDblClick(Sender: TObject);
    procedure grid_est_emplDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure grid_est_emplKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure grid_est_emplMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure btEntrarComEstoqueEmplClick(Sender: TObject);
    procedure btSairComEstoqueEmplClick(Sender: TObject);
  private
    FnfId: Integer;
    Fchassis: TArray<string>;

    dataSetEstoque: TConexao_OOP;
    dataSetEstoqueZero: TConexao_OOP;
    dataSetEstoqueEmpl: TConexao_OOP;

    dataSetRenave: TConexao_OOP;
    //FcpfResponsanvel: string;
    FuseCaseBase: TUseCaseBaseRenave;

    procedure disableControls;
    procedure EnableControls;

    function SplitEmails(const AInput: string): TArray<string>;
    function IsValidEmailFormat(const AEmail: string): Boolean;
    procedure AtualizarEstoqueRenave(dataSetEstoque: TConexao_OOP; chs: TArray<string>);
    procedure HandleVinculoCidadeIBGE(payload: TAuxiliarCidadeModel);
  public
    property nfId: Integer read FnfId write FnfId;
    property chassis: TArray<string> read Fchassis write Fchassis;
    //property cpfResponsanvel: string read FcpfResponsanvel write FcpfResponsanvel;
    property useCaseBase: TUseCaseBaseRenave read FuseCaseBase write FuseCaseBase;
  end;

var
  formVeiculosZeroEntradaEstoque: TformVeiculosZeroEntradaEstoque;
  
implementation

uses
  System.StrUtils,
  System.RegularExpressions,
  Winapi.ShellApi,
  hw_utils,
  Hw.Convert,
  ApiRenave,
  hw_win_utils,
  rnv_municipio_class,
  MunicipioRenaveModel,
  VeiculoDadosHodometroModel,
  VeiculoEstoqueModel,
  VeiculoZeroKmPendenteEntradaEstoqueModel,
  UseCaseVeiculosZeroPendentes,
  UseCaseSelectCertificate,
  SolicitacaoEntradaEstoqueZeroModel,
  SolicitacaoSaidaEstoqueZeroModel,
  SolicitacaoCancelamentoEntradaZeroKmModel,
  SolicitacaoCancelamentoSaidaZeroKmModel,
  SolicitacaoEntradaConsignadoModel,
  SolicitacaoCancelamentoConsignadoModel,
  SolicitacaoEntradaEstoqueTerceiroEmplacadoModel,
  SolicitacaoEntradaEstoqueProprioEmplacadoModel,
  SolicitacaoCancelamentoEntradaEmplacadoModel,
  SolicitacaoCancelamentoSaidaEmplacadoModel,
  frmInformarDadosHodometro,
  frmSolicitacaoDevolucaoMontadoraVeiculoZero,
  frmInformarDadosCrv;

function hw_config_sistema_dx( pChaveIdent, pUsuario: WideString; pCodEmpresa, pNivel: Integer): Integer; stdcall; external 'cons40.dll';

{$R *.dfm}

procedure TformVeiculosZeroEntradaEstoque.AjustarcidadeRENAVEdocliente1Click(
  Sender: TObject);
begin
  memoLog.Lines.Clear;

  if page.ActivePage = ts_estoque_empl then
    dataSetEstoque := dataSetEstoqueEmpl
  else
    dataSetEstoque := dataSetEstoqueZero;

  Screen.Cursor := crHourGlass;
  try

    var api := TApiRenaveSingleton.GetInstance();
    var repo := TRenaveRepoSingleton.GetInstance();

    var payload := repo.GetSolicitacaoSaida(dataSetEstoque.fstr('chassi'), dataSetEstoque.fint('nf_id'));

    if not Assigned(payload) then
    begin
      ShowErro('Dados não encontrados');
      Exit;
    end;

    if (payload.comprador.endereco.codigoMunicipio = 0) then
    begin
      ShowAtencao('Código do município precisa ser vinculado com o cadastro de municípios do ERP' + sLineBreak +
                  'Por favor selecione na tela seguinte o munícipio do cadastro do RENAVE');

      HandleVinculoCidadeIBGE(payload.helperCidade);

      Exit;
    end;

    dataSetEstoque.DataSet.CancelUpdates;
    dataSetEstoque.Refresh;

  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.Ajustardadoshodometro1Click(
  Sender: TObject);
var
  payload: TArray<TVeiculoDadosHodometroModel>;
  dataSetEstoque: TConexao_OOP;
begin
  var repo := TRenaveRepoSingleton.GetInstance();

  if not repo.Auditor.Processo('RNV011')
    .Alterar.Permitido then
    Exit;

  if page.ActivePage = ts_estoque_empl then
    dataSetEstoque := dataSetEstoqueEmpl
  else
    dataSetEstoque := dataSetEstoqueZero;

  payload := [];

  Application.CreateForm(TformInformarDadosHodometro, formInformarDadosHodometro);

  formInformarDadosHodometro.dataMedicao := dataSetEstoque.fdatet('datahoramedicaohodometro');
  formInformarDadosHodometro.kmhodometro := dataSetEstoque.fint('kmhodometro');

  try
    if formInformarDadosHodometro.ShowModal = IDOK then
    begin
      disableControls;
      try
        dataSetEstoque.prepare_loop('sel = ''S'' ').Last.First;
        while not dataSetEstoque.Eof do
        begin
          var veiculo := TVeiculoDadosHodometroModel.Create;
          veiculo.veiculoId := dataSetEstoque.fint('codigo');
          veiculo.chassi := dataSetEstoque.fstr('chassi');
          veiculo.dataMedicao := formInformarDadosHodometro.dataMedicao;
          veiculo.valorHodometro := formInformarDadosHodometro.kmhodometro;

          payload := payload + [veiculo];

          dataSetEstoque.Next;
        end;

        try

          TRenaveRepoSingleton.GetInstance().PostDadosHodometro(payload);

          dataSetEstoque.DataSet.CancelUpdates;
          dataSetEstoque.Refresh;

        except on E: Exception do
          begin
            if page.ActivePage = ts_estoque_empl then
            begin
              memoLogEmpl.Lines.Add(Format('%s', [e.Message]));
              memoLogEmpl.Lines.Add('-');
            end
            else
            begin
              memoLog.Lines.Add(Format('%s', [e.Message]));
              memoLog.Lines.Add('-');
            end
          end;
        end;

      finally
        dataSetEstoque.prepare_loop_done();
        EnableControls;
      end;
    end;

  finally
    formInformarDadosHodometro.Free;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.AtualizarEstoqueRenave(dataSetEstoque: TConexao_OOP; chs: TArray<string>);
var
  pends: TArray<TVeiculoZeroKmPendenteEntradaEstoqueModel>;
  estoques: TArray<TVeiculoEstoqueModel>;
begin
  TimerEstoque.Enabled := False;
  disableControls;
  try
    lbProgress.Caption := 'Obtendo estoque RENAVE';
    ProgressBar.Min := 0;
    ProgressBar.Position := 0;

    var api := TApiRenaveSingleton.GetInstance();
    var repo := TRenaveRepoSingleton.GetInstance();

    for var chassi in chs do
    begin
      pends := api.GetVeiculoZeroKmPendenteEntradaEstoque(chassi);
      for var pend in pends do
      begin
        memoLog.Lines.Add(Format('%s - %s - ENTRADA PENDENTE', [pend.chassi, DateTimeToStr(pend.dataHoraCadastro)]));
        memoLog.Lines.Add('-');
      end;

      api.raiseError := False;
      estoques := api.GetVeiculoEstoque(dataSetEstoque.fstr('chassi'), '', dataSetEstoque.fstr('placa'));

      repo.PostEstoqueVeiculo(estoques);

      if not api.LastErrorApi.IsEmpty then
      begin
        memoLog.Lines.Add(api.LastErrorApi);
        memoLog.Lines.Add('-');

        memoLogEmpl.Lines.Add(api.LastErrorApi);
        memoLogEmpl.Lines.Add('-');
      end;
    end;

  finally
    dataSetEstoque.prepare_loop_done();
    EnableControls;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.Atualizarestoquerenave1Click(
  Sender: TObject);
var
  chs: TArray<string>;
  dataSetEstoque: TConexao_OOP;
begin
  try
    chs := [];

    if page.ActivePage = ts_estoque_empl then
      dataSetEstoque := dataSetEstoqueEmpl
    else
      dataSetEstoque := dataSetEstoqueZero;

    disableControls;
    try
      dataSetEstoque.prepare_loop('sel = ''S'' ').Last.First;

      if dataSetEstoque.DataSet.RecordCount = 0 then
        ShowAtencao('Nenhum registro selecionado');

      while not dataSetEstoque.Eof do
      begin
        chs := chs + [dataSetEstoque.fstr('chassi')];

        dataSetEstoque.Next;
      end;

    finally
      dataSetEstoque.prepare_loop_done();
      EnableControls;
    end;

    AtualizarEstoqueRenave(dataSetEstoque, chs);

    dataSetEstoque.Refresh;
  except on E: Exception do
    begin
      ShowAtencao(e.Message);
    end;
  end;

end;

procedure TformVeiculosZeroEntradaEstoque.btFecharAplicativoComEstoqueClick(Sender: TObject);
begin
  Close;
end;

procedure TformVeiculosZeroEntradaEstoque.btPdfAtpvClick(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;

  if page.ActivePage = ts_estoque_empl then
    dataSetEstoque := dataSetEstoqueEmpl
  else
    dataSetEstoque := dataSetEstoqueZero;

  try
    var api := TApiRenaveSingleton.GetInstance();

    api.raiseError := False;
    var atpv := api.GetPdfAtpv(dataSetEstoque.fstr('chassi'));

    if not api.LastErrorApi.IsEmpty then
    begin
      memoLog.Lines.Add(api.LastErrorApi);
      memoLog.Lines.Add('-');
      Exit;
    end;

    if Assigned(atpv) then
    begin

      var Decoder := TIdDecoderMIME.Create(nil);
      var MStream := TMemoryStream.Create;
      try
        Decoder.DecodeStream(atpv.pdfAtpvBase64, MStream);

        var fileName := GetFileNameRandom('', 'pdf');

        MStream.SaveToFile(fileName);

        ShellExecute(Application.Handle, 'open', PWideChar(fileName), '', '',SW_SHOWNORMAL);


//        CreateProcessSimple(fileName);

      finally
        FreeAndNil(Decoder);
        FreeAndNil(MStream);
      end;
    end;

  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btCancelarEntradaClick(
  Sender: TObject);
var
  dataCanc: TDateTime;
  processo: string;
  chs: TArray<string>;
begin

  try
    var repo := TRenaveRepoSingleton.GetInstance();

    processo := '';
    if dataSetRenave.fstr('tipv_veiculo') = 'C' then
      processo := 'RNV012'
    else if trim(dataSetRenave.fstr('placa')) <> '' then
      processo := 'RNV014'
    else if trim(dataSetRenave.fstr('placa')) = '' then
      processo := 'RNV004';

    if trim(processo) <> '' then
      if not repo.Auditor.Processo(processo).SetMensagem('Chassi ' + dataSetRenave.fstr('chassi') )
        .Cancelar.Permitido then
        Exit;

    if dataSetRenave.fstr('tipv_veiculo') = 'C' then
    begin
      var payload := TSolicitacaoCancelamentoConsignadoModel.Create;

      payload.cpfOperadorResponsavel := repo.cpfResponsavel;

      payload.veiculo := TVeiculoCancelamentoConsignadoModel.Create;
      payload.veiculo.placa := dataSetRenave.fstr('placa');

      payload.veiculo.renavam := dataSetRenave.fstr('renavam');
      payload.veiculo.numeroCrv := dataSetRenave.fstr('Numero CRV');
      payload.veiculo.codigoSegurancaCrv := dataSetRenave.fstr('Cod segur CRV');

      if (trim(payload.veiculo.renavam) = '') or (trim(payload.veiculo.numeroCrv) = '') or (trim(payload.veiculo.codigoSegurancaCrv) = '') then
      begin
        try
          Application.CreateForm(TformInformarDadosCrv, formInformarDadosCrv);

          formInformarDadosCrv.lb_inf_chassi.Caption := dataSetRenave.fstr('chassi');
          formInformarDadosCrv.lb_inf_placa.Caption := dataSetRenave.fstr('placa');

          formInformarDadosCrv.lb_renavam.Visible := trim(payload.veiculo.renavam) = '';
          formInformarDadosCrv.ed_renavam.Visible := trim(payload.veiculo.renavam) = '';

          formInformarDadosCrv.lb_tipo_crv.Visible := False;
          formInformarDadosCrv.cb_tipo_crv.Visible := False;

          formInformarDadosCrv.lb_num_crv.Visible := trim(payload.veiculo.numeroCrv) = '';
          formInformarDadosCrv.ed_num_crv.Visible := trim(payload.veiculo.numeroCrv) = '';

          formInformarDadosCrv.lb_cod_seg_crv.Visible := trim(payload.veiculo.codigoSegurancaCrv) = '';
          formInformarDadosCrv.ed_cod_seg_crv.Visible := trim(payload.veiculo.codigoSegurancaCrv) = '';

          formInformarDadosCrv.ed_renavam.Text := payload.veiculo.renavam;
          formInformarDadosCrv.ed_num_crv.Text := payload.veiculo.numeroCrv;
          formInformarDadosCrv.ed_cod_seg_crv.Text := payload.veiculo.codigoSegurancaCrv;

          if formInformarDadosCrv.ShowModal <> mrOk then
            Exit;

          if (trim(payload.veiculo.renavam) = '') then
            payload.veiculo.renavam := formInformarDadosCrv.ed_renavam.Text;

          if (trim(payload.veiculo.numeroCrv) = '') then
            payload.veiculo.numeroCrv := formInformarDadosCrv.ed_num_crv.Text;

          if (trim(payload.veiculo.codigoSegurancaCrv) = '') then
            payload.veiculo.codigoSegurancaCrv := formInformarDadosCrv.ed_cod_seg_crv.Text;
        finally
          formInformarDadosCrv.Free;
        end;
      end;

      var estoque := TApiRenaveSingleton.GetInstance().PostConsignadoSolicitarCancelamento(payload);

      if not estoque then
        Exit;

      chs := [];
      chs := chs + [dataSetRenave.fstr('chassi')];

      AtualizarEstoqueRenave(dataSetEstoque, chs);
    end
    else if trim(dataSetRenave.fstr('placa')) <> '' then
    begin
      var payload := TSolicitacaoCancelamentoEntradaEstoqueEmplacadoModel.Create;

      payload.cpfOperadorResponsavel := repo.cpfResponsavel;
      payload.dataCancelamentoEstoque := Now;

      payload.veiculo := TVeiculoCancelamentoEntradaEstoqueEmplacadoModel.Create;
      payload.veiculo.placa := dataSetRenave.fstr('placa');

      payload.veiculo.renavam := dataSetRenave.fstr('renavam');
      payload.veiculo.numeroCrv := dataSetRenave.fstr('Numero CRV');
      payload.veiculo.codigoSegurancaCrv := dataSetRenave.fstr('Cod segur CRV');

      if (trim(payload.veiculo.renavam) = '') or (trim(payload.veiculo.numeroCrv) = '') or (trim(payload.veiculo.codigoSegurancaCrv) = '') then
      begin
        try
          Application.CreateForm(TformInformarDadosCrv, formInformarDadosCrv);

          formInformarDadosCrv.lb_inf_chassi.Caption := dataSetRenave.fstr('chassi');
          formInformarDadosCrv.lb_inf_placa.Caption := dataSetRenave.fstr('placa');

          formInformarDadosCrv.lb_renavam.Visible := trim(payload.veiculo.renavam) = '';
          formInformarDadosCrv.ed_renavam.Visible := trim(payload.veiculo.renavam) = '';

          formInformarDadosCrv.lb_tipo_crv.Visible := False;
          formInformarDadosCrv.cb_tipo_crv.Visible := False;

          formInformarDadosCrv.lb_num_crv.Visible := trim(payload.veiculo.numeroCrv) = '';
          formInformarDadosCrv.ed_num_crv.Visible := trim(payload.veiculo.numeroCrv) = '';

          formInformarDadosCrv.lb_cod_seg_crv.Visible := trim(payload.veiculo.codigoSegurancaCrv) = '';
          formInformarDadosCrv.ed_cod_seg_crv.Visible := trim(payload.veiculo.codigoSegurancaCrv) = '';

          formInformarDadosCrv.ed_renavam.Text := payload.veiculo.renavam;
          formInformarDadosCrv.ed_num_crv.Text := payload.veiculo.numeroCrv;
          formInformarDadosCrv.ed_cod_seg_crv.Text := payload.veiculo.codigoSegurancaCrv;

          if formInformarDadosCrv.ShowModal <> mrOk then
            Exit;

          if (trim(payload.veiculo.renavam) = '') then
            payload.veiculo.renavam := formInformarDadosCrv.ed_renavam.Text;

          if (trim(payload.veiculo.numeroCrv) = '') then
            payload.veiculo.numeroCrv := formInformarDadosCrv.ed_num_crv.Text;

          if (trim(payload.veiculo.codigoSegurancaCrv) = '') then
            payload.veiculo.codigoSegurancaCrv := formInformarDadosCrv.ed_cod_seg_crv.Text;
        finally
          formInformarDadosCrv.Free;
        end;
      end;

      var estoque := TApiRenaveSingleton.GetInstance().PostCancelamentoEntradaEstoqueEmplacado(payload);

      if Assigned(estoque) then
        repo.PostEstoqueVeiculo([estoque]);
    end
    else if trim(dataSetRenave.fstr('placa')) = '' then
    begin
      var payload := TSolicitacaoCancelamentoEntradaZeroKmModel.Create;

      payload.cpfOperadorResponsavel := repo.cpfResponsavel;
      payload.idEstoque := dataSetRenave.fint('id');
      dataCanc := Now;

      var text := DateTimeToStr(datacanc);

      if not InputQuery('Cancelamento de entrada', 'Confirme a data do cancelamento', text) then
        Exit;

      if not TryStrToDateTime(text, datacanc) then
        Exit;

      payload.dataCancelamentoEntradaEstoque := datacanc;

      var estoque := TApiRenaveSingleton.GetInstance().PostCancelamentoEntradaEstoqueZeroKm(payload);

      if Assigned(estoque) then
        repo.PostEstoqueVeiculo([estoque]);
    end;

    dataSetRenave.Refresh;
    dataSetEstoque.Refresh;

  except on E: Exception do
    begin
      ShowAtencao(e.Message);
    end;
  end;

end;

procedure TformVeiculosZeroEntradaEstoque.btCancelarSaidaClick(Sender: TObject);
var
  dataCanc: TDateTime;
  processo: string;
begin
  try
    var repo := TRenaveRepoSingleton.GetInstance();

    processo := '';
    if trim(dataSetRenave.fstr('placa')) <> '' then
      processo := 'RNV017'
    else if trim(dataSetRenave.fstr('placa')) = '' then
      processo := 'RNV006';

    if trim(processo) <> '' then
      if not repo.Auditor.Processo(processo).SetMensagem('Chassi ' + dataSetRenave.fstr('chassi') )
        .Cancelar.Permitido then
        Exit;

    if trim(dataSetRenave.fstr('placa')) <> '' then
    begin
      var payload := TSolicitacaoCancelamentoSaidaEstoqueEmplacadoModel.Create;

      payload.cpfOperadorResponsavel := repo.cpfResponsavel;
      payload.idEstoque := dataSetRenave.fint('id');
      dataCanc := Now;

      var text := DateTimeToStr(datacanc);

      if not InputQuery('Cancelamento de saída', 'Confirme a data do cancelamento', text) then
        Exit;

      if not TryStrToDateTime(text, datacanc) then
        Exit;

      payload.dataCancelamentoSaidaEstoque := datacanc;

      var estoque := TApiRenaveSingleton.GetInstance().PostCancelamentoSaidaEstoqueEmplacado(payload);

      if Assigned(estoque) then
        repo.PostEstoqueVeiculo([estoque]);
    end
    else if trim(dataSetRenave.fstr('placa')) = '' then
    begin
      var payload := TSolicitacaoCancelamentoSaidaZeroKmModel.Create;

      payload.cpfOperadorResponsavel := repo.cpfResponsavel;
      payload.idEstoque := dataSetRenave.fint('id');
      dataCanc := Now;

      var text := DateTimeToStr(datacanc);

      if not InputQuery('Cancelamento de saída', 'Confirme a data do cancelamento', text) then
        Exit;

      if not TryStrToDateTime(text, datacanc) then
        Exit;

      payload.dataCancelamentoSaidaEstoque := datacanc;

      var estoque := TApiRenaveSingleton.GetInstance().PostCancelamentoSaidaEstoqueZeroKm(payload);

      if Assigned(estoque) then
        repo.PostEstoqueVeiculo([estoque]);
    end;

    dataSetRenave.Refresh;
    dataSetEstoque.Refresh;

  except on E: Exception do
    begin
      ShowAtencao(e.Message);
    end;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btConfirmarMunicipioClick(
  Sender: TObject);
begin
  try
    if combo_cidades.ItemIndex = -1 then
    begin
      ShowAtencao('Município não selecionado');
      Exit;
    end;

    var payload := TRnv_municipio_class.Create;

    with TMunicipioRenaveModel(combo_cidades.Items.Objects[combo_cidades.ItemIndex]) do
    begin
      payload.id := StrToInt(id);
      payload.nome := nome;
      payload.uf := uf;
      payload.ibgeid := lb_mun_renave.Tag;
    end;

    if TRenaveRepoSingleton.GetInstance().PostMunicipioRenave(payload) then
    begin
      ts_cidade.TabVisible := False;

      if ts_estoque_empl.TabVisible then
      begin
        page.ActivePage := ts_estoque_empl;
        ts_estoque_empl.Show;
      end
      else
      begin
        page.ActivePage := ts_estoque;
        ts_estoque.Show;
      end;
    end;

  except on E: Exception do
    ShowMessage(e.Message);
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btDevolucaoMontadoraClick(
  Sender: TObject);
var
  dados: array of string;
  dataSaida: TDateTime;
begin
  memoLog.Lines.Clear;
  Screen.Cursor := crHourGlass;
  try
    lbProgress.Caption := 'Iniciando processo';
    ProgressBar.Min := 0;
    ProgressBar.Position := 0;

    var api := TApiRenaveSingleton.GetInstance();
    var repo := TRenaveRepoSingleton.GetInstance();

    if not repo.Auditor.Processo('RNV007').SetMensagem('Chassi ' + dataSetEstoqueZero.fstr('chassi') )
      .Inserir.Permitido then
      Exit;

    if repo.cpfResponsavel.Trim.IsEmpty then
      raise Exception.Create('CPF do responsável não informado. Deve estar presente na configuração do Renave');

    if dataSetEstoqueZero.fstr('estoque_renave').IsEmpty then
    begin
      if ShowConfirmacao('Sem informação do estoque Renave' + sLineBreak +
                         'Deseja consultar dados agora?') = IDYES then
        AtualizarEstoqueRenave(dataSetEstoqueZero, [dataSetEstoqueZero.fstr('chassi')]);
      Exit;
    end;

    var payload := repo.GetSolicitacaoDevolucaoMontadora(dataSetEstoqueZero.fstr('chassi'), dataSetEstoqueZero.fint('nf_id'));

    if not Assigned(payload) then
    begin
      ShowErro('Dados não encontrados');
      Exit;
    end;

    Application.CreateForm(TformSolicitacaoDevolucaoMontadoraVeiculoZero, formSolicitacaoDevolucaoMontadoraVeiculoZero);
    formSolicitacaoDevolucaoMontadoraVeiculoZero.solicitacao := payload;

    if formSolicitacaoDevolucaoMontadoraVeiculoZero.ShowModal <> mrOk then
      Exit;

    try

      var estoque := api.PostDevolucaoMontadoraVeiculoZeroKm(payload);

      if Assigned(estoque) then
        repo.PostEstoqueVeiculo([estoque]);

    except on E: Exception do
      begin
        memoLog.Lines.Add(e.Message);
        memoLog.Lines.Add('-')
      end;
    end;

    dataSetEstoqueZero.DataSet.CancelUpdates;
    dataSetEstoqueZero.Refresh;

  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btEntrarComEstoqueClick(
  Sender: TObject);
begin
  memoLog.Lines.Clear;
  disableControls;
  try
    var api := TApiRenaveSingleton.GetInstance();
    var repo := TRenaveRepoSingleton.GetInstance();

    if not repo.Auditor.Processo('RNV003')
      .Inserir.Permitido then
      Exit;

    if repo.cpfResponsavel.IsEmpty then
      raise Exception.Create('CPF do responsável não informado. Deve estar presente na configuração do Renave');

    dataSetEstoqueZero.prepare_loop('sel = ''S'' ').Last.First;

    ProgressBar.Max := dataSetEstoqueZero.DataSet.RecordCount;
    lbProgress.Caption := 'Enviando informação de entrada em estoque';

    while not dataSetEstoqueZero.Eof do
    begin
      ProgressBar.Position := dataSetEstoqueZero.DataSet.RecNo;
      Application.ProcessMessages;

      var payload := TSolicitacaoEntradaEstoqueZeroModel.Create;
      payload.chassi := dataSetEstoqueZero.fstr('chassi');
      payload.chaveNotaFiscal := dataSetEstoqueZero.fstr('chave_nfe_compra');
      payload.cpfOperadorResponsavel := repo.cpfResponsavel;
      payload.dataEntradaEstoque := dataSetEstoqueZero.fdatet('data_entrada');

      payload.quilometragemHodometro := dataSetEstoqueZero.fint('kmhodometro');
      payload.dataHoraMedicaoHodometro := dataSetEstoqueZero.fdatet('dataHoraMedicaoHodometro');

      payload.valorCompra := dataSetEstoqueZero.ffloat('valor_compra');

      try

        var entrada := api.PostEntradaEstoqueZeroKm(payload);

        if Assigned(entrada) then
          repo.PostEstoqueVeiculo([entrada]);

        repo.Auditor.GravarMensagem('Entrada confirmada Chassi %s', [payload.chassi]);

      except on E: Exception do
        begin
          memoLog.Lines.Add(Format('%s - %s', [payload.chassi, e.Message]));
          memoLog.Lines.Add('-')
        end;
      end;

      dataSetEstoqueZero.Next;
    end;

    dataSetEstoqueZero.DataSet.CancelUpdates;
    dataSetEstoqueZero.Refresh;

  finally
    dataSetEstoqueZero.prepare_loop_done();
    EnableControls;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btEntrarComEstoqueEmplClick(
  Sender: TObject);
var
  vEmails: TArray<string>;
  vEmail: string;
  I: Integer;
begin
  memoLogEmpl.Lines.Clear;
  disableControls;
  try
    var api := TApiRenaveSingleton.GetInstance();
    var repo := TRenaveRepoSingleton.GetInstance();

    if not repo.Auditor.Processo('RNV012')
      .Inserir.Permitido then
      Exit;

    if not repo.Auditor.Processo('RNV014')
      .Inserir.Permitido then
      Exit;

    if repo.cpfResponsavel.IsEmpty then
      raise Exception.Create('CPF do responsável não informado. Deve estar presente na configuração do Renave');

    dataSetEstoqueEmpl.prepare_loop('sel = ''S'' ').Last.First;

    ProgressBarEmpl.Max := dataSetEstoqueEmpl.DataSet.RecordCount;
    lbProgressEmpl.Caption := 'Enviando informação de entrada em estoque';

    dataSetEstoqueEmpl.First;
    while not dataSetEstoqueEmpl.Eof do
    begin
      ProgressBarEmpl.Position := dataSetEstoqueEmpl.DataSet.RecNo;
      Application.ProcessMessages;

      if dataSetEstoqueEmpl.fstr('tipv_veiculo') = 'C' then
      begin
        var payload := TSolicitacaoEntradaConsignadoModel.Create;
        payload.cpfOperadorResponsavel := repo.cpfResponsavel;

        payload.veiculo := TVeiculoEntradaConsignadoModel.Create;
        payload.veiculo.chassi := dataSetEstoqueEmpl.fstr('chassi');
        payload.veiculo.placa := dataSetEstoqueEmpl.fstr('placa');

        payload.veiculo.renavam := dataSetEstoqueEmpl.fstr('renavam');
        payload.veiculo.tipoCrv := dataSetEstoqueEmpl.fstr('tipo_crv');
        payload.veiculo.numeroCrv := dataSetEstoqueEmpl.fstr('numero_crv');
        payload.veiculo.codigoSegurancaCrv := dataSetEstoqueEmpl.fstr('codigo_seguranca_crv');

        payload.veiculo.documentoProprietarioAtual := dataSetEstoqueEmpl.fstr('cnpj_cpf');
        payload.veiculo.tipoDocumentoProprietarioAtual := IfThen(Length(trim(dataSetEstoqueEmpl.fstr('cnpj_cpf'))) = 14, 'CNPJ', 'CPF');

        if (trim(payload.veiculo.renavam) = '') or (trim(payload.veiculo.tipoCrv) = '') or (trim(payload.veiculo.numeroCrv) = '') or (trim(payload.veiculo.codigoSegurancaCrv) = '') then
        begin
          try
            Application.CreateForm(TformInformarDadosCrv, formInformarDadosCrv);

            formInformarDadosCrv.lb_inf_chassi.Caption := dataSetEstoqueEmpl.fstr('chassi');
            formInformarDadosCrv.lb_inf_placa.Caption := dataSetEstoqueEmpl.fstr('placa');

            formInformarDadosCrv.lb_renavam.Visible := trim(payload.veiculo.renavam) = '';
            formInformarDadosCrv.ed_renavam.Visible := trim(payload.veiculo.renavam) = '';

            formInformarDadosCrv.lb_tipo_crv.Visible := trim(payload.veiculo.tipoCrv) = '';
            formInformarDadosCrv.cb_tipo_crv.Visible := trim(payload.veiculo.tipoCrv) = '';

            formInformarDadosCrv.lb_num_crv.Visible := trim(payload.veiculo.numeroCrv) = '';
            formInformarDadosCrv.ed_num_crv.Visible := trim(payload.veiculo.numeroCrv) = '';

            formInformarDadosCrv.lb_cod_seg_crv.Visible := trim(payload.veiculo.codigoSegurancaCrv) = '';
            formInformarDadosCrv.ed_cod_seg_crv.Visible := trim(payload.veiculo.codigoSegurancaCrv) = '';

            if trim(payload.veiculo.tipoCrv) <> '' then
              for I := 0 to formInformarDadosCrv.cb_tipo_crv.Items.Count do
                if trim(formInformarDadosCrv.cb_tipo_crv.Items[I]) = trim(payload.veiculo.tipoCrv) then
                  formInformarDadosCrv.cb_tipo_crv.ItemIndex := I;

            formInformarDadosCrv.ed_renavam.Text := payload.veiculo.renavam;
            formInformarDadosCrv.ed_num_crv.Text := payload.veiculo.numeroCrv;
            formInformarDadosCrv.ed_cod_seg_crv.Text := payload.veiculo.codigoSegurancaCrv;

            if formInformarDadosCrv.ShowModal <> mrOk then
              Exit;

            payload.veiculo.renavam := formInformarDadosCrv.ed_renavam.Text;
            payload.veiculo.tipoCrv := formInformarDadosCrv.cb_tipo_crv.Items[formInformarDadosCrv.cb_tipo_crv.ItemIndex];
            payload.veiculo.numeroCrv := formInformarDadosCrv.ed_num_crv.Text;
            payload.veiculo.codigoSegurancaCrv := formInformarDadosCrv.ed_cod_seg_crv.Text;
          finally
            formInformarDadosCrv.Free;
          end;
        end;

        try
          var entrada := api.PostConsignadoSolicitarEntrada(payload);

          if Assigned(entrada) then
            repo.PostEstoqueVeiculoEmpl([entrada]);

          repo.Auditor.GravarMensagem('Entrada confirmada Chassi %s', [payload.veiculo.chassi]);

        except on E: Exception do
          begin
            memoLogEmpl.Lines.Add(Format('%s - %s', [payload.veiculo.chassi, e.Message]));
            memoLogEmpl.Lines.Add('-')
          end;
        end;
      end
      else if (trim(dataSetEstoqueEmpl.fstr('placa')) <> '') then // terceiro
      begin
        var payload := TSolicitacaoEntradaEstoqueTerceiroEmplacadoModel.Create;
        payload.cpfOperadorResponsavel := repo.cpfResponsavel;
        payload.dataCompra := dataSetEstoqueEmpl.fdatet('data_entrada');
        payload.emailEstabelecimento := repo.emailEstabelecimento;
        payload.emailVendedor := '';

        vEmails := SplitEmails(dataSetEstoqueEmpl.fstr('email'));
        for vEmail in vEmails do
        begin
          if trim(vEmail) <> '' then
            if IsValidEmailFormat(vEmail) then
            begin
              payload.emailVendedor := vEmail;
              Break;
            end;
        end;

        if trim(payload.emailVendedor) = '' then
        begin
          if not InputQuery('E-mail do vendedor', 'Informe o e-mail do vendedor', vEmail) then
          begin
            ShowErro('E-mail do vendedor não informado');
            Exit;
          end;

          payload.emailVendedor := vEmail.Trim.ToLower;
        end;

        if trim(payload.emailVendedor) = '' then
        begin
          ShowErro('E-mail do vendedor não informado');
          Exit;
        end;

        if not IsValidEmailFormat(payload.emailVendedor) then
        begin
          ShowErro('E-mail do vendedor incorreto');
          Exit;
        end;

        payload.valorCompra := dataSetEstoqueEmpl.ffloat('valor_compra');

        payload.veiculo := TVeiculoEntradaEstoqueTerceiroEmplacadoModel.Create;
        payload.veiculo.placa := dataSetEstoqueEmpl.fstr('placa');

        payload.veiculo.renavam := dataSetEstoqueEmpl.fstr('renavam');
        payload.veiculo.tipoCrv := dataSetEstoqueEmpl.fstr('tipo_crv');
        payload.veiculo.numeroCrv := dataSetEstoqueEmpl.fstr('numero_crv');
        payload.veiculo.codigoSegurancaCrv := dataSetEstoqueEmpl.fstr('codigo_seguranca_crv');

        payload.veiculo.quilometragemHodometro := dataSetEstoqueEmpl.fint('kmhodometro');
        payload.veiculo.dataHoraMedicaoHodometro := dataSetEstoqueEmpl.fdatet('dataHoraMedicaoHodometro');

        payload.veiculo.documentoProprietarioAtual := dataSetEstoqueEmpl.fstr('cnpj_cpf');
        payload.veiculo.tipoDocumentoProprietarioAtual := IfThen(Length(trim(dataSetEstoqueEmpl.fstr('cnpj_cpf'))) = 14, 'CNPJ', 'CPF');

        if (trim(payload.veiculo.renavam) = '') or (trim(payload.veiculo.tipoCrv) = '') or (trim(payload.veiculo.numeroCrv) = '') or (trim(payload.veiculo.codigoSegurancaCrv) = '') then
        begin
          try
            Application.CreateForm(TformInformarDadosCrv, formInformarDadosCrv);

            formInformarDadosCrv.lb_inf_chassi.Caption := dataSetEstoqueEmpl.fstr('chassi');
            formInformarDadosCrv.lb_inf_placa.Caption := dataSetEstoqueEmpl.fstr('placa');

            formInformarDadosCrv.lb_renavam.Visible := trim(payload.veiculo.renavam) = '';
            formInformarDadosCrv.ed_renavam.Visible := trim(payload.veiculo.renavam) = '';

            formInformarDadosCrv.lb_tipo_crv.Visible := trim(payload.veiculo.tipoCrv) = '';
            formInformarDadosCrv.cb_tipo_crv.Visible := trim(payload.veiculo.tipoCrv) = '';

            formInformarDadosCrv.lb_num_crv.Visible := trim(payload.veiculo.numeroCrv) = '';
            formInformarDadosCrv.ed_num_crv.Visible := trim(payload.veiculo.numeroCrv) = '';

            formInformarDadosCrv.lb_cod_seg_crv.Visible := trim(payload.veiculo.codigoSegurancaCrv) = '';
            formInformarDadosCrv.ed_cod_seg_crv.Visible := trim(payload.veiculo.codigoSegurancaCrv) = '';

            if trim(payload.veiculo.tipoCrv) <> '' then
              for I := 0 to formInformarDadosCrv.cb_tipo_crv.Items.Count do
                if trim(formInformarDadosCrv.cb_tipo_crv.Items[I]) = trim(payload.veiculo.tipoCrv) then
                  formInformarDadosCrv.cb_tipo_crv.ItemIndex := I;

            formInformarDadosCrv.ed_renavam.Text := payload.veiculo.renavam;
            formInformarDadosCrv.ed_num_crv.Text := payload.veiculo.numeroCrv;
            formInformarDadosCrv.ed_cod_seg_crv.Text := payload.veiculo.codigoSegurancaCrv;

            if formInformarDadosCrv.ShowModal <> mrOk then
              Exit;

            payload.veiculo.renavam := formInformarDadosCrv.ed_renavam.Text;
            payload.veiculo.tipoCrv := formInformarDadosCrv.cb_tipo_crv.Items[formInformarDadosCrv.cb_tipo_crv.ItemIndex];
            payload.veiculo.numeroCrv := formInformarDadosCrv.ed_num_crv.Text;
            payload.veiculo.codigoSegurancaCrv := formInformarDadosCrv.ed_cod_seg_crv.Text;
          finally
            formInformarDadosCrv.Free;
          end;
        end;

        try
          var entrada := api.PostEntradaEstoqueEmplacadoTerc(payload);

          if Assigned(entrada) then
            repo.PostEstoqueVeiculo([entrada]);

          repo.Auditor.GravarMensagem('Entrada confirmada Chassi %s', [dataSetEstoqueEmpl.fstr('chassi')]);

        except on E: Exception do
          begin
            memoLogEmpl.Lines.Add(Format('%s - %s', [dataSetEstoqueEmpl.fstr('chassi'), e.Message]));
            memoLogEmpl.Lines.Add('-')
          end;
        end;
      end;
//      else if (trim(dataSetEstoqueEmpl.fstr('placa')) <> '') then // proprio
//      begin
//        var payload := TSolicitacaoEntradaEstoqueProprioEmplacadoModel.Create;
//        payload.cpfOperadorResponsavel := repo.cpfResponsavel;
//        payload.dataEntradaEstoque := dataSetEstoqueEmpl.fdatet('data_entrada');
//
//        payload.veiculo := TVeiculoEntradaEstoqueProprioEmplacadoModel.Create;
//        payload.veiculo.placa := dataSetEstoqueEmpl.fstr('placa');
//
//        payload.veiculo.renavam := dataSetEstoqueEmpl.fstr('renavam');
//        payload.veiculo.tipoCrv := dataSetEstoqueEmpl.fstr('tipo_crv');
//        payload.veiculo.numeroCrv := dataSetEstoqueEmpl.fstr('numero_crv');
//        payload.veiculo.codigoSegurancaCrv := dataSetEstoqueEmpl.fstr('codigo_seguranca_crv');
//
//        payload.veiculo.quilometragemHodometro := dataSetEstoqueEmpl.fint('kmhodometro');
//        payload.veiculo.dataHoraMedicaoHodometro := dataSetEstoqueEmpl.fdatet('dataHoraMedicaoHodometro');
//
//        if (trim(payload.veiculo.renavam) = '') or (trim(payload.veiculo.tipoCrv) = '') or (trim(payload.veiculo.numeroCrv) = '') or (trim(payload.veiculo.codigoSegurancaCrv) = '') then
//        begin
//          try
//            Application.CreateForm(TformInformarDadosCrv, formInformarDadosCrv);
//
//            formInformarDadosCrv.lb_inf_chassi.Caption := dataSetEstoqueEmpl.fstr('chassi');
//            formInformarDadosCrv.lb_inf_placa.Caption := dataSetEstoqueEmpl.fstr('placa');
//
//            formInformarDadosCrv.lb_renavam.Visible := trim(payload.veiculo.renavam) = '';
//            formInformarDadosCrv.ed_renavam.Visible := trim(payload.veiculo.renavam) = '';
//
//            formInformarDadosCrv.lb_tipo_crv.Visible := trim(payload.veiculo.tipoCrv) = '';
//            formInformarDadosCrv.cb_tipo_crv.Visible := trim(payload.veiculo.tipoCrv) = '';
//
//            formInformarDadosCrv.lb_num_crv.Visible := trim(payload.veiculo.numeroCrv) = '';
//            formInformarDadosCrv.ed_num_crv.Visible := trim(payload.veiculo.numeroCrv) = '';
//
//            formInformarDadosCrv.lb_cod_seg_crv.Visible := trim(payload.veiculo.codigoSegurancaCrv) = '';
//            formInformarDadosCrv.ed_cod_seg_crv.Visible := trim(payload.veiculo.codigoSegurancaCrv) = '';
//
//            if trim(payload.veiculo.tipoCrv) <> '' then
//              for I := 0 to formInformarDadosCrv.cb_tipo_crv.Items.Count do
//                if trim(formInformarDadosCrv.cb_tipo_crv.Items[I]) = trim(payload.veiculo.tipoCrv) then
//                  formInformarDadosCrv.cb_tipo_crv.ItemIndex := I;
//
//            formInformarDadosCrv.ed_renavam.Text := payload.veiculo.renavam;
//            formInformarDadosCrv.ed_num_crv.Text := payload.veiculo.numeroCrv;
//            formInformarDadosCrv.ed_cod_seg_crv.Text := payload.veiculo.codigoSegurancaCrv;
//
//            if formInformarDadosCrv.ShowModal <> mrOk then
//              Exit;
//
//            payload.veiculo.renavam := formInformarDadosCrv.ed_renavam.Text;
//            payload.veiculo.tipoCrv := formInformarDadosCrv.cb_tipo_crv.Items[formInformarDadosCrv.cb_tipo_crv.ItemIndex];
//            payload.veiculo.numeroCrv := formInformarDadosCrv.ed_num_crv.Text;
//            payload.veiculo.codigoSegurancaCrv := formInformarDadosCrv.ed_cod_seg_crv.Text;
//          finally
//            formInformarDadosCrv.Free;
//          end;
//        end;
//
//        try
//          var entrada := api.PostEntradaEstoqueEmplacadoProp(payload);
//
//          if Assigned(entrada) then
//            repo.PostEstoqueVeiculo([entrada]);
//
//          repo.Auditor.GravarMensagem('Entrada confirmada Chassi %s', [dataSetEstoqueEmpl.fstr('chassi')]);
//
//        except on E: Exception do
//          begin
//            memoLogEmpl.Lines.Add(Format('%s - %s', [dataSetEstoqueEmpl.fstr('chassi'), e.Message]));
//            memoLogEmpl.Lines.Add('-')
//          end;
//        end
//      end;

      dataSetEstoqueEmpl.Next;
    end;

    dataSetEstoqueEmpl.DataSet.CancelUpdates;
    dataSetEstoqueEmpl.Refresh;
  finally
    dataSetEstoqueEmpl.prepare_loop_done();
    EnableControls;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btSairComEstoqueClick(
  Sender: TObject);
var
  dados: array of string;
  dataSaida: TDateTime;
begin
  memoLog.Lines.Clear;
  Screen.Cursor := crHourGlass;
  try
    lbProgress.Caption := 'Iniciando processo';
    ProgressBar.Min := 0;
    ProgressBar.Position := 0;

    var api := TApiRenaveSingleton.GetInstance();
    var repo := TRenaveRepoSingleton.GetInstance();

    if not repo.Auditor.Processo('RNV005').SetMensagem('Chassi ' + dataSetEstoqueZero.fstr('chassi') )
      .Inserir.Permitido then
      Exit;

    if repo.cpfResponsavel.Trim.IsEmpty then
      raise Exception.Create('CPF do responsável não informado. Deve estar presente na configuração do Renave');

    if dataSetEstoqueZero.fstr('estoque_renave').IsEmpty then
    begin
      if ShowConfirmacao('Sem informação do estoque Renave' + sLineBreak +
                         'Deseja consultar dados agora?') = IDYES then
        AtualizarEstoqueRenave(dataSetEstoqueZero, [dataSetEstoqueZero.fstr('chassi')]);
      Exit;
    end;

    var payload := repo.GetSolicitacaoSaida(dataSetEstoqueZero.fstr('chassi'), dataSetEstoqueZero.fint('nf_id'));

    if not Assigned(payload) then
    begin
      ShowErro('Dados não encontrados');
      Exit;
    end;

    if (payload.comprador.endereco.codigoMunicipio = 0) then
    begin
      ShowAtencao('Código do município precisa ser vinculado com o cadastro de municípios do ERP' + sLineBreak +
                  'Por favor selecione na tela seguinte o munícipio do cadastro do RENAVE');

      HandleVinculoCidadeIBGE(payload.helperCidade);

      Exit;
    end;

    try
      var text := '';
      if trim(payload.comprador.email) = '' then
      begin
        if not InputQuery('Email comprador em branco', 'Por favor informe o email do comprador', text) then
        begin
          ShowErro('E-mail do comprador não informado');
          Exit;
        end;

        payload.comprador.email := text.Trim.ToLower;
      end;

      if trim(payload.comprador.email) = '' then
      begin
        ShowErro('E-mail do comprador não informado');
        Exit;
      end;

      if not IsValidEmailFormat(payload.comprador.email) then
      begin
        ShowErro('E-mail do comprador incorreto');
        Exit;
      end;

      var estoqueRenave := repo.GetLastEstoqueZeroRenave(dataSetEstoqueZero.fstr('chassi'));

      if Assigned(estoqueRenave) and Assigned(estoqueRenave.entradaEstoque) then
        if payload.dataVenda < estoqueRenave.entradaEstoque.dataHora then
        begin
          text := DateTimeToStr(estoqueRenave.entradaEstoque.dataHora);
          if not InputQuery('Data da venda menor que a data entrada', 'Por favor informe a data da venda', text) then
            Exit;

          if not TryStrToDateTime(text, dataSaida) then
          begin
            ShowErro('Data da venda deve ser maior que a data de entrada do estoque no RENAVE');
            Exit;
          end;

          payload.dataVenda := dataSaida;
        end;

      if ShowConfirmacao( StrConcat([
        'Chave NFe', _LB, payload.chaveNotaFiscal, _DLB,
        'Data venda', _LB, DateToStr(payload.dataVenda), _DLB,
        'Valor de venda', _LB, Format('%f', [payload.valorVenda]), _DLB,
        'Id Estoque RENAVE', _LB, payload.idEstoque.ToString, _DLB,
        'Nome comprador', _LB, payload.comprador.nome, _DLB,
        'Email comprador', _LB, payload.comprador.email, _DLB,
        'Documento comprador', _LB, payload.comprador.numeroDocumento, _DLB,
        'Confirma o envio dos dados ao RENAVE?'
        ])) <> IDYES then
          Exit;

      var estoque := api.PostSaidaEstoqueZeroKm(payload);

      if Assigned(estoque) then
        repo.PostEstoqueVeiculo([estoque]);

    except on E: Exception do
      begin
        memoLog.Lines.Add(e.Message);
        memoLog.Lines.Add('-')
      end;
    end;

    dataSetEstoqueZero.DataSet.CancelUpdates;
    dataSetEstoqueZero.Refresh;

  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btSairComEstoqueEmplClick(
  Sender: TObject);
var
  dados: array of string;
  dataSaida: TDateTime;
begin
  memoLogEmpl.Lines.Clear;
  Screen.Cursor := crHourGlass;
  try
    lbProgress.Caption := 'Iniciando processo';
    ProgressBarEmpl.Min := 0;
    ProgressBarEmpl.Position := 0;

    var api := TApiRenaveSingleton.GetInstance();
    var repo := TRenaveRepoSingleton.GetInstance();

    if not repo.Auditor.Processo('RNV016').SetMensagem('Chassi ' + dataSetEstoqueEmpl.fstr('chassi') )
      .Inserir.Permitido then
      Exit;

    if repo.cpfResponsavel.Trim.IsEmpty then
      raise Exception.Create('CPF do responsável não informado. Deve estar presente na configuração do Renave');

    if dataSetEstoqueEmpl.fstr('estoque_renave').IsEmpty then
    begin
      if ShowConfirmacao('Sem informação do estoque Renave' + sLineBreak +
                         'Deseja consultar dados agora?') = IDYES then
        AtualizarEstoqueRenave(dataSetEstoqueEmpl, [dataSetEstoqueEmpl.fstr('chassi')]);
      Exit;
    end;

    if dataSetEstoqueEmpl.fstr('tipv_veiculo') = 'C' then
    begin
      ShowAtencao('Finalizar o estoque consignado é feita de forma automática após a geração de comunicação de venda ou realização da transferência de propriedade em um dos canais disponíveis externos ao Renave');
      Exit;
    end;

    var payload := repo.GetSolicitacaoSaidaEmplacado(dataSetEstoqueEmpl.fstr('chassi'), dataSetEstoqueEmpl.fstr('placa'), dataSetEstoqueEmpl.fint('nf_id'));

    if not Assigned(payload) then
    begin
      ShowErro('Dados não encontrados');
      Exit;
    end;

    if (payload.comprador.endereco.codigoMunicipio = 0) then
    begin
      ShowAtencao('Código do município precisa ser vinculado com o cadastro de municípios do ERP' + sLineBreak +
                  'Por favor selecione na tela seguinte o munícipio do cadastro do RENAVE');

      HandleVinculoCidadeIBGE(payload.helperCidade);

      Exit;
    end;

    try
      var text := '';
      if trim(payload.comprador.email) = '' then
      begin
        if not InputQuery('Email comprador em branco', 'Por favor informe o email do comprador', text) then
        begin
          ShowErro('E-mail do comprador não informado');
          Exit;
        end;

        payload.comprador.email := text.Trim.ToLower;
      end;

      if trim(payload.comprador.email) = '' then
      begin
        ShowErro('E-mail do comprador não informado');
        Exit;
      end;

      if not IsValidEmailFormat(payload.comprador.email) then
      begin
        ShowErro('E-mail do comprador incorreto');
        Exit;
      end;

      var estoqueRenave := repo.GetLastEstoqueZeroRenave(dataSetEstoqueEmpl.fstr('chassi'));

      if Assigned(estoqueRenave) and Assigned(estoqueRenave.entradaEstoque) then
        if payload.dataVenda < estoqueRenave.entradaEstoque.dataHora then
        begin
          text := DateTimeToStr(estoqueRenave.entradaEstoque.dataHora);
          if not InputQuery('Data da venda menor que a data entrada', 'Por favor informe a data da venda', text) then
            Exit;

          if not TryStrToDateTime(text, dataSaida) then
          begin
            ShowErro('Data da venda deve ser maior que a data de entrada do estoque no RENAVE');
            Exit;
          end;

          payload.dataVenda := dataSaida;
        end;

      if ShowConfirmacao( StrConcat([
        'Data venda', _LB, DateToStr(payload.dataVenda), _DLB,
        'Valor de venda', _LB, Format('%f', [payload.valorVenda]), _DLB,
        'Nome comprador', _LB, payload.comprador.nome, _DLB,
        'Email comprador', _LB, payload.comprador.email, _DLB,
        'Documento comprador', _LB, payload.comprador.numeroDocumento, _DLB,
        'Confirma o envio dos dados ao RENAVE?'
        ])) <> IDYES then
          Exit;

      var estoque := api.PostSaidaEstoqueEmplacado(payload);

      if Assigned(estoque) then
        repo.PostEstoqueVeiculo([estoque]);

    except on E: Exception do
      begin
        memoLogEmpl.Lines.Add(e.Message);
        memoLogEmpl.Lines.Add('-')
      end;
    end;

    dataSetEstoqueEmpl.DataSet.CancelUpdates;
    dataSetEstoqueEmpl.Refresh;

  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.bt_actionsClick(Sender: TObject);
begin
  popMenu.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
end;

procedure TformVeiculosZeroEntradaEstoque.bt_check_allClick(
  Sender: TObject);
begin
  dataSetEstoqueZero.CheckUnCheckAllRows(True);
end;

procedure TformVeiculosZeroEntradaEstoque.bt_check_all_emplClick(
  Sender: TObject);
begin
  dataSetEstoqueEmpl.CheckUnCheckAllRows(True);
end;

procedure TformVeiculosZeroEntradaEstoque.bt_cidade_voltar_para_estoqueClick(
  Sender: TObject);
begin
  ts_cidade.TabVisible := False;

  if ts_estoque_empl.TabVisible then
  begin
    page.ActivePage := ts_estoque_empl;
    ts_estoque_empl.Show;
  end
  else
  begin
    page.ActivePage := ts_estoque;
    ts_estoque.Show;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.bt_uncheck_allClick(
  Sender: TObject);
begin
  dataSetEstoqueZero.CheckUnCheckAllRows(False);
end;

procedure TformVeiculosZeroEntradaEstoque.bt_uncheck_all_emplClick(
  Sender: TObject);
begin
  dataSetEstoqueEmpl.CheckUnCheckAllRows(False);
end;

procedure TformVeiculosZeroEntradaEstoque.bt_close_pnerroClick(
  Sender: TObject);
begin
  pn_error.Visible := False;
end;

procedure TformVeiculosZeroEntradaEstoque.bt_close_pnerro_emplClick(
  Sender: TObject);
begin
  pn_error_empl.Visible := False;
end;

procedure TformVeiculosZeroEntradaEstoque.bt_renave_voltar_para_estoqueClick(
  Sender: TObject);
begin
  ts_renave.TabVisible := False;

  if ts_estoque_empl.TabVisible then
  begin
    page.ActivePage := ts_estoque_empl;
    ts_estoque_empl.Show;
  end
  else
  begin
    page.ActivePage := ts_estoque;
    ts_estoque.Show;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.bt_solicitar_saida_voltar_para_estoqueClick(
  Sender: TObject);
begin
  ts_solicitacao_saida.TabVisible := False;

  if ts_estoque_empl.TabVisible then
  begin
    page.ActivePage := ts_estoque_empl;
    ts_estoque_empl.Show;
  end
  else
  begin
    page.ActivePage := ts_estoque;
    ts_estoque.Show;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.Configuraoresponsvel1Click(
  Sender: TObject);
begin
  hw_config_sistema_dx(WideString('renave_%'),
                       WideString(useCaseBase.ParamsUC['userHW']),
                       TRenaveRepoSingleton.GetInstance().CodEmpresa,
                       StrToIntDef(useCaseBase.ParamsUC['userLevel'], 0) );
end;

procedure TformVeiculosZeroEntradaEstoque.disableControls;
begin
  Screen.Cursor := crHourGlass;

  pnProgress.Visible := True;
  pnProgressEmpl.Visible := True;

  pn_estoque.Enabled := False;
  pn_estoque_empl.Enabled := False;

  pn_error.Visible := False;
  pn_error_empl.Visible := False;
end;

procedure TformVeiculosZeroEntradaEstoque.EnableControls;
begin
  pnProgress.Visible := False;
  pnProgressEmpl.Visible := False;

  grid_est.Visible := True;
  grid_est_empl.Visible := True;

  pn_estoque.Enabled := True;
  pn_estoque_empl.Enabled := True;
  
  Screen.Cursor := crDefault;
end;

procedure TformVeiculosZeroEntradaEstoque.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action := caFree;
  formVeiculosZeroEntradaEstoque := nil;
end;

procedure TformVeiculosZeroEntradaEstoque.FormCreate(Sender: TObject);
begin
  ts_estoque.Caption               := 'Estoque Renave Veículo Zero KM';
  ts_estoque_empl.Caption          := 'Estoque Renave Veículo Emplacado';
  ts_renave.Caption                := 'Estoque Renave do Registro';

  ts_estoque.TabVisible := False;
  ts_estoque_empl.TabVisible := False;
  
  ts_renave.TabVisible := False;
  ts_cidade.TabVisible := False;
  ts_solicitacao_saida.TabVisible := False;

  btSairComEstoque.Left := btEntrarComEstoque.Left;
  btSairComEstoque.Top := btEntrarComEstoque.Top;

  btSairComEstoqueEmpl.Left := btEntrarComEstoqueEmpl.Left;
  btSairComEstoqueEmpl.Top := btEntrarComEstoqueEmpl.Top;

  btTermoSaidaEmpl.Left := btTermoEntradaEmpl.Left;
  btTermoSaidaEmpl.Top := btTermoEntradaEmpl.Top;
end;

procedure TformVeiculosZeroEntradaEstoque.FormShow(Sender: TObject);
begin
  page.ActivePage := ts_estoque;

  var api := TApiRenaveSingleton.GetInstance();
  var repo := TRenaveRepoSingleton.GetInstance();

//  if (repo.cpfResponsavel.IsEmpty) or
//     (repo.emailEstabelecimento.IsEmpty) or
//      (api.CertificateId.IsEmpty)  then
//  begin
//    ShowAtencao('Dados exigidos pelo RENAVE precisam ser configurados' + _DLB +
//                ' ***** Dados do certificado digital *****' + _LB +
//                'Selecione o certificado no menu "Meus dados e certificado" ' + _DLB +
//                ' ***** Dados do responsavel *****' + _LB +
//                ' * CPF do responsável' + _LB +
//                ' * Email do estabelecimento' + _LB +
//                'Acesse o menu "Configuração responsável"');
//  end
//  else
    TimerEstoque.Enabled := True;
end;

procedure TformVeiculosZeroEntradaEstoque.grid_estCellClick(
  Column: TColumn);
begin
  if Column.FieldName = 'SEL' then
    if Assigned(dataSetEstoqueZero) then
      dataSetEstoqueZero.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_estDblClick(
  Sender: TObject);
begin
  if Assigned(dataSetEstoqueZero) then
    dataSetEstoqueZero.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_estDrawColumnCell(
  Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn;
  State: TGridDrawState);
var
  Check: Integer;
  R: TRect;
  Agrid: TDBGrid;
begin
  inherited;
  Agrid := TDBGrid(Sender);

  if (Agrid.DataSource.dataSet.FieldByName('sel').AsString = 'S') and (not (gdFocused in State)) then
  begin
    Agrid.Canvas.Brush.Color := clHighlight;
    Agrid.Canvas.Font.Color  := clHighlightText;
    Agrid.DefaultDrawColumnCell(rect, DataCol, Column, State);
  end;

  if Column.FieldName = 'SEL' then
  begin
    if Column.Index <> 0 then
      Column.Index := 0;
    if Column.Width <> 18 then
      Column.Width := 18;

    Agrid.Canvas.FillRect(Rect);
    Check := 0;
    if Column.Field.AsString = 'S' then
      Check := DFCS_CHECKED
    else
      Check := 0;
    R := Rect;
    InflateRect(R, 2, 0); {Diminue o tamanho do CheckBox}
    DrawFrameControl(Agrid.Canvas.Handle, R, DFC_BUTTON, DFCS_BUTTONCHECK or Check);
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.grid_estKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Key in [VK_RETURN, VK_SPACE] then
    if Assigned(dataSetEstoqueZero) then
        dataSetEstoqueZero.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_estMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if ssCtrl in Shift then
    if Assigned(dataSetEstoqueZero) then
      dataSetEstoqueZero.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_emplCellClick(
  Column: TColumn);
begin
  if Column.FieldName = 'SEL' then
    if Assigned(dataSetEstoqueEmpl) then
      dataSetEstoqueEmpl.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_emplDblClick(
  Sender: TObject);
begin
  if Assigned(dataSetEstoqueEmpl) then
    dataSetEstoqueEmpl.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_emplDrawColumnCell(
  Sender: TObject; const Rect: TRect; DataCol: Integer; Column: TColumn;
  State: TGridDrawState);
var
  Check: Integer;
  R: TRect;
  Agrid: TDBGrid;
begin
  inherited;
  Agrid := TDBGrid(Sender);

  if (Agrid.DataSource.dataSet.FieldByName('sel').AsString = 'S') and (not (gdFocused in State)) then
  begin
    Agrid.Canvas.Brush.Color := clHighlight;
    Agrid.Canvas.Font.Color  := clHighlightText;
    Agrid.DefaultDrawColumnCell(rect, DataCol, Column, State);
  end;

  if Column.FieldName = 'SEL' then
  begin
    if Column.Index <> 0 then
      Column.Index := 0;
    if Column.Width <> 18 then
      Column.Width := 18;

    Agrid.Canvas.FillRect(Rect);
    Check := 0;
    if Column.Field.AsString = 'S' then
      Check := DFCS_CHECKED
    else
      Check := 0;
    R := Rect;
    InflateRect(R, 2, 0); {Diminue o tamanho do CheckBox}
    DrawFrameControl(Agrid.Canvas.Handle, R, DFC_BUTTON, DFCS_BUTTONCHECK or Check);
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_emplKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Key in [VK_RETURN, VK_SPACE] then
    if Assigned(dataSetEstoqueEmpl) then
        dataSetEstoqueEmpl.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_emplMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if ssCtrl in Shift then
    if Assigned(dataSetEstoqueEmpl) then
      dataSetEstoqueEmpl.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.HandleVinculoCidadeIBGE(
  payload: TAuxiliarCidadeModel);
begin
  Screen.Cursor := crHourGlass;
  try
    lb_mun_renave.Caption := Format('%d - %s - %s', [payload.ibge, payload.cidade, payload.uf]);
    lb_mun_renave.Tag := payload.ibge;

    ts_cidade.TabVisible := True;
    page.ActivePage := ts_cidade;

    combo_cidades.ItemIndex := -1;

    var api := TApiRenaveSingleton.GetInstance();
    var repo := TRenaveRepoSingleton.GetInstance();

    var cidades := api.GetMunicipiosRenave('',  payload.uf);

    repo.PostMunicipiosRenave(cidades);

    combo_cidades.Items.Clear;

    for var cid in cidades do
      combo_cidades.AddItem(Format('%s - %s', [cid.nome, cid.uf]), cid);

  finally
    Screen.Cursor := crDefault;
  end;
end;

function TformVeiculosZeroEntradaEstoque.IsValidEmailFormat(
  const AEmail: string): Boolean;
const
  // Formato geral: sem espaços, exatamente um '@', domínio com ao menos um '.' e TLD >= 2 letras
  EmailPattern = '^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$';
var
  Email: string;
begin
  Email := Trim(AEmail);
  Result :=
    (Email <> '') and
    (Pos(' ', Email) = 0) and
    (Pos('..', Email) = 0) and
    TRegEx.IsMatch(Email, EmailPattern, [roCompiled]);
end;

procedure TformVeiculosZeroEntradaEstoque.memoLogChange(Sender: TObject);
begin
  pn_error.Visible := True;
end;

procedure TformVeiculosZeroEntradaEstoque.memoLogEmplChange(Sender: TObject);
begin
  pn_error_empl.Visible := True;
end;

procedure TformVeiculosZeroEntradaEstoque.Meusdadosecertificado1Click(
  Sender: TObject);
begin
  var repo := TRenaveRepoSingleton.GetInstance();

  if not repo.Auditor.Processo('RNV001')
    .Alterar.Permitido then
    Exit;

  var useCase := TUseCaseConfigure.Create(';freeRepoOnDestroy=False;' + useCaseBase.GetStrParamsUC);
  try
    useCase.Run;
  finally
    useCase.Free;
  end;
end;

function TformVeiculosZeroEntradaEstoque.SplitEmails(
  const AInput: string): TArray<string>;
var
  Parts: TArray<string>;
  Item, Cleaned: string;
  Count: Integer;
begin
  Parts := AInput.Split([';', ',']);
  SetLength(Result, Length(Parts));
  Count := 0;

  for Item in Parts do
  begin
    Cleaned := Trim(Item).DeQuotedString('"').DeQuotedString('''');
    Cleaned := Trim(Cleaned);
    if Cleaned <> '' then
    begin
      Result[Count] := Cleaned;
      Inc(Count);
    end;
  end;

  SetLength(Result, Count);
end;

procedure TformVeiculosZeroEntradaEstoque.TimerEstoqueTimer(Sender: TObject);
var
  pends: TArray<TVeiculoZeroKmPendenteEntradaEstoqueModel>;
  estoques: TArray<TVeiculoEstoqueModel>;
  I: Integer;
begin
  TimerEstoque.Enabled := False;
  disableControls;
  try
    lbProgress.Caption := 'Obtendo veículos';
    ProgressBar.Min := 0;
    ProgressBar.Position := 0;

    var api := TApiRenaveSingleton.GetInstance();
    var repo := TRenaveRepoSingleton.GetInstance();

    if nfId > 0 then
    begin
      dataSetEstoqueZero := repo.GetDataSetVeiculosEmEstoqueZero(nfId);
      dataSetEstoqueEmpl := repo.GetDataSetVeiculosEmEstoqueEmpl(nfId);
    end
    else
    begin
      dataSetEstoqueZero := repo.GetDataSetVeiculosEmEstoqueZero(chassis);
      dataSetEstoqueEmpl := repo.GetDataSetVeiculosEmEstoqueEmpl(chassis);
    end;

    grid_est.DataSource := dataSetEstoqueZero.DataSourceOOP;
    grid_est_empl.DataSource := dataSetEstoqueEmpl.DataSourceOOP;

    btEntrarComEstoque.Visible := dataSetEstoqueZero.fequals('e_s', 'E');
    btDevolucaoMontadora.Visible := dataSetEstoqueZero.fequals('e_s', 'E');
    btSairComEstoque.Visible := dataSetEstoqueZero.fequals('e_s', 'S');
    BtPdfAtpv.Visible := not dataSetEstoqueZero.IsEmpty;
    
//    btEntrarComEstoqueEmpl.Visible := dataSetEstoqueEmpl.fequals('e_s', 'E');
//    btSairComEstoqueEmpl.Visible := dataSetEstoqueEmpl.fequals('e_s', 'S');
//    btAssinarAtpvEmpl.Visible := dataSetEstoqueEmpl.fequals('e_s', 'E');
//    btPdfAtpvEmpl.Visible := not dataSetEstoqueEmpl.IsEmpty;
//    btTermoEntradaEmpl.Visible := dataSetEstoqueEmpl.fequals('e_s', 'E');
//    btTermoSaidaEmpl.Visible := dataSetEstoqueEmpl.fequals('e_s', 'S');

    Ajustardadoshodometro1.Enabled := dataSetEstoqueZero.fequals('e_s', 'E') or dataSetEstoqueEmpl.fequals('e_s', 'E');

    ts_estoque.TabVisible := not dataSetEstoqueZero.IsEmpty;
    ts_estoque_empl.TabVisible := not dataSetEstoqueEmpl.IsEmpty;

    if (dataSetEstoqueZero.IsEmpty) and (dataSetEstoqueEmpl.IsEmpty) then
    begin
      ts_estoque.TabVisible := True;
      ts_estoque_empl.TabVisible := True;
    end;

    if (not dataSetEstoqueEmpl.IsEmpty) then
      ts_estoque_empl.Show
    else
      ts_estoque.Show;
    
//    btDevolucaoMontadora.Enabled := dataSetEstoqueZero.fequals('e_s', 'S') and dataSetEstoqueZero.fequals('finalidade', '4');

       {
    dataSetEstoqueZero.prepare_loop().Last.First;

    ProgressBar.Max := dataSetEstoqueZero.dataSet.RecordCount;
    lbProgress.Caption := 'Verificando estoque Renave';

    while not dataSetEstoqueZero.Eof do
    begin
      ProgressBar.Position := dataSetEstoqueZero.dataSet.RecNo;
      Application.ProcessMessages;

      pends := api.GetVeiculoZeroKmPendenteEntradaEstoque(dataSetEstoqueZero.fstr('chassi'));

      if Length(pends) > 0 then
      begin
        dataSetEstoqueZero.Edit.Text['status_renave'] := 'ENTRADA PENDENTE';
        dataSetEstoqueZero.Post;
      end;

      api.raiseError := False;
      estoques := api.GetVeiculoEstoque(dataSetEstoqueZero.fstr('chassi'));

      repo.PostEstoqueVeiculo(estoques);

      if Length(estoques) > 0 then
      begin
        dataSetEstoqueZero.Edit.Text['status_renave'] := estoques[High(estoques)].estado;
        dataSetEstoqueZero.Post;
      end
      else if not api.LastErrorApi.IsEmpty then
      begin
        dataSetEstoqueZero.Edit;
        if api.LastErrorApi.Contains('não foi encontrado no cadastro do Renavam') then
          dataSetEstoqueZero.Text['status_renave'] := 'NAO ENCONTRADO';

        memoLog.Lines.Add(api.LastErrorApi);
        memoLog.Lines.Add('-');
        //dataSetEstoqueZero.Text['mensagem'] := api.LastErrorApi;
        dataSetEstoqueZero.Post;
      end;

      dataSetEstoqueZero.Next;
    end;
    }

  finally
    dataSetEstoqueZero.prepare_loop_done();
    dataSetEstoqueEmpl.prepare_loop_done();
    EnableControls;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.VeculosZeropendentesdeentrada1Click(
  Sender: TObject);
begin
  var repo := TRenaveRepoSingleton.GetInstance();

  if not repo.Auditor.Processo('RNV008')
    .Visualizar.Permitido then
    Exit;

  var useCase := TUseCaseVeiculosZeroPendentes.Create(';freeRepoOnDestroy=False;' + useCaseBase.GetStrParamsUC);
  try
    useCase.Run;
  finally
    useCase.Free;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.VisualizarestoqueRENAVEdoitem1Click(
  Sender: TObject);
begin
  Screen.Cursor := crHourGlass;

  try
    if page.ActivePage = ts_estoque_empl then
    begin
      dataSetEstoque := dataSetEstoqueEmpl;

      dataSetRenave := TRenaveRepoSingleton.GetInstance().GetDataSetVeiculosRenave(dataSetEstoque.fstr('chassi'), dataSetEstoque.fstr('placa'));

      grid_est_renave.DataSource := dataSetRenave.DataSourceOOP;

      ts_renave.TabVisible := True;
      page.ActivePage := ts_renave;
    end
    else
    begin
      dataSetEstoque := dataSetEstoqueZero;

      dataSetRenave := TRenaveRepoSingleton.GetInstance().GetDataSetVeiculosRenave(dataSetEstoque.fstr('chassi'), dataSetEstoque.fstr('placa'));

      grid_est_renave.DataSource := dataSetRenave.DataSourceOOP;

      ts_renave.TabVisible := True;
      page.ActivePage := ts_renave;
    end;
  finally
    Screen.Cursor := crDefault;
  end;
end;

end.
