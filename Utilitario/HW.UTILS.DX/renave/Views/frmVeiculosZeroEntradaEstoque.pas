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
  TTpVeiculo = (cVeiNovo, cVeiUsadoConsig, cVeiUsadoTerc, cVeiUsadoProp);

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
    BtPdfAtpv: TBitBtn;
    btCancelarEntrada: TBitBtn;
    btCancelarSaida: TBitBtn;
    N2: TMenuItem;
    VeculosZeropendentesdeentrada1: TMenuItem;
    N3: TMenuItem;
    Meusdadosecertificado1: TMenuItem;
    btDevolucaoMontadora: TBitBtn;
    Configuraoresponsvel1: TMenuItem;
    ts_estoque_empl_consig: TTabSheet;
    pn_estoque_empl_consig: TPanel;
    Panel17: TPanel;
    bt_check_all_empl_consig: TSpeedButton;
    bt_uncheck_all_empl_consig: TSpeedButton;
    SpeedButton3: TSpeedButton;
    btEntrarConsignadoEstoque: TBitBtn;
    Panel18: TPanel;
    Splitter2: TSplitter;
    grid_est_empl_consig: TDBGrid;
    pnProgressEmplConsig: TPanel;
    lbProgressEmplConsig: TLabel;
    ProgressBarEmplConsig: TProgressBar;
    pn_error_empl_consig: TPanel;
    memoLogEmplConsig: TMemo;
    Panel21: TPanel;
    bt_close_pnerro_empl_consig: TSpeedButton;
    ts_estoque_empl_terc: TTabSheet;
    pn_estoque_empl_terc: TPanel;
    Panel20: TPanel;
    bt_check_all_empl_terc: TSpeedButton;
    bt_uncheck_all_empl_terc: TSpeedButton;
    SpeedButton4: TSpeedButton;
    Panel22: TPanel;
    Splitter3: TSplitter;
    pnProgressEmplTerc: TPanel;
    lbProgressEmplTerc: TLabel;
    ProgressBarEmplTerc: TProgressBar;
    pn_error_empl_terc: TPanel;
    memoLogEmplTerc: TMemo;
    Panel25: TPanel;
    bt_close_pnerro_empl_terc: TSpeedButton;
    grid_est_empl_terc: TDBGrid;
    ts_estoque_empl_prop: TTabSheet;
    pn_estoque_empl_prop: TPanel;
    Panel19: TPanel;
    bt_check_all_empl_prop: TSpeedButton;
    bt_uncheck_all_empl_prop: TSpeedButton;
    SpeedButton5: TSpeedButton;
    Panel23: TPanel;
    Splitter4: TSplitter;
    pnProgressEmplProp: TPanel;
    lbProgressEmplProp: TLabel;
    ProgressBarEmplProp: TProgressBar;
    pn_error_empl_prop: TPanel;
    memoLogEmplProp: TMemo;
    Panel27: TPanel;
    bt_close_pnerro_empl_prop: TSpeedButton;
    grid_est_empl_prop: TDBGrid;
    btEntrarComEstoqueUsadoTerc: TBitBtn;
    btSairComEstoqueUsadoTerc: TBitBtn;
    btEntrarComEstoqueUsadoProp: TBitBtn;
    btSairComEstoqueUsadoProp: TBitBtn;
    ts_renave_empl_consig: TTabSheet;
    Panel16: TPanel;
    Panel24: TPanel;
    Panel26: TPanel;
    bt_renave_voltar_para_empl_cons: TBitBtn;
    btCancelarEntradaConsig: TBitBtn;
    Panel28: TPanel;
    grid_est_renave_empl_cons: TDBGrid;
    ts_renave_empl_terc_prop: TTabSheet;
    Panel29: TPanel;
    Panel30: TPanel;
    Panel31: TPanel;
    bt_renave_voltar_para_empl_terc_prop: TBitBtn;
    Panel32: TPanel;
    grid_est_renave_empl_terc_prop: TDBGrid;
    btFecharAplicativoComEstoque: TBitBtn;
    btFecharAplicativoConsignadoEstoque: TBitBtn;
    btFecharAplicativoComEstoqueUsadoTerc: TBitBtn;
    btFecharAplicativoComEstoqueUsadoProp: TBitBtn;
    btCancelarEntradaTerc: TBitBtn;
    btCancelarSaidaTercProp: TBitBtn;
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
    procedure BtPdfAtpvClick(Sender: TObject);
    procedure btCancelarEntradaClick(Sender: TObject);
    procedure btCancelarSaidaClick(Sender: TObject);
    procedure VeculosZeropendentesdeentrada1Click(Sender: TObject);
    procedure Meusdadosecertificado1Click(Sender: TObject);
    procedure btDevolucaoMontadoraClick(Sender: TObject);
    procedure Configuraoresponsvel1Click(Sender: TObject);
    procedure bt_close_pnerro_empl_consigClick(Sender: TObject);
    procedure bt_check_all_empl_consigClick(Sender: TObject);
    procedure bt_uncheck_all_empl_consigClick(Sender: TObject);
    procedure grid_est_empl_consigCellClick(Column: TColumn);
    procedure grid_est_empl_consigDblClick(Sender: TObject);
    procedure grid_est_empl_consigDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure grid_est_empl_consigKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure grid_est_empl_consigMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure memoLogEmplConsigChange(Sender: TObject);
    procedure btEntrarConsignadoEstoqueClick(Sender: TObject);
    procedure bt_cidade_voltar_para_estoqueClick(Sender: TObject);
    procedure bt_solicitar_saida_voltar_para_estoqueClick(Sender: TObject);
    procedure bt_close_pnerro_empl_tercClick(Sender: TObject);
    procedure bt_check_all_empl_tercClick(Sender: TObject);
    procedure bt_uncheck_all_empl_tercClick(Sender: TObject);
    procedure grid_est_empl_tercCellClick(Column: TColumn);
    procedure grid_est_empl_tercDblClick(Sender: TObject);
    procedure grid_est_empl_tercDrawColumnCell(Sender: TObject;
      const Rect: TRect; DataCol: Integer; Column: TColumn;
      State: TGridDrawState);
    procedure grid_est_empl_tercKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure grid_est_empl_tercMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure bt_close_pnerro_empl_propClick(Sender: TObject);
    procedure bt_check_all_empl_propClick(Sender: TObject);
    procedure bt_uncheck_all_empl_propClick(Sender: TObject);
    procedure grid_est_empl_propCellClick(Column: TColumn);
    procedure grid_est_empl_propDblClick(Sender: TObject);
    procedure grid_est_empl_propDrawColumnCell(Sender: TObject;
      const Rect: TRect; DataCol: Integer; Column: TColumn;
      State: TGridDrawState);
    procedure grid_est_empl_propKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure grid_est_empl_propMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure btEntrarComEstoqueUsadoTercClick(Sender: TObject);
    procedure btSairComEstoqueUsadoTercClick(Sender: TObject);
    procedure btEntrarComEstoqueUsadoPropClick(Sender: TObject);
    procedure btSairComEstoqueUsadoPropClick(Sender: TObject);
    procedure btCancelarEntradaConsigClick(Sender: TObject);
    procedure bt_renave_voltar_para_empl_consClick(Sender: TObject);
    procedure bt_renave_voltar_para_empl_terc_propClick(Sender: TObject);
    procedure btFecharAplicativoComEstoqueClick(Sender: TObject);
    procedure btCancelarEntradaTercClick(Sender: TObject);
  private
    FnfId: Integer;
    Fchassis: TArray<string>;

    dataSetEstoque: TConexao_OOP;
    dataSetEstoqueNovo: TConexao_OOP;
    dataSetEstoqueEmplConsig: TConexao_OOP;
    dataSetEstoqueEmplTerc: TConexao_OOP;
    dataSetEstoqueEmplProp: TConexao_OOP;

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
  tpVeiculo: TTpVeiculo;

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

  if page.ActivePage = ts_estoque_empl_consig then
    dataSetEstoque := dataSetEstoqueEmplConsig
  else if page.ActivePage = ts_estoque_empl_terc then
    dataSetEstoque := dataSetEstoqueEmplTerc
  else if page.ActivePage = ts_estoque_empl_prop then
    dataSetEstoque := dataSetEstoqueEmplProp
  else
    dataSetEstoque := dataSetEstoqueNovo;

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

  if page.ActivePage = ts_estoque_empl_consig then
  begin
    tpVeiculo := cVeiUsadoConsig;
    dataSetEstoque := dataSetEstoqueEmplConsig;
  end
  else if page.ActivePage = ts_estoque_empl_terc then
  begin
    tpVeiculo := cVeiUsadoTerc;
    dataSetEstoque := dataSetEstoqueEmplTerc;
  end
  else if page.ActivePage = ts_estoque_empl_prop then
  begin
    tpVeiculo := cVeiUsadoProp;
    dataSetEstoque := dataSetEstoqueEmplProp;
  end
  else
  begin
    tpVeiculo := cVeiNovo;
    dataSetEstoque := dataSetEstoqueNovo;
  end;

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
            memoLog.Lines.Add(Format('%s', [e.Message]));
            memoLog.Lines.Add('-')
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
        if tpVeiculo = cVeiUsadoConsig then
        begin
          memoLogEmplConsig.Lines.Add(api.LastErrorApi);
          memoLogEmplConsig.Lines.Add('-');
        end
        else if tpVeiculo = cVeiUsadoTerc then
        begin
          memoLogEmplTerc.Lines.Add(api.LastErrorApi);
          memoLogEmplTerc.Lines.Add('-');
        end
        else if tpVeiculo = cVeiUsadoProp then
        begin
          memoLogEmplProp.Lines.Add(api.LastErrorApi);
          memoLogEmplProp.Lines.Add('-');
        end
        else
        begin
          memoLog.Lines.Add(api.LastErrorApi);
          memoLog.Lines.Add('-');
        end;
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
  chs := [];

  if page.ActivePage = ts_estoque_empl_consig then
    dataSetEstoque := dataSetEstoqueEmplConsig
  else if page.ActivePage = ts_estoque_empl_terc then
    dataSetEstoque := dataSetEstoqueEmplTerc
  else if page.ActivePage = ts_estoque_empl_prop then
    dataSetEstoque := dataSetEstoqueEmplProp
  else
    dataSetEstoque := dataSetEstoque;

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
end;

