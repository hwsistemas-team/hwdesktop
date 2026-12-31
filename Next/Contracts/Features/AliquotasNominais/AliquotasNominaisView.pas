unit AliquotasNominaisView;

interface

uses
  ConsultaBaseView;

type
  IAliquotasNominaisView = interface(IConsultaBaseView)
    ['{4A0E7C2B-9D13-4F68-A5B1-7C2E9F40D8A6}']
    function AbrirInclusao: Boolean;
    function AbrirEdicao(const AId, ATitulo: string): Boolean;
  end;

implementation

end.
