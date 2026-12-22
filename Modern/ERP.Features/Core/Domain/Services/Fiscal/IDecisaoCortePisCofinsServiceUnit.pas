unit IDecisaoCortePisCofinsServiceUnit;

interface

uses
  TipoComunsUnit,
  DecisaoCortePisCofinsTypesUnit;

type
  IDecisaoCortePisCofinsService = interface
    ['{5851DA6D-30AA-4BA6-9F10-E38C99F6D1D7}']
    function Decidir(
      const ADataFatoGerador: TDate;
      const ADataIndicio: TDate = 0
    ): TSituacaoCortePisCofins;
  end;

implementation

end.
