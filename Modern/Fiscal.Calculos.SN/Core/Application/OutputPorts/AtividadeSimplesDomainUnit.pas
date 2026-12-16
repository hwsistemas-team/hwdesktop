unit AtividadeSimplesDomainUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/atividadesimples/dto/AtividadeSimplesDomain.java
// Diferencas aprovadas (D13): o filtro de anexos nao e portado e os campos
// anexosFaltantes e modoFatorR nao existem.

interface

uses
  StringNullableUnit,
  BooleanNullableUnit,
  TipoComunsUnit;

type
  AtividadeSimplesDomain = record
  private
    FCodigo: StringNullable;
    FOrdem: Integer;
    FDescricao: string;
    FAnexoSemFatorR: StringNullable;
    FAnexoComFatorR: StringNullable;
    FSujeitaFatorR: Boolean;
    FRotuloAnexo: string;
    FRotuloCurtoAnexo: string;
    FDisponivel: Boolean;
    FTpDocsAdmissiveis: TArrayInteger;
    FAdmissivelNoDocumento: BooleanNullable;
    FCompativelComClassTrib: BooleanNullable;
  public
    class function Create(const ACodigo: StringNullable; AOrdem: Integer;
      const ADescricao: string;
      const AAnexoSemFatorR, AAnexoComFatorR: StringNullable;
      ASujeitaFatorR: Boolean; const ARotuloAnexo, ARotuloCurtoAnexo: string;
      ADisponivel: Boolean; const ATpDocsAdmissiveis: TArrayInteger;
      const AAdmissivelNoDocumento,
      ACompativelComClassTrib: BooleanNullable): AtividadeSimplesDomain; static;
    // Java: codigo
    property Codigo: StringNullable read FCodigo;
    property Ordem: Integer read FOrdem;
    property Descricao: string read FDescricao;
    // Java: anexoSemFatorR
    property AnexoSemFatorR: StringNullable read FAnexoSemFatorR;
    // Java: anexoComFatorR
    property AnexoComFatorR: StringNullable read FAnexoComFatorR;
    property SujeitaFatorR: Boolean read FSujeitaFatorR;
    property RotuloAnexo: string read FRotuloAnexo;
    property RotuloCurtoAnexo: string read FRotuloCurtoAnexo;
    property Disponivel: Boolean read FDisponivel;
    // Sempre presente; lista vazia significa nenhum documento admissivel.
    property TpDocsAdmissiveis: TArrayInteger read FTpDocsAdmissiveis;
    property AdmissivelNoDocumento: BooleanNullable
      read FAdmissivelNoDocumento;
    property CompativelComClassTrib: BooleanNullable
      read FCompativelComClassTrib;
  end;

  AtividadeSimplesDomainArray = array of AtividadeSimplesDomain;

implementation

class function AtividadeSimplesDomain.Create(const ACodigo: StringNullable;
  AOrdem: Integer; const ADescricao: string;
  const AAnexoSemFatorR, AAnexoComFatorR: StringNullable;
  ASujeitaFatorR: Boolean; const ARotuloAnexo, ARotuloCurtoAnexo: string;
  ADisponivel: Boolean; const ATpDocsAdmissiveis: TArrayInteger;
  const AAdmissivelNoDocumento,
  ACompativelComClassTrib: BooleanNullable): AtividadeSimplesDomain;
begin
  Result.FCodigo := ACodigo;
  Result.FOrdem := AOrdem;
  Result.FDescricao := ADescricao;
  Result.FAnexoSemFatorR := AAnexoSemFatorR;
  Result.FAnexoComFatorR := AAnexoComFatorR;
  Result.FSujeitaFatorR := ASujeitaFatorR;
  Result.FRotuloAnexo := ARotuloAnexo;
  Result.FRotuloCurtoAnexo := ARotuloCurtoAnexo;
  Result.FDisponivel := ADisponivel;
  Result.FTpDocsAdmissiveis := ATpDocsAdmissiveis;
  Result.FAdmissivelNoDocumento := AAdmissivelNoDocumento;
  Result.FCompativelComClassTrib := ACompativelComClassTrib;
end;

end.
