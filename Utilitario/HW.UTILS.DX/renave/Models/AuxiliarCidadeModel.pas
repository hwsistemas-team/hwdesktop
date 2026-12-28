unit AuxiliarCidadeModel;

interface

uses
  System.Classes,
  REST.Json.Types;

type

  TAuxiliarCidadeModel = class
  private
    Fcidade: string;
    Fuf: string;
    Fibge: Integer;
  published
    property cidade: string read Fcidade write Fcidade;
    property uf: string read Fuf write Fuf;
    property ibge: Integer read Fibge write Fibge;
  end;

implementation

end.
