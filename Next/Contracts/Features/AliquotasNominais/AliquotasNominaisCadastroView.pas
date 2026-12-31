unit AliquotasNominaisCadastroView;

interface

uses
  CadastroEditorView, AliquotaNominalEtdUnit;

type
  IAliquotasNominaisCadastroView = interface(ICadastroEditorView)
    ['{C8D5B3F1-62A4-4E0B-9C77-1B5E3A8F2D94}']
    // A view guarda uma cópia; a entidade recebida continua pertencendo ao chamador.
    // False quando as opções do registro (UF ou município) não puderam ser carregadas.
    function CarregarRascunho(const AEntidade: AliquotaNominalEtd): Boolean;
  end;

implementation

end.