procedure TformVeiculosZeroEntradaEstoque.btFecharAplicativoComEstoqueClick(Sender: TObject);
begin
  Close;
end;

procedure TformVeiculosZeroEntradaEstoque.BtPdfAtpvClick(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  try
    var api := TApiRenaveSingleton.GetInstance();

    api.raiseError := False;
    var atpv := api.GetPdfAtpv(dataSetEstoqueNovo.fstr('chassi'));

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
begin

  try
    var repo := TRenaveRepoSingleton.GetInstance();

    if not repo.Auditor.Processo('RNV004').SetMensagem('Chassi ' + dataSetRenave.fstr('chassi') )
      .Cancelar.Permitido then
      Exit;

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

    dataSetRenave.Refresh;
    dataSetEstoque.Refresh;

  except on E: Exception do
    begin
      ShowAtencao(e.Message);
    end;
  end;

end;

procedure TformVeiculosZeroEntradaEstoque.btCancelarEntradaConsigClick(
  Sender: TObject);
begin

  try
    var repo := TRenaveRepoSingleton.GetInstance();

    if not repo.Auditor.Processo('RNV013').SetMensagem('Chassi ' + dataSetRenave.fstr('chassi') )
      .Cancelar.Permitido then
      Exit;

    var payload := TSolicitacaoCancelamentoConsignadoModel.Create;

    payload.cpfOperadorResponsavel := repo.cpfResponsavel;

    payload.veiculo := TVeiculoCancelamentoConsignadoModel.Create;
    payload.veiculo.placa := dataSetRenave.fstr('placa');
    payload.veiculo.renavam := dataSetRenave.fstr('renavam');

    payload.veiculo.numeroCrv := dataSetRenave.fstr('Numero CRV');
    payload.veiculo.codigoSegurancaCrv := dataSetRenave.fstr('Cod segur CRV');

    if (trim(payload.veiculo.numeroCrv) = '') or (trim(payload.veiculo.codigoSegurancaCrv) = '') then
    begin
      try
        Application.CreateForm(TformInformarDadosCrv, formInformarDadosCrv);
        formInformarDadosCrv.lb_inf_chassi.Caption := dataSetRenave.fstr('chassi');
        formInformarDadosCrv.lb_inf_placa.Caption := dataSetRenave.fstr('placa');
        formInformarDadosCrv.lb_inf_renavam.Caption := dataSetRenave.fstr('renavam');

        formInformarDadosCrv.lb_inf_renavam.Visible := trim(dataSetRenave.fstr('renavam')) <> '';
        formInformarDadosCrv.lb_renavam.Visible := trim(dataSetRenave.fstr('renavam')) <> '';

        formInformarDadosCrv.lb_tipo_crv.Visible := False;
        formInformarDadosCrv.cb_tipo_crv.Visible := False;

        formInformarDadosCrv.ed_num_crv.Text := payload.veiculo.numeroCrv;
        formInformarDadosCrv.ed_cod_seg_crv.Text := payload.veiculo.codigoSegurancaCrv;

        if formInformarDadosCrv.ShowModal <> mrOk then
          Exit;

        payload.veiculo.numeroCrv := formInformarDadosCrv.ed_num_crv.Text;
        payload.veiculo.codigoSegurancaCrv := formInformarDadosCrv.ed_cod_seg_crv.Text;
      finally
        formInformarDadosCrv.Free;
      end;
    end;

    var estoque := TApiRenaveSingleton.GetInstance().PostConsignadoSolicitarCancelamento(payload);

    if estoque then


    dataSetRenave.Refresh;
    dataSetEstoque.Refresh;

  except on E: Exception do
    begin
      ShowAtencao(e.Message);
    end;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btCancelarEntradaTercClick(
  Sender: TObject);
begin
  try
    var repo := TRenaveRepoSingleton.GetInstance();

    if not repo.Auditor.Processo('RNV013').SetMensagem('Chassi ' + dataSetRenave.fstr('chassi') )
      .Cancelar.Permitido then
      Exit;

    var payload := TSolicitacaoCancelamentoEntradaEstoqueEmplacadoModel.Create;

    payload.cpfOperadorResponsavel := repo.cpfResponsavel;
    payload.dataCancelamentoEstoque := Now;

    payload.veiculo := TVeiculoCancelamentoEntradaEstoqueEmplacadoModel.Create;
    payload.veiculo.placa := dataSetRenave.fstr('placa');
    payload.veiculo.renavam := dataSetRenave.fstr('renavam');

    payload.veiculo.numeroCrv := dataSetRenave.fstr('Numero CRV');

    if (trim(payload.veiculo.numeroCrv) = '') then
    begin
      try
        Application.CreateForm(TformInformarDadosCrv, formInformarDadosCrv);
        formInformarDadosCrv.lb_inf_chassi.Caption := dataSetRenave.fstr('chassi');
        formInformarDadosCrv.lb_inf_placa.Caption := dataSetRenave.fstr('placa');
        formInformarDadosCrv.lb_inf_renavam.Caption := dataSetRenave.fstr('renavam');

        formInformarDadosCrv.lb_inf_renavam.Visible := trim(dataSetRenave.fstr('renavam')) <> '';
        formInformarDadosCrv.lb_renavam.Visible := trim(dataSetRenave.fstr('renavam')) <> '';

        formInformarDadosCrv.lb_tipo_crv.Visible := False;
        formInformarDadosCrv.cb_tipo_crv.Visible := False;

        formInformarDadosCrv.lb_cod_seg_crv.Visible := False;
        formInformarDadosCrv.ed_cod_seg_crv.Visible := False;

        formInformarDadosCrv.ed_num_crv.Text := payload.veiculo.numeroCrv;

        if formInformarDadosCrv.ShowModal <> mrOk then
          Exit;

        payload.veiculo.numeroCrv := formInformarDadosCrv.ed_num_crv.Text;
      finally
        formInformarDadosCrv.Free;
      end;
    end;

    var estoque := TApiRenaveSingleton.GetInstance().PostCancelamentoEntradaEstoqueEmplacado(payload);

    if Assigned(estoque) then
      repo.PostEstoqueVeiculo([estoque]);

    dataSetRenave.Refresh;
    dataSetEstoque.Refresh;

  except on E: Exception do
    begin
      ShowAtencao(e.Message);
    end;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btCancelarSaidaClick(
  Sender: TObject);
var
  dataCanc: TDateTime;
begin

  try
    var repo := TRenaveRepoSingleton.GetInstance();

    if not repo.Auditor.Processo('RNV006').SetMensagem('Chassi ' + dataSetRenave.fstr('chassi') )
      .Cancelar.Permitido then
      Exit;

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
      page.ActivePage := ts_estoque;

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

    if not repo.Auditor.Processo('RNV007').SetMensagem('Chassi ' + dataSetEstoqueNovo.fstr('chassi') )
      .Inserir.Permitido then
      Exit;

    if repo.cpfResponsavel.Trim.IsEmpty then
      raise Exception.Create('CPF do responsável não informado. Deve estar presente na configuração do Renave');

    if dataSetEstoqueNovo.fstr('estoque_renave').IsEmpty then
    begin
      if ShowConfirmacao('Sem informação do estoque Renave' + sLineBreak +
                         'Deseja consultar dados agora?') = IDYES then
        AtualizarEstoqueRenave(dataSetEstoqueNovo, [dataSetEstoqueNovo.fstr('chassi')]);
      Exit;
    end;

    var payload := repo.GetSolicitacaoDevolucaoMontadora(dataSetEstoqueNovo.fstr('chassi'), dataSetEstoqueNovo.fint('nf_id'));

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

    dataSetEstoqueNovo.DataSet.CancelUpdates;
    dataSetEstoqueNovo.Refresh;

  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btEntrarComEstoqueClick(
  Sender: TObject);
begin
  var repo := TRenaveRepoSingleton.GetInstance();

  if not repo.Auditor.Processo('RNV003')
    .Inserir.Permitido then
    Exit;

  memoLog.Lines.Clear;
  disableControls;
  try
    var api := TApiRenaveSingleton.GetInstance();

    if repo.cpfResponsavel.IsEmpty then
      raise Exception.Create('CPF do responsável não informado. Deve estar presente na configuração do Renave');

    dataSetEstoqueNovo.prepare_loop('sel = ''S'' ').Last.First;

    ProgressBar.Max := dataSetEstoqueNovo.DataSet.RecordCount;
    lbProgress.Caption := 'Enviando informação de entrada em estoque';

    while not dataSetEstoqueNovo.Eof do
    begin
      ProgressBar.Position := dataSetEstoqueNovo.DataSet.RecNo;
      Application.ProcessMessages;

      var payload := TSolicitacaoEntradaEstoqueZeroModel.Create;
      payload.chassi := dataSetEstoqueNovo.fstr('chassi');
      payload.chaveNotaFiscal := dataSetEstoqueNovo.fstr('chave_nfe_compra');
      payload.cpfOperadorResponsavel := repo.cpfResponsavel;
      payload.dataEntradaEstoque := dataSetEstoqueNovo.fdatet('data_entrada');
      payload.quilometragemHodometro := dataSetEstoqueNovo.fint('kmhodometro');
      payload.dataHoraMedicaoHodometro := dataSetEstoqueNovo.fdatet('dataHoraMedicaoHodometro');
      payload.valorCompra := dataSetEstoqueNovo.ffloat('valor_compra');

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

      dataSetEstoqueNovo.Next;
    end;

    dataSetEstoqueNovo.DataSet.CancelUpdates;
    dataSetEstoqueNovo.Refresh;

  finally
    dataSetEstoqueNovo.prepare_loop_done();
    EnableControls;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btEntrarComEstoqueUsadoPropClick(
  Sender: TObject);
var
  vEmails: TArray<string>;
  vEmail: string;
begin
  var repo := TRenaveRepoSingleton.GetInstance();

  if not repo.Auditor.Processo('RNV014')
    .Inserir.Permitido then
    Exit;

  memoLogEmplProp.Lines.Clear;
  disableControls;
  try
    var api := TApiRenaveSingleton.GetInstance();

    if repo.cpfResponsavel.IsEmpty then
      raise Exception.Create('CPF do responsável não informado. Deve estar presente na configuração do Renave');

    dataSetEstoqueEmplProp.prepare_loop('sel = ''S'' ').Last.First;

    ProgressBarEmplProp.Max := dataSetEstoqueEmplProp.DataSet.RecordCount;
    lbProgressEmplProp.Caption := 'Enviando informação de entrada em estoque';

    while not dataSetEstoqueEmplProp.Eof do
    begin
      ProgressBarEmplProp.Position := dataSetEstoqueEmplProp.DataSet.RecNo;
      Application.ProcessMessages;

      var payload := TSolicitacaoEntradaEstoqueTerceiroEmplacadoModel.Create;
      payload.cpfOperadorResponsavel := repo.cpfResponsavel;
      payload.dataCompra := dataSetEstoqueEmplProp.fdatet('data_entrada');
      payload.emailEstabelecimento := repo.emailEstabelecimento;
      payload.emailVendedor := '';

      vEmails := SplitEmails(dataSetEstoqueEmplProp.fstr('email'));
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
          Exit;

        payload.emailVendedor := vEmail;
      end;

      payload.valorCompra := dataSetEstoqueEmplProp.ffloat('valor_compra');

      payload.veiculo := TVeiculoEntradaEstoqueTerceiroEmplacadoModel.Create;
      payload.veiculo.placa := dataSetEstoqueEmplProp.fstr('placa');
      payload.veiculo.renavam := dataSetEstoqueEmplProp.fstr('renavam');

      payload.veiculo.dataHoraMedicaoHodometro := dataSetEstoqueNovo.fdatet('dataHoraMedicaoHodometro');
      payload.veiculo.quilometragemHodometro := dataSetEstoqueEmplProp.fint('kmhodometro');

      payload.veiculo.documentoProprietarioAtual := dataSetEstoqueEmplProp.fstr('cnpj_cpf');
      payload.veiculo.tipoDocumentoProprietarioAtual := IfThen(Length(trim(dataSetEstoqueEmplProp.fstr('cnpj_cpf'))) = 14, 'CNPJ', 'CPF');

      try
        Application.CreateForm(TformInformarDadosCrv, formInformarDadosCrv);
        formInformarDadosCrv.lb_inf_chassi.Caption := dataSetEstoqueEmplProp.fstr('chassi');
        formInformarDadosCrv.lb_inf_placa.Caption := dataSetEstoqueEmplProp.fstr('placa');
        formInformarDadosCrv.lb_inf_renavam.Caption := dataSetEstoqueEmplProp.fstr('renavam');

        formInformarDadosCrv.lb_inf_renavam.Visible := trim(dataSetEstoqueEmplProp.fstr('renavam')) <> '';
        formInformarDadosCrv.lb_renavam.Visible := trim(dataSetEstoqueEmplProp.fstr('renavam')) <> '';

        if formInformarDadosCrv.ShowModal <> mrOk then
          Exit;

        payload.veiculo.tipoCrv := formInformarDadosCrv.cb_tipo_crv.Items[formInformarDadosCrv.cb_tipo_crv.ItemIndex];
        payload.veiculo.numeroCrv := formInformarDadosCrv.ed_num_crv.Text;
        payload.veiculo.codigoSegurancaCrv := formInformarDadosCrv.ed_cod_seg_crv.Text;
      finally
        formInformarDadosCrv.Free;
      end;

      try
        var entrada := api.PostEntradaEstoqueEmplacadoTerc(payload);

        if Assigned(entrada) then
          repo.PostEstoqueVeiculo([entrada]);

        repo.Auditor.GravarMensagem('Entrada confirmada Chassi %s', [payload.veiculo.placa]);

      except on E: Exception do
        begin
          memoLogEmplProp.Lines.Add(Format('%s - %s', [payload.veiculo.placa, e.Message]));
          memoLogEmplProp.Lines.Add('-')
        end;
      end;

      dataSetEstoqueEmplProp.Next;
    end;

    dataSetEstoqueEmplProp.DataSet.CancelUpdates;
    dataSetEstoqueEmplProp.Refresh;

  finally
    dataSetEstoqueEmplProp.prepare_loop_done();
    EnableControls;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btEntrarComEstoqueUsadoTercClick(
  Sender: TObject);
var
  vEmails: TArray<string>;
  vEmail: string;
begin
  var repo := TRenaveRepoSingleton.GetInstance();

  if not repo.Auditor.Processo('RNV014')
    .Inserir.Permitido then
    Exit;

  memoLogEmplTerc.Lines.Clear;
  disableControls;
  try
    var api := TApiRenaveSingleton.GetInstance();

    if repo.cpfResponsavel.IsEmpty then
      raise Exception.Create('CPF do responsável não informado. Deve estar presente na configuração do Renave');

    dataSetEstoqueEmplTerc.prepare_loop('sel = ''S'' ').Last.First;

    ProgressBarEmplTerc.Max := dataSetEstoqueEmplTerc.DataSet.RecordCount;
    lbProgressEmplTerc.Caption := 'Enviando informação de entrada em estoque';

    while not dataSetEstoqueEmplTerc.Eof do
    begin
      ProgressBarEmplTerc.Position := dataSetEstoqueEmplTerc.DataSet.RecNo;
      Application.ProcessMessages;

      var payload := TSolicitacaoEntradaEstoqueTerceiroEmplacadoModel.Create;
      payload.cpfOperadorResponsavel := repo.cpfResponsavel;
      payload.dataCompra := dataSetEstoqueEmplTerc.fdatet('data_entrada');
      payload.emailEstabelecimento := repo.emailEstabelecimento;
      payload.emailVendedor := '';

      vEmails := SplitEmails(dataSetEstoqueEmplTerc.fstr('email'));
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
          Exit;

        payload.emailVendedor := vEmail;
      end;

      payload.valorCompra := dataSetEstoqueEmplTerc.ffloat('valor_compra');

      payload.veiculo := TVeiculoEntradaEstoqueTerceiroEmplacadoModel.Create;
      payload.veiculo.placa := dataSetEstoqueEmplTerc.fstr('placa');
      payload.veiculo.renavam := dataSetEstoqueEmplTerc.fstr('renavam');

      payload.veiculo.dataHoraMedicaoHodometro := dataSetEstoqueNovo.fdatet('dataHoraMedicaoHodometro');
      payload.veiculo.quilometragemHodometro := dataSetEstoqueEmplTerc.fint('kmhodometro');

      payload.veiculo.documentoProprietarioAtual := dataSetEstoqueEmplTerc.fstr('cnpj_cpf');
      payload.veiculo.tipoDocumentoProprietarioAtual := IfThen(Length(trim(dataSetEstoqueEmplTerc.fstr('cnpj_cpf'))) = 14, 'CNPJ', 'CPF');

      try
        Application.CreateForm(TformInformarDadosCrv, formInformarDadosCrv);
        formInformarDadosCrv.lb_inf_chassi.Caption := dataSetEstoqueEmplTerc.fstr('chassi');
        formInformarDadosCrv.lb_inf_placa.Caption := dataSetEstoqueEmplTerc.fstr('placa');
        formInformarDadosCrv.lb_inf_renavam.Caption := dataSetEstoqueEmplTerc.fstr('renavam');

        formInformarDadosCrv.lb_inf_renavam.Visible := trim(dataSetEstoqueEmplTerc.fstr('renavam')) <> '';
        formInformarDadosCrv.lb_renavam.Visible := trim(dataSetEstoqueEmplTerc.fstr('renavam')) <> '';

        if formInformarDadosCrv.ShowModal <> mrOk then
          Exit;

        payload.veiculo.tipoCrv := formInformarDadosCrv.cb_tipo_crv.Items[formInformarDadosCrv.cb_tipo_crv.ItemIndex];
        payload.veiculo.numeroCrv := formInformarDadosCrv.ed_num_crv.Text;
        payload.veiculo.codigoSegurancaCrv := formInformarDadosCrv.ed_cod_seg_crv.Text;
      finally
        formInformarDadosCrv.Free;
      end;

      try
        var entrada := api.PostEntradaEstoqueEmplacadoTerc(payload);

        if Assigned(entrada) then
          repo.PostEstoqueVeiculo([entrada]);

        repo.Auditor.GravarMensagem('Entrada confirmada Chassi %s', [payload.veiculo.placa]);

      except on E: Exception do
        begin
          memoLogEmplTerc.Lines.Add(Format('%s - %s', [payload.veiculo.placa, e.Message]));
          memoLogEmplTerc.Lines.Add('-')
        end;
      end;

      dataSetEstoqueEmplTerc.Next;
    end;

    dataSetEstoqueEmplTerc.DataSet.CancelUpdates;
    dataSetEstoqueEmplTerc.Refresh;

  finally
    dataSetEstoqueEmplTerc.prepare_loop_done();
    EnableControls;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btEntrarConsignadoEstoqueClick(
  Sender: TObject);
begin
  var repo := TRenaveRepoSingleton.GetInstance();

  if not repo.Auditor.Processo('RNV012')
    .Inserir.Permitido then
    Exit;

  memoLogEmplConsig.Lines.Clear;
  disableControls;
  try
    var api := TApiRenaveSingleton.GetInstance();

    if repo.cpfResponsavel.IsEmpty then
      raise Exception.Create('CPF do responsável não informado. Deve estar presente na configuração do Renave');

    dataSetEstoqueEmplConsig.prepare_loop('sel = ''S'' ').Last.First;

    ProgressBarEmplConsig.Max := dataSetEstoqueEmplConsig.DataSet.RecordCount;
    lbProgressEmplConsig.Caption := 'Enviando informação de entrada em estoque';

    while not dataSetEstoqueEmplConsig.Eof do
    begin
      ProgressBarEmplConsig.Position := dataSetEstoqueEmplConsig.DataSet.RecNo;
      Application.ProcessMessages;

      var payload := TSolicitacaoEntradaConsignadoModel.Create;
      payload.cpfOperadorResponsavel := repo.cpfResponsavel;

      payload.veiculo := TVeiculoEntradaConsignadoModel.Create;
      payload.veiculo.chassi := dataSetEstoqueEmplConsig.fstr('chassi');
      payload.veiculo.placa := dataSetEstoqueEmplConsig.fstr('placa');
      payload.veiculo.renavam := dataSetEstoqueEmplConsig.fstr('renavam');

      payload.veiculo.documentoProprietarioAtual := dataSetEstoqueEmplConsig.fstr('cnpj_cpf');
      payload.veiculo.tipoDocumentoProprietarioAtual := IfThen(Length(trim(dataSetEstoqueEmplConsig.fstr('cnpj_cpf'))) = 14, 'CNPJ', 'CPF');

      try
        Application.CreateForm(TformInformarDadosCrv, formInformarDadosCrv);
        formInformarDadosCrv.lb_inf_chassi.Caption := dataSetEstoqueEmplConsig.fstr('chassi');
        formInformarDadosCrv.lb_inf_placa.Caption := dataSetEstoqueEmplConsig.fstr('placa');
        formInformarDadosCrv.lb_inf_renavam.Caption := dataSetEstoqueEmplConsig.fstr('renavam');

        formInformarDadosCrv.lb_inf_renavam.Visible := trim(dataSetEstoqueEmplConsig.fstr('renavam')) <> '';
        formInformarDadosCrv.lb_renavam.Visible := trim(dataSetEstoqueEmplConsig.fstr('renavam')) <> '';

        if formInformarDadosCrv.ShowModal <> mrOk then
          Exit;

        payload.veiculo.tipoCrv := formInformarDadosCrv.cb_tipo_crv.Items[formInformarDadosCrv.cb_tipo_crv.ItemIndex];
        payload.veiculo.numeroCrv := formInformarDadosCrv.ed_num_crv.Text;
        payload.veiculo.codigoSegurancaCrv := formInformarDadosCrv.ed_cod_seg_crv.Text;
      finally
        formInformarDadosCrv.Free;
      end;

      try
        var entrada := api.PostConsignadoSolicitarEntrada(payload);

        if Assigned(entrada) then
          repo.PostEstoqueVeiculoEmpl([entrada]);

        repo.Auditor.GravarMensagem('Entrada confirmada Chassi %s', [payload.veiculo.chassi]);

      except on E: Exception do
        begin
          memoLogEmplConsig.Lines.Add(Format('%s - %s', [payload.veiculo.chassi, e.Message]));
          memoLogEmplConsig.Lines.Add('-')
        end;
      end;

      dataSetEstoqueEmplConsig.Next;
    end;

    dataSetEstoqueEmplConsig.DataSet.CancelUpdates;
    dataSetEstoqueEmplConsig.Refresh;

  finally
    dataSetEstoqueEmplConsig.prepare_loop_done();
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

    if not repo.Auditor.Processo('RNV005').SetMensagem('Chassi ' + dataSetEstoqueNovo.fstr('chassi') )
      .Inserir.Permitido then
      Exit;

    if repo.cpfResponsavel.Trim.IsEmpty then
      raise Exception.Create('CPF do responsável não informado. Deve estar presente na configuração do Renave');

    if dataSetEstoqueNovo.fstr('estoque_renave').IsEmpty then
    begin
      if ShowConfirmacao('Sem informação do estoque Renave' + sLineBreak +
                         'Deseja consultar dados agora?') = IDYES then
        AtualizarEstoqueRenave(dataSetEstoqueNovo, [dataSetEstoqueNovo.fstr('chassi')]);
      Exit;
    end;

    var payload := repo.GetSolicitacaoSaida(dataSetEstoqueNovo.fstr('chassi'), dataSetEstoqueNovo.fint('nf_id'));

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
      if payload.comprador.email.Trim.IsEmpty then
      begin
        if not InputQuery('Email comprador em branco', 'Por favor informe o email do comprador', text) then
          Exit;
        payload.comprador.email := text.Trim;
        if payload.comprador.email.Trim.IsEmpty then
          Exit;
      end;

      var estoqueRenave := repo.GetLastEstoqueZeroRenave(dataSetEstoqueNovo.fstr('chassi'));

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

    dataSetEstoqueNovo.DataSet.CancelUpdates;
    dataSetEstoqueNovo.Refresh;

  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btSairComEstoqueUsadoPropClick(
  Sender: TObject);
var
  dados: array of string;
  dataSaida: TDateTime;
begin
  memoLogEmplProp.Lines.Clear;
  Screen.Cursor := crHourGlass;
  try
    lbProgress.Caption := 'Iniciando processo';
    ProgressBarEmplProp.Min := 0;
    ProgressBarEmplProp.Position := 0;

    var api := TApiRenaveSingleton.GetInstance();
    var repo := TRenaveRepoSingleton.GetInstance();

    if not repo.Auditor.Processo('RNV016').SetMensagem('Chassi ' + dataSetEstoqueEmplProp.fstr('chassi') )
      .Inserir.Permitido then
      Exit;

    if repo.cpfResponsavel.Trim.IsEmpty then
      raise Exception.Create('CPF do responsável não informado. Deve estar presente na configuração do Renave');

    if dataSetEstoqueEmplProp.fstr('estoque_renave').IsEmpty then
    begin
      if ShowConfirmacao('Sem informação do estoque Renave' + sLineBreak +
                         'Deseja consultar dados agora?') = IDYES then
        AtualizarEstoqueRenave(dataSetEstoqueEmplProp, [dataSetEstoqueEmplProp.fstr('chassi')]);
      Exit;
    end;

    var payload := repo.GetSolicitacaoSaidaEmplacado(dataSetEstoqueEmplProp.fstr('chassi'), dataSetEstoqueEmplProp.fint('nf_id'));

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
      if payload.comprador.email.Trim.IsEmpty then
      begin
        if not InputQuery('Email comprador em branco', 'Por favor informe o email do comprador', text) then
          Exit;
        payload.comprador.email := text.Trim;
        if payload.comprador.email.Trim.IsEmpty then
          Exit;
      end;

      var estoqueRenave := repo.GetLastEstoqueZeroRenave(dataSetEstoqueEmplProp.fstr('chassi'));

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

      var estoque := api.PostSaidaEstoqueEmplacadoTerc(payload);

      if Assigned(estoque) then
        repo.PostEstoqueVeiculo([estoque]);

    except on E: Exception do
      begin
        memoLogEmplProp.Lines.Add(e.Message);
        memoLogEmplProp.Lines.Add('-')
      end;
    end;

    dataSetEstoqueEmplProp.DataSet.CancelUpdates;
    dataSetEstoqueEmplProp.Refresh;

  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.btSairComEstoqueUsadoTercClick(
  Sender: TObject);
var
  dados: array of string;
  dataSaida: TDateTime;
begin
  memoLogEmplTerc.Lines.Clear;
  Screen.Cursor := crHourGlass;
  try
    lbProgress.Caption := 'Iniciando processo';
    ProgressBarEmplTerc.Min := 0;
    ProgressBarEmplTerc.Position := 0;

    var api := TApiRenaveSingleton.GetInstance();
    var repo := TRenaveRepoSingleton.GetInstance();

    if not repo.Auditor.Processo('RNV016').SetMensagem('Chassi ' + dataSetEstoqueEmplTerc.fstr('chassi') )
      .Inserir.Permitido then
      Exit;

    if repo.cpfResponsavel.Trim.IsEmpty then
      raise Exception.Create('CPF do responsável não informado. Deve estar presente na configuração do Renave');

    if dataSetEstoqueEmplTerc.fstr('estoque_renave').IsEmpty then
    begin
      if ShowConfirmacao('Sem informação do estoque Renave' + sLineBreak +
                         'Deseja consultar dados agora?') = IDYES then
        AtualizarEstoqueRenave(dataSetEstoqueEmplTerc, [dataSetEstoqueEmplTerc.fstr('chassi')]);
      Exit;
    end;

    var payload := repo.GetSolicitacaoSaidaEmplacado(dataSetEstoqueEmplTerc.fstr('chassi'), dataSetEstoqueEmplTerc.fint('nf_id'));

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
      if payload.comprador.email.Trim.IsEmpty then
      begin
        if not InputQuery('Email comprador em branco', 'Por favor informe o email do comprador', text) then
          Exit;
        payload.comprador.email := text.Trim;
        if payload.comprador.email.Trim.IsEmpty then
          Exit;
      end;

      var estoqueRenave := repo.GetLastEstoqueZeroRenave(dataSetEstoqueEmplTerc.fstr('chassi'));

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

      var estoque := api.PostSaidaEstoqueEmplacadoTerc(payload);

      if Assigned(estoque) then
        repo.PostEstoqueVeiculo([estoque]);

    except on E: Exception do
      begin
        memoLogEmplTerc.Lines.Add(e.Message);
        memoLogEmplTerc.Lines.Add('-')
      end;
    end;

    dataSetEstoqueEmplTerc.DataSet.CancelUpdates;
    dataSetEstoqueEmplTerc.Refresh;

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
  dataSetEstoqueNovo.CheckUnCheckAllRows(True);
end;

procedure TformVeiculosZeroEntradaEstoque.bt_check_all_empl_consigClick(
  Sender: TObject);
begin
  dataSetEstoqueEmplConsig.CheckUnCheckAllRows(True);
end;

procedure TformVeiculosZeroEntradaEstoque.bt_check_all_empl_propClick(
  Sender: TObject);
begin
  dataSetEstoqueEmplProp.CheckUnCheckAllRows(True);
end;

procedure TformVeiculosZeroEntradaEstoque.bt_check_all_empl_tercClick(
  Sender: TObject);
begin
  dataSetEstoqueEmplTerc.CheckUnCheckAllRows(True);
end;

procedure TformVeiculosZeroEntradaEstoque.bt_cidade_voltar_para_estoqueClick(
  Sender: TObject);
begin
  ts_cidade.TabVisible := False;

  if tpVeiculo = cVeiUsadoConsig then
  begin
    page.ActivePage := ts_estoque_empl_consig;
    ts_estoque_empl_consig.Show;
  end
  else if tpVeiculo = cVeiUsadoTerc then
  begin
    page.ActivePage := ts_estoque_empl_terc;
    ts_estoque_empl_terc.Show;
  end
  else if tpVeiculo = cVeiUsadoProp then
  begin
    page.ActivePage := ts_estoque_empl_prop;
    ts_estoque_empl_prop.Show;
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
  dataSetEstoqueNovo.CheckUnCheckAllRows(False);
end;

procedure TformVeiculosZeroEntradaEstoque.bt_uncheck_all_empl_consigClick(
  Sender: TObject);
begin
  dataSetEstoqueEmplConsig.CheckUnCheckAllRows(False);
end;

procedure TformVeiculosZeroEntradaEstoque.bt_uncheck_all_empl_propClick(
  Sender: TObject);
begin
  dataSetEstoqueEmplProp.CheckUnCheckAllRows(False);
end;

procedure TformVeiculosZeroEntradaEstoque.bt_uncheck_all_empl_tercClick(
  Sender: TObject);
begin
  dataSetEstoqueEmplTerc.CheckUnCheckAllRows(False);
end;

procedure TformVeiculosZeroEntradaEstoque.bt_close_pnerroClick(
  Sender: TObject);
begin
  pn_error.Visible := False;
end;

procedure TformVeiculosZeroEntradaEstoque.bt_close_pnerro_empl_consigClick(
  Sender: TObject);
begin
  pn_error_empl_consig.Visible := False;
end;

procedure TformVeiculosZeroEntradaEstoque.bt_close_pnerro_empl_propClick(
  Sender: TObject);
begin
  pn_error_empl_prop.Visible := False;
end;

procedure TformVeiculosZeroEntradaEstoque.bt_close_pnerro_empl_tercClick(
  Sender: TObject);
begin
  pn_error_empl_terc.Visible := False;
end;

procedure TformVeiculosZeroEntradaEstoque.bt_renave_voltar_para_empl_consClick(
  Sender: TObject);
begin
  ts_renave_empl_consig.TabVisible := False;

  if tpVeiculo = cVeiUsadoConsig then
  begin
    page.ActivePage := ts_estoque_empl_consig;
    ts_estoque_empl_consig.Show;
  end
  else if tpVeiculo = cVeiUsadoTerc then
  begin
    page.ActivePage := ts_estoque_empl_terc;
    ts_estoque_empl_terc.Show;
  end
  else if tpVeiculo = cVeiUsadoProp then
  begin
    page.ActivePage := ts_estoque_empl_prop;
    ts_estoque_empl_prop.Show;
  end
  else
  begin
    page.ActivePage := ts_estoque;
    ts_estoque.Show;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.bt_renave_voltar_para_empl_terc_propClick(
  Sender: TObject);
begin
  ts_renave_empl_terc_prop.TabVisible := False;

  if tpVeiculo = cVeiUsadoConsig then
  begin
    page.ActivePage := ts_estoque_empl_consig;
    ts_estoque_empl_consig.Show;
  end
  else if tpVeiculo = cVeiUsadoTerc then
  begin
    page.ActivePage := ts_estoque_empl_terc;
    ts_estoque_empl_terc.Show;
  end
  else if tpVeiculo = cVeiUsadoProp then
  begin
    page.ActivePage := ts_estoque_empl_prop;
    ts_estoque_empl_prop.Show;
  end
  else
  begin
    page.ActivePage := ts_estoque;
    ts_estoque.Show;
  end;
end;

procedure TformVeiculosZeroEntradaEstoque.bt_renave_voltar_para_estoqueClick(
  Sender: TObject);
begin
  ts_renave.TabVisible := False;

  if tpVeiculo = cVeiUsadoConsig then
  begin
    page.ActivePage := ts_estoque_empl_consig;
    ts_estoque_empl_consig.Show;
  end
  else if tpVeiculo = cVeiUsadoTerc then
  begin
    page.ActivePage := ts_estoque_empl_terc;
    ts_estoque_empl_terc.Show;
  end
  else if tpVeiculo = cVeiUsadoProp then
  begin
    page.ActivePage := ts_estoque_empl_prop;
    ts_estoque_empl_prop.Show;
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

  if tpVeiculo = cVeiUsadoConsig then
  begin
    page.ActivePage := ts_estoque_empl_consig;
    ts_estoque_empl_consig.Show;
  end
  else if tpVeiculo = cVeiUsadoTerc then
  begin
    page.ActivePage := ts_estoque_empl_terc;
    ts_estoque_empl_terc.Show;
  end
  else if tpVeiculo = cVeiUsadoProp then
  begin
    page.ActivePage := ts_estoque_empl_prop;
    ts_estoque_empl_prop.Show;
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
  pnProgressEmplConsig.Visible := True;
  pnProgressEmplTerc.Visible := True;
  pnProgressEmplProp.Visible := True;

  pn_estoque.Enabled := False;
  pn_estoque_empl_consig.Enabled := False;
  pn_estoque_empl_terc.Enabled := False;
  pn_estoque_empl_prop.Enabled := False;

  pn_error.Visible := False;
  pn_error_empl_consig.Visible := False;
  pn_error_empl_terc.Visible := False;
  pn_error_empl_prop.Visible := False;
end;

procedure TformVeiculosZeroEntradaEstoque.EnableControls;
begin
  pnProgress.Visible := False;
  pnProgressEmplConsig.Visible := False;
  pnProgressEmplTerc.Visible := False;
  pnProgressEmplProp.Visible := False;

  grid_est.Visible := True;
  grid_est_empl_consig.Visible := True;
  grid_est_empl_terc.Visible := True;
  grid_est_empl_prop.Visible := True;

  pn_estoque.Enabled := True;
  pn_estoque_empl_consig.Enabled := True;
  pn_estoque_empl_terc.Enabled := True;
  pn_estoque_empl_prop.Enabled := True;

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
  ts_estoque_empl_consig.Caption   := 'Estoque Renave Veículo Emplacado';
  ts_estoque_empl_terc.Caption     := 'Estoque Renave Veículo Emplacado';
  ts_estoque_empl_prop.Caption     := 'Estoque Renave Veículo Emplacado';

  ts_renave.Caption                := 'Estoque Renave do Registro Zero Km';
  ts_renave_empl_consig.Caption    := 'Estoque Renave do Registro Emplacado';
  ts_renave_empl_terc_prop.Caption := 'Estoque Renave do Registro Emplacado';

  ts_estoque.TabVisible := False;
  ts_estoque_empl_consig.TabVisible := False;
  ts_estoque_empl_terc.TabVisible := False;
  ts_estoque_empl_prop.TabVisible := False;

  ts_renave.TabVisible := False;
  ts_renave_empl_consig.TabVisible := False;
  ts_renave_empl_terc_prop.TabVisible := False;

  ts_cidade.TabVisible := False;
  ts_solicitacao_saida.TabVisible := False;

  btSairComEstoque.Left := btEntrarComEstoque.Left;
  btSairComEstoque.Top := btEntrarComEstoque.Top;

  btSairComEstoqueUsadoTerc.Left := btEntrarComEstoqueUsadoTerc.Left;
  btSairComEstoqueUsadoTerc.Top := btEntrarComEstoqueUsadoTerc.Top;

  btSairComEstoqueUsadoProp.Left := btEntrarComEstoqueUsadoProp.Left;
  btSairComEstoqueUsadoProp.Top := btEntrarComEstoqueUsadoProp.Top;
end;

procedure TformVeiculosZeroEntradaEstoque.FormShow(Sender: TObject);
begin
  page.ActivePage := ts_estoque;

  var api := TApiRenaveSingleton.GetInstance();
  var repo := TRenaveRepoSingleton.GetInstance();

  if (repo.cpfResponsavel.IsEmpty) or
     (repo.emailEstabelecimento.IsEmpty) or
      (api.CertificateId.IsEmpty)  then
  begin
    ShowAtencao('Dados exigidos pelo RENAVE precisam ser configurados' + _DLB +
                ' ***** Dados do certificado digital *****' + _LB +
                'Selecione o certificado no menu "Meus dados e certificado" ' + _DLB +
                ' ***** Dados do responsavel *****' + _LB +
                ' * CPF do responsável' + _LB +
                ' * Email do estabelecimento' + _LB +
                'Acesse o menu "Configuração responsável"');
  end
  else
    TimerEstoque.Enabled := True;
end;

procedure TformVeiculosZeroEntradaEstoque.grid_estCellClick(
  Column: TColumn);
begin
  if Column.FieldName = 'SEL' then
    if Assigned(dataSetEstoqueNovo) then
      dataSetEstoqueNovo.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_consigCellClick(
  Column: TColumn);
begin
  if Column.FieldName = 'SEL' then
    if Assigned(dataSetEstoqueEmplConsig) then
      dataSetEstoqueEmplConsig.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_estDblClick(
  Sender: TObject);
begin
  if Assigned(dataSetEstoqueNovo) then
    dataSetEstoqueNovo.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_consigDblClick(
  Sender: TObject);
begin
  if Assigned(dataSetEstoqueEmplConsig) then
    dataSetEstoqueEmplConsig.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_consigDrawColumnCell(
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

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_consigKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Key in [VK_RETURN, VK_SPACE] then
    if Assigned(dataSetEstoqueEmplConsig) then
        dataSetEstoqueEmplConsig.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_consigMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if ssCtrl in Shift then
    if Assigned(dataSetEstoqueEmplConsig) then
      dataSetEstoqueEmplConsig.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_propCellClick(
  Column: TColumn);
begin
  if Column.FieldName = 'SEL' then
    if Assigned(dataSetEstoqueEmplProp) then
      dataSetEstoqueEmplProp.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_propDblClick(
  Sender: TObject);
begin
  if Assigned(dataSetEstoqueEmplProp) then
    dataSetEstoqueEmplProp.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_propDrawColumnCell(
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

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_propKeyDown(
  Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key in [VK_RETURN, VK_SPACE] then
    if Assigned(dataSetEstoqueEmplProp) then
        dataSetEstoqueEmplProp.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_propMouseUp(
  Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if ssCtrl in Shift then
    if Assigned(dataSetEstoqueEmplProp) then
      dataSetEstoqueEmplProp.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_tercCellClick(
  Column: TColumn);
begin
  if Column.FieldName = 'SEL' then
    if Assigned(dataSetEstoqueEmplTerc) then
      dataSetEstoqueEmplTerc.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_tercDblClick(
  Sender: TObject);
begin
  if Assigned(dataSetEstoqueEmplTerc) then
    dataSetEstoqueEmplTerc.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_tercDrawColumnCell(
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

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_tercKeyDown(
  Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key in [VK_RETURN, VK_SPACE] then
    if Assigned(dataSetEstoqueEmplTerc) then
        dataSetEstoqueEmplTerc.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_est_empl_tercMouseUp(
  Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if ssCtrl in Shift then
    if Assigned(dataSetEstoqueEmplTerc) then
      dataSetEstoqueEmplTerc.CheckUnCheckRow();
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
    if Assigned(dataSetEstoqueNovo) then
        dataSetEstoqueNovo.CheckUnCheckRow();
end;

procedure TformVeiculosZeroEntradaEstoque.grid_estMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if ssCtrl in Shift then
    if Assigned(dataSetEstoqueNovo) then
      dataSetEstoqueNovo.CheckUnCheckRow();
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

procedure TformVeiculosZeroEntradaEstoque.memoLogEmplConsigChange(Sender: TObject);
begin
  pn_error_empl_consig.Visible := True;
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
      dataSetEstoqueNovo := repo.GetDataSetVeiculosEmEstoque(nfId);
      dataSetEstoqueEmplConsig := repo.GetDataSetVeiculosEmEstoqueEmplConsig(nfId);
      dataSetEstoqueEmplTerc := repo.GetDataSetVeiculosEmEstoqueEmplTerc(nfId);
      dataSetEstoqueEmplProp := repo.GetDataSetVeiculosEmEstoqueEmplProp(nfId);
    end
    else
    begin
      dataSetEstoqueNovo := repo.GetDataSetVeiculosEmEstoque(chassis);
      dataSetEstoqueEmplConsig := repo.GetDataSetVeiculosEmEstoqueEmplConsig(chassis);
      dataSetEstoqueEmplTerc := repo.GetDataSetVeiculosEmEstoqueEmplTerc(chassis);
      dataSetEstoqueEmplProp := repo.GetDataSetVeiculosEmEstoqueEmplProp(chassis);
    end;
                                     
    grid_est.DataSource := dataSetEstoqueNovo.DataSourceOOP;
    grid_est_empl_consig.DataSource := dataSetEstoqueEmplConsig.DataSourceOOP;
    grid_est_empl_terc.DataSource := dataSetEstoqueEmplTerc.DataSourceOOP;
    grid_est_empl_prop.DataSource := dataSetEstoqueEmplProp.DataSourceOOP;

    btEntrarComEstoque.Visible := dataSetEstoqueNovo.fequals('e_s', 'E');
    btSairComEstoque.Visible := dataSetEstoqueNovo.fequals('e_s', 'S');
    Ajustardadoshodometro1.Enabled := btEntrarComEstoque.Visible;

    btEntrarConsignadoEstoque.Visible := dataSetEstoqueEmplConsig.fequals('e_s', 'E');
    
    btEntrarComEstoqueUsadoTerc.Visible := dataSetEstoqueEmplTerc.fequals('e_s', 'E');
    btSairComEstoqueUsadoTerc.Visible := dataSetEstoqueEmplTerc.fequals('e_s', 'S');

    btEntrarComEstoqueUsadoProp.Visible := dataSetEstoqueEmplProp.fequals('e_s', 'E');
    btSairComEstoqueUsadoProp.Visible := dataSetEstoqueEmplProp.fequals('e_s', 'S');

    ts_estoque.TabVisible := True;//not dataSetEstoqueNovo.IsEmpty;
//    ts_estoque_empl_consig.TabVisible := not dataSetEstoqueEmplConsig.IsEmpty;
//    ts_estoque_empl_terc.TabVisible := not dataSetEstoqueEmplTerc.IsEmpty;
//    ts_estoque_empl_prop.TabVisible := not dataSetEstoqueEmplProp.IsEmpty;

//    if (not dataSetEstoqueEmplConsig.IsEmpty) then
//        ts_estoque_empl_consig.Show
//    else if (not dataSetEstoqueEmplTerc.IsEmpty) then
//        ts_estoque_empl_terc.Show
//    else if (not dataSetEstoqueEmplProp.IsEmpty) then
//        ts_estoque_empl_prop.Show
//    else
        ts_estoque.Show;

//    btDevolucaoMontadora.Enabled := dataSetEstoqueNovo.fequals('e_s', 'S') and dataSetEstoqueNovo.fequals('finalidade', '4');

       {
    dataSetEstoqueNovo.prepare_loop().Last.First;

    ProgressBar.Max := dataSetEstoqueNovo.dataSet.RecordCount;
    lbProgress.Caption := 'Verificando estoque Renave';

    while not dataSetEstoqueNovo.Eof do
    begin
      ProgressBar.Position := dataSetEstoqueNovo.dataSet.RecNo;
      Application.ProcessMessages;

      pends := api.GetVeiculoZeroKmPendenteEntradaEstoque(dataSetEstoqueNovo.fstr('chassi'));

      if Length(pends) > 0 then
      begin
        dataSetEstoqueNovo.Edit.Text['status_renave'] := 'ENTRADA PENDENTE';
        dataSetEstoqueNovo.Post;
      end;

      api.raiseError := False;
      estoques := api.GetVeiculoEstoque(dataSetEstoqueNovo.fstr('chassi'));

      repo.PostEstoqueVeiculo(estoques);

      if Length(estoques) > 0 then
      begin
        dataSetEstoqueNovo.Edit.Text['status_renave'] := estoques[High(estoques)].estado;
        dataSetEstoqueNovo.Post;
      end
      else if not api.LastErrorApi.IsEmpty then
      begin
        dataSetEstoqueNovo.Edit;
        if api.LastErrorApi.Contains('não foi encontrado no cadastro do Renavam') then
          dataSetEstoqueNovo.Text['status_renave'] := 'NAO ENCONTRADO';

        memoLog.Lines.Add(api.LastErrorApi);
        memoLog.Lines.Add('-');
        //dataSetEstoqueNovo.Text['mensagem'] := api.LastErrorApi;
        dataSetEstoqueNovo.Post;
      end;

      dataSetEstoqueNovo.Next;
    end;
    }

  finally
    dataSetEstoqueNovo.prepare_loop_done();
    dataSetEstoqueEmplConsig.prepare_loop_done();
    dataSetEstoqueEmplTerc.prepare_loop_done();
    dataSetEstoqueEmplProp.prepare_loop_done();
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
    if page.ActivePage = ts_estoque_empl_consig then
    begin
      tpVeiculo := cVeiUsadoConsig;
      dataSetEstoque := dataSetEstoqueEmplConsig;

      dataSetRenave := TRenaveRepoSingleton.GetInstance().GetDataSetVeiculosRenave(dataSetEstoque.fstr('chassi'), dataSetEstoque.fstr('placa'));

      grid_est_renave_empl_cons.DataSource := dataSetRenave.DataSourceOOP;
      ts_renave_empl_consig.TabVisible := True;
      page.ActivePage := ts_renave_empl_consig;
    end
    else if page.ActivePage = ts_estoque_empl_terc then
    begin
      tpVeiculo := cVeiUsadoTerc;
      dataSetEstoque := dataSetEstoqueEmplTerc;

      dataSetRenave := TRenaveRepoSingleton.GetInstance().GetDataSetVeiculosRenave(dataSetEstoque.fstr('chassi'), dataSetEstoque.fstr('placa'));

      grid_est_renave_empl_terc_prop.DataSource := dataSetRenave.DataSourceOOP;
      ts_renave_empl_terc_prop.TabVisible := True;
      page.ActivePage := ts_renave_empl_terc_prop;
    end
    else if page.ActivePage = ts_estoque_empl_prop then
    begin
      tpVeiculo := cVeiUsadoProp;
      dataSetEstoque := dataSetEstoqueEmplProp;

      dataSetRenave := TRenaveRepoSingleton.GetInstance().GetDataSetVeiculosRenave(dataSetEstoque.fstr('chassi'), dataSetEstoque.fstr('placa'));

      grid_est_renave_empl_terc_prop.DataSource := dataSetRenave.DataSourceOOP;
      ts_renave_empl_terc_prop.TabVisible := True;
      page.ActivePage := ts_renave_empl_terc_prop;
    end
    else
    begin
      tpVeiculo := cVeiNovo;
      dataSetEstoque := dataSetEstoqueNovo;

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
