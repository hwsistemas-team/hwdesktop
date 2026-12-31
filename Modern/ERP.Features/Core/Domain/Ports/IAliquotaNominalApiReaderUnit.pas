unit IAliquotaNominalApiReaderUnit;

interface

uses
  AliquotaNominalEtdUnit;

type
  IAliquotaNominalApiReader = interface
    ['{D9A4C1E6-7B3F-4E8A-9C2D-5F1B8E4A6D30}']
    procedure Configurar(const ABaseUrl, AToken, ADatabase: string);
    function ObterAliquotasNominais(
      const AUltimoRelogioLogico: SmallInt
    ): AliquotaNominalEtdList;
  end;

implementation

end.
