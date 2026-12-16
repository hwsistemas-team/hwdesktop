unit RegimeSimplesEtdUnit;

interface

uses
  Contnrs,
  TipoComunsUnit,
  DateAndTimeNullableUnit,
  RegimeSimplesTypesUnit;

type
  RegimeSimplesEtd = class
  private
    FId: string;
    FCodEmpresa: Integer;
    FInicioVigencia: TDate;
    FFimVigencia: DateNullable;
    FRegime: RegimeApuracaoSimples;
    FTpRegimeIbsCbs: TipoRegimeIbsCbsSimples;
    FDataCadastro: TDateTime;
    FDataAlteracao: TDateTime;
  public
    constructor Create(); overload;
    constructor Create(
      const AId: string;
      ACodEmpresa: Integer;
      AInicioVigencia: TDate;
      const AFimVigencia: DateNullable;
      ARegime: RegimeApuracaoSimples;
      ADataCadastro: TDateTime;
      ADataAlteracao: TDateTime
    ); overload;

    property Id: string read FId;
    property CodEmpresa: Integer read FCodEmpresa write FCodEmpresa;
    property InicioVigencia: TDate read FInicioVigencia write FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia write FFimVigencia;
    property Regime: RegimeApuracaoSimples read FRegime write FRegime;
    property TpRegimeIbsCbs: TipoRegimeIbsCbsSimples read FTpRegimeIbsCbs write FTpRegimeIbsCbs;
    property DataCadastro: TDateTime read FDataCadastro;
    property DataAlteracao: TDateTime read FDataAlteracao;
  end;

  RegimeSimplesEtdList = class(TObjectList);

implementation

{ RegimeSimplesEtd }

constructor RegimeSimplesEtd.Create;
begin
  FId := '';
  FCodEmpresa := 0;
  FInicioVigencia := 0;
  FFimVigencia := DateNullable.NullInstance();
  FRegime := rasNaoDefinido;
  FTpRegimeIbsCbs := trisNaoInformado;
  FDataCadastro := 0;
  FDataAlteracao := 0;
end;

constructor RegimeSimplesEtd.Create(
  const AId: string;
  ACodEmpresa: Integer;
  AInicioVigencia: TDate;
  const AFimVigencia: DateNullable;
  ARegime: RegimeApuracaoSimples;
  ADataCadastro: TDateTime;
  ADataAlteracao: TDateTime
);
begin
  FId := AId;
  FCodEmpresa := ACodEmpresa;
  FInicioVigencia := AInicioVigencia;
  FFimVigencia := AFimVigencia;
  FRegime := ARegime;
  FTpRegimeIbsCbs := trisNaoInformado;
  FDataCadastro := ADataCadastro;
  FDataAlteracao := ADataAlteracao;
end;

end.
