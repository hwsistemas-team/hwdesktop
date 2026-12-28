unit NextProgressObserverFactory;

interface

uses
  IProgressObserverUnit;

type
  TNextProgressObserverFactory = class
  public
    class function CreateSimple(const ATitle: string; ASilent: Boolean): IProgressObserver; static;
  end;

implementation

uses
  System.SysUtils,
  UIProgressObserverUnit, StatusProcessamentoSimplesForm;

type
  TSimpleFormProgressObserver = class(UIProgressObserver)
  private
    FTitle: string;
    FForm: TfrmStatusProcessamentoSimples;
    procedure MakeVisible;
    procedure MakeInvisible;
    procedure DoMessage(const AValue: string);
    procedure DoCounter(ACurrent, ATotal: Integer);
  public
    constructor Create(const ATitle: string; ASilent: Boolean);
    destructor Destroy; override;
  end;

class function TNextProgressObserverFactory.CreateSimple(
  const ATitle: string; ASilent: Boolean): IProgressObserver;
begin
  Result := TSimpleFormProgressObserver.Create(ATitle, ASilent);
end;

constructor TSimpleFormProgressObserver.Create(const ATitle: string; ASilent: Boolean);
begin
  FTitle := ATitle;
  if not ASilent then
  begin
    FForm := TfrmStatusProcessamentoSimples.Create(nil);
    FForm.Hide;
    FForm.Caption := ATitle;
    FForm.lbTitulo.Caption := ATitle;
  end
  else
    FForm := nil;

  inherited Create(
    DoMessage,
    DoMessage,
    DoMessage,
    nil,
    DoCounter,
    MakeVisible,
    MakeVisible,
    MakeInvisible
  );
end;

destructor TSimpleFormProgressObserver.Destroy;
begin
  FForm.Free;
  inherited;
end;

procedure TSimpleFormProgressObserver.DoCounter(ACurrent, ATotal: Integer);
begin
  if FForm = nil then
    Exit;

  FForm.Caption := Format('%s - %d de %d', [FTitle, ACurrent, ATotal]);
  FForm.lbTitulo.Caption := Format('%s - %d de %d', [FTitle, ACurrent, ATotal]);
  MakeVisible;
end;

procedure TSimpleFormProgressObserver.DoMessage(const AValue: string);
begin
  if FForm = nil then
    Exit;

  FForm.lbMensagem.Caption := AValue;
  MakeVisible;
end;

procedure TSimpleFormProgressObserver.MakeInvisible;
begin
  if FForm = nil then
    Exit;

  FForm.Hide;
end;

procedure TSimpleFormProgressObserver.MakeVisible;
begin
  if FForm = nil then
    Exit;

  if not FForm.Visible then
    FForm.Show;

  FForm.BringToFront;
  // Repinta o banner e o painel interno sem bombear a fila de mensagens do host.
  FForm.Update;
  FForm.pnFundo.Update;
end;

end.