unit IAliquotaNominalRepositoryUnit;

interface

uses
  BaseRepositoryUnit,
  IntegerNullableUnit,
  DateAndTimeNullableUnit,
  TipoTributoEnumUnit,
  AliquotaNominalTypesUnit,
  AliquotaNominalEtdUnit;

type
  IAliquotaNominalRepository = class(BaseRepository)
  public
    function ObterPorId(const AId: string): AliquotaNominalEtd; virtual; abstract;
    function ListarAtivasPorEscopo(
      AOrigem: OrigemAliquotaNominalEnum;
      ATipoTributo: TipoTributoEnum;
      ATipoAliquota: TipoAliquotaNominalEnum;
      const ACodigoUfIbge, ACodigoMunIbge: IntegerNullable
    ): AliquotaNominalEtdList; virtual; abstract;
    function ListarVigentesParaCalculo(
      AData: TDateTime;
      ACodigoUfIbge, ACodigoMunIbge: Integer
    ): AliquotaNominalEtdList; virtual; abstract;
    function Inserir(const AEntidade: AliquotaNominalEtd): string; virtual; abstract;
    procedure Atualizar(const AEntidade: AliquotaNominalEtd); virtual; abstract;
    procedure Excluir(const AId: string); virtual; abstract;
    procedure AtualizarRevisao(
      const AId: string;
      ARevisaoPendente: Boolean;
      ARevisadoEm: TDateTime
    ); virtual; abstract;
    function SalvarDaApiSeMaisRecente(
      const AEntidade: AliquotaNominalEtd
    ): TResultadoSalvarAliquotaNominalApi; virtual; abstract;
    procedure MarcarRevisaoUsuariosAfetados(
      ATipoTributo: TipoTributoEnum;
      ATipoAliquota: TipoAliquotaNominalEnum;
      const ACodigoUfIbge, ACodigoMunIbge: IntegerNullable;
      AInicioVigencia: TDateTime;
      const AFimVigencia: DateTimeNullable
    ); virtual; abstract;
  end;

implementation

end.
