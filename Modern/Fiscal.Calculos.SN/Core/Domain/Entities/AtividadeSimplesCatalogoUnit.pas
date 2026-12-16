unit AtividadeSimplesCatalogoUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/atividadesimples/entity/AtividadeSimplesNacional.java
// Projecao completa usada pelo catalogo; a entidade de calculo AtividadeSimplesNacional nao e alterada.

interface

uses
  DateAndTimeNullableUnit,
  StringNullableUnit;

type
  AtividadeSimplesCatalogo = record
  private
    FId: Integer;
    FCodigo: StringNullable;
    FOrdem: Integer;
    FDescricao: string;
    FAnexoSemFatorR: StringNullable;
    FAnexoComFatorR: StringNullable;
    FRotuloAnexo: string;
    FRotuloCurtoAnexo: string;
    FNaoTributavel: Boolean;
    FInicioVigencia: TDateTime;
    FFimVigencia: DateNullable;
  public
    class function Create(AId: Integer; const ACodigo: StringNullable;
      AOrdem: Integer; const ADescricao: string;
      const AAnexoSemFatorR, AAnexoComFatorR: StringNullable;
      const ARotuloAnexo, ARotuloCurtoAnexo: string;
      ANaoTributavel: Boolean; AInicioVigencia: TDateTime;
      const AFimVigencia: DateNullable): AtividadeSimplesCatalogo; static;
    property Id: Integer read FId;
    // Java: cAtivSN
    property Codigo: StringNullable read FCodigo;
    property Ordem: Integer read FOrdem;
    property Descricao: string read FDescricao;
    // Java: anexoSemFatorR
    property AnexoSemFatorR: StringNullable read FAnexoSemFatorR;
    // Java: anexoComFatorR
    property AnexoComFatorR: StringNullable read FAnexoComFatorR;
    // Java: rotulo
    property RotuloAnexo: string read FRotuloAnexo;
    // Java: rotuloCurto
    property RotuloCurtoAnexo: string read FRotuloCurtoAnexo;
    property NaoTributavel: Boolean read FNaoTributavel;
    property InicioVigencia: TDateTime read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  AtividadeSimplesCatalogoArray = array of AtividadeSimplesCatalogo;

implementation

class function AtividadeSimplesCatalogo.Create(AId: Integer;
  const ACodigo: StringNullable; AOrdem: Integer; const ADescricao: string;
  const AAnexoSemFatorR, AAnexoComFatorR: StringNullable;
  const ARotuloAnexo, ARotuloCurtoAnexo: string; ANaoTributavel: Boolean;
  AInicioVigencia: TDateTime;
  const AFimVigencia: DateNullable): AtividadeSimplesCatalogo;
begin
  Result.FId := AId;
  Result.FCodigo := ACodigo;
  Result.FOrdem := AOrdem;
  Result.FDescricao := ADescricao;
  Result.FAnexoSemFatorR := AAnexoSemFatorR;
  Result.FAnexoComFatorR := AAnexoComFatorR;
  Result.FRotuloAnexo := ARotuloAnexo;
  Result.FRotuloCurtoAnexo := ARotuloCurtoAnexo;
  Result.FNaoTributavel := ANaoTributavel;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

end.
