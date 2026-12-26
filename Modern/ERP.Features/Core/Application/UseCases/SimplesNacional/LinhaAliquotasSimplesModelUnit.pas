unit LinhaAliquotasSimplesModelUnit;

interface

uses
  BooleanNullableUnit,
  AliquotasSimplesTypesUnit,
  AliquotasEfetivasSimplesEtdUnit;

type
  SituacaoLinhaAliquotasSimples = (slaAusente, slaEncontrada);

  LinhaAliquotasSimplesModel = class
  private
    FSituacao: SituacaoLinhaAliquotasSimples;
    FPeriodo: string;
    FFatorR: BooleanNullable;
    FAnexoI: ParAliquotasSimples;
    FAnexoII: ParAliquotasSimples;
    FAnexoIII: ParAliquotasSimples;
    FAnexoIIISemRedistribuicao: ParAliquotasSimples;
    FAnexoIV: ParAliquotasSimples;
    FAnexoIVSemRedistribuicao: ParAliquotasSimples;
    FAnexoV: ParAliquotasSimples;
    FAnexoVSemRedistribuicao: ParAliquotasSimples;
    constructor Create;
  public
    class function CriarAusente(const APeriodo: string): LinhaAliquotasSimplesModel; static;
    class function CriarEncontrada(
      const AAliquotas: AliquotasEfetivasSimplesEtd): LinhaAliquotasSimplesModel; static;

    property Situacao: SituacaoLinhaAliquotasSimples read FSituacao;
    property Periodo: string read FPeriodo;
    property FatorR: BooleanNullable read FFatorR;
    property AnexoI: ParAliquotasSimples read FAnexoI;
    property AnexoII: ParAliquotasSimples read FAnexoII;
    property AnexoIII: ParAliquotasSimples read FAnexoIII;
    property AnexoIIISemRedistribuicao: ParAliquotasSimples read FAnexoIIISemRedistribuicao;
    property AnexoIV: ParAliquotasSimples read FAnexoIV;
    property AnexoIVSemRedistribuicao: ParAliquotasSimples read FAnexoIVSemRedistribuicao;
    property AnexoV: ParAliquotasSimples read FAnexoV;
    property AnexoVSemRedistribuicao: ParAliquotasSimples read FAnexoVSemRedistribuicao;
  end;

implementation

procedure InicializarVazia(const AModel: LinhaAliquotasSimplesModel);
begin
  AModel.FFatorR := BooleanNullable.NullInstance();
  AModel.FAnexoI := ParAliquotasSimples.Vazio();
  AModel.FAnexoII := ParAliquotasSimples.Vazio();
  AModel.FAnexoIII := ParAliquotasSimples.Vazio();
  AModel.FAnexoIIISemRedistribuicao := ParAliquotasSimples.Vazio();
  AModel.FAnexoIV := ParAliquotasSimples.Vazio();
  AModel.FAnexoIVSemRedistribuicao := ParAliquotasSimples.Vazio();
  AModel.FAnexoV := ParAliquotasSimples.Vazio();
  AModel.FAnexoVSemRedistribuicao := ParAliquotasSimples.Vazio();
end;

{ LinhaAliquotasSimplesModel }

constructor LinhaAliquotasSimplesModel.Create;
begin
  InicializarVazia(Self);
end;

class function LinhaAliquotasSimplesModel.CriarAusente(
  const APeriodo: string): LinhaAliquotasSimplesModel;
begin
  Result := LinhaAliquotasSimplesModel.Create();
  Result.FSituacao := slaAusente;
  Result.FPeriodo := APeriodo;
end;

class function LinhaAliquotasSimplesModel.CriarEncontrada(
  const AAliquotas: AliquotasEfetivasSimplesEtd): LinhaAliquotasSimplesModel;
begin
  Result := LinhaAliquotasSimplesModel.Create();
  Result.FSituacao := slaEncontrada;
  Result.FPeriodo := AAliquotas.Periodo;
  Result.FFatorR := AAliquotas.FatorR;
  Result.FAnexoI := AAliquotas.AnexoI;
  Result.FAnexoII := AAliquotas.AnexoII;
  Result.FAnexoIII := AAliquotas.AnexoIII;
  Result.FAnexoIIISemRedistribuicao := AAliquotas.AnexoIIISemRedistribuicao;
  Result.FAnexoIV := AAliquotas.AnexoIV;
  Result.FAnexoIVSemRedistribuicao := AAliquotas.AnexoIVSemRedistribuicao;
  Result.FAnexoV := AAliquotas.AnexoV;
  Result.FAnexoVSemRedistribuicao := AAliquotas.AnexoVSemRedistribuicao;
end;

end.
