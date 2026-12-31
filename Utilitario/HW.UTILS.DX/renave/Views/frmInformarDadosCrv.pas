unit frmInformarDadosCrv;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.Mask,
  Vcl.Buttons;

type
  TformInformarDadosCrv = class(TForm)
    Panel1: TPanel;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    Panel2: TPanel;
    GroupBox1: TGroupBox;
    lb_chassi: TLabel;
    lb_placa: TLabel;
    lb_inf_chassi: TLabel;
    lb_inf_placa: TLabel;
    Panel3: TPanel;
    lb_tipo_crv: TLabel;
    lb_num_crv: TLabel;
    lb_cod_seg_crv: TLabel;
    cb_tipo_crv: TComboBox;
    ed_num_crv: TMaskEdit;
    ed_cod_seg_crv: TMaskEdit;
    lb_renavam: TLabel;
    ed_renavam: TMaskEdit;
    procedure BitBtn1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  formInformarDadosCrv: TformInformarDadosCrv;

implementation

{$R *.dfm}

uses hw_utils;

procedure TformInformarDadosCrv.BitBtn1Click(Sender: TObject);
var
  num: Integer;
begin
  if ed_renavam.Visible then
  begin
    if trim(ed_renavam.Text) = '' then
    begin
      ShowAtencao('Renavam não informado');
      if ed_renavam.CanFocus then
        ed_renavam.SetFocus;
      Exit;
    end;

    if (Length(trim(ed_renavam.Text)) <> 11) then
    begin
      ShowAtencao('Renavam deve ter 11 caracteres');
      if ed_renavam.CanFocus then
        ed_renavam.SetFocus;
      Exit;
    end;
  end;

  if cb_tipo_crv.Visible then
  begin
    if cb_tipo_crv.ItemIndex < 0 then
    begin
      ShowAtencao('Tipo do CRV não informado');
      if cb_tipo_crv.CanFocus then
        cb_tipo_crv.SetFocus;
      Exit;
    end;
  end;

  if ed_num_crv.Visible then
  begin
    if trim(ed_num_crv.Text) = '' then
    begin
      ShowAtencao('Número do CRV não informado');
      if ed_num_crv.CanFocus then
        ed_num_crv.SetFocus;
      Exit;
    end;

    if (Length(trim(ed_num_crv.Text)) < 10) or (Length(trim(ed_num_crv.Text)) < 12) then
    begin
      ShowAtencao('Número do CRV deve entre 10 a 12 caracteres');
      if ed_num_crv.CanFocus then
        ed_num_crv.SetFocus;
      Exit;
    end;

    try
      StrToInt64(ed_num_crv.Text);
    except
      ShowAtencao('Número do CRV informado inválido');
      if ed_num_crv.CanFocus then
        ed_num_crv.SetFocus;
      Exit;
    end;
  end;

  if ed_cod_seg_crv.Visible then
  begin
    if trim(ed_cod_seg_crv.Text) = '' then
    begin
      ShowAtencao('Código de seguraça do CRV não informado');
      if ed_cod_seg_crv.CanFocus then
        ed_cod_seg_crv.SetFocus;
      Exit;
    end;

    if (Length(trim(ed_cod_seg_crv.Text)) <> 11) then
    begin
      ShowAtencao('Código de seguraça deve ter 11 caracteres');
      if ed_cod_seg_crv.CanFocus then
        ed_cod_seg_crv.SetFocus;
      Exit;
    end;

    try
      StrToInt64(ed_cod_seg_crv.Text);
    except
      ShowAtencao('Código de seguraça do CRV informado inválido');
      if ed_cod_seg_crv.CanFocus then
        ed_cod_seg_crv.SetFocus;
      Exit;
    end;
  end;

  ModalResult := IDOK;
end;

end.
