unit UFrameGrupoTribSNIbsCbs;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, uEditHw, ExtCtrls, TributoDFeTribSNIbsCbsEtdUnit;

type
  TFrameGrupoTribSNIbsCbs = class(TFrame)
    pn1: TPanel;
    ckGIbsSN: TCheckBox;
    pnIbsSN: TPanel;
    lbPIbsSN: TLabel;
    edPIbsSN: TEditHw;
    lbVIbsSN: TLabel;
    edVIbsSN: TEditHw;
    pn2: TPanel;
    lbPCbsSN: TLabel;
    edPCbsSN: TEditHw;
    lbVCbsSN: TLabel;
    edVCbsSN: TEditHw;
    procedure ckGIbsSNClick(Sender: TObject);
  private
    FTributacaoId: string;
    FPreenchimentoLivre: Boolean;

    procedure VisualGrupoIbs();
  public
    procedure Setup(Input: TributoDFeTribSNIbsCbsEtd); overload;
    procedure Setup(PreenchimentoLivre: Boolean); overload;

    function GetTribSN(): TributoDFeTribSNIbsCbsEtd;
  end;

implementation

uses
  DoubleNullableUnit;

{$R *.dfm}

{ TFrameGrupoTribSNIbsCbs }

procedure TFrameGrupoTribSNIbsCbs.ckGIbsSNClick(Sender: TObject);
begin
  VisualGrupoIbs();
end;

function TFrameGrupoTribSNIbsCbs.GetTribSN: TributoDFeTribSNIbsCbsEtd;
begin
  Result := TributoDFeTribSNIbsCbsEtd.Create(
    FTributacaoId,
    DoubleNullable.Create(edPIbsSN.AsValue, not ckGIbsSN.Checked),
    DoubleNullable.Create(edVIbsSN.AsValue, not ckGIbsSN.Checked),
    edPCbsSN.AsValue,
    edVCbsSN.AsValue
  );
end;

procedure TFrameGrupoTribSNIbsCbs.Setup(Input: TributoDFeTribSNIbsCbsEtd);
begin
  if Input = nil then
  begin
    FTributacaoId := '';
    ckGIbsSN.Checked := False;
    edPIbsSN.Clear;
    edVIbsSN.Clear;
    edPCbsSN.Clear;
    edVCbsSN.Clear;
    Exit;
  end;

  FTributacaoId := Input.Id;
  ckGIbsSN.Checked := not Input.PIbsSN.IsNull;

  if Input.PIbsSN.IsNull then
  begin
    edPIbsSN.Clear;
    edVIbsSN.Clear;
  end
  else
  begin
    edPIbsSN.AsValue := Input.PIbsSN.Value;
    edVIbsSN.AsValue := Input.VIbsSN.Value;
  end;

  edPCbsSN.AsValue := Input.PCbsSN;
  edVCbsSN.AsValue := Input.VCbsSN;
end;

procedure TFrameGrupoTribSNIbsCbs.Setup(PreenchimentoLivre: Boolean);
begin
  FPreenchimentoLivre := PreenchimentoLivre;

  ckGIbsSN.Enabled := FPreenchimentoLivre;
  pn2.Enabled := FPreenchimentoLivre;

  if FPreenchimentoLivre then
  begin
    pn1.ParentFont := True;
    pn2.ParentFont := True;
  end
  else
  begin
    pn1.Font.Color := clGrayText;
    pn2.Font.Color := clGrayText;
  end;

  VisualGrupoIbs();
end;

procedure TFrameGrupoTribSNIbsCbs.VisualGrupoIbs;
begin
  pnIbsSN.Enabled := FPreenchimentoLivre and ckGIbsSN.Checked;
  if pnIbsSN.Enabled then
    pnIbsSN.ParentFont := True
  else
    pnIbsSN.Font.Color := clGrayText;
end;

end.
