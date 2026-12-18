unit IAjustarRetencaoPisCofinsNFSeServiceUnit;

interface

uses
  NFSeEtdUnit;

type
  IAjustarRetencaoPisCofinsNFSeService = interface
    ['{5FD46455-B864-4F59-A7A8-9B0F9E341700}']
    function Executar(const ANFSe: NFSeEtd): Boolean;
  end;

implementation

end.
