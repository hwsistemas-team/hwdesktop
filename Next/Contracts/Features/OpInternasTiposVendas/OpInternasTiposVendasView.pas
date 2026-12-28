unit OpInternasTiposVendasView;

interface

uses
  CadastroEditorView;

type
  TModoVinculoOpInternaTipoVenda = (
    mvTiposVendasParaOpInterna,
    mvOpInternasParaTipoVenda
  );

  TVinculoOpInternaTipoVendaItem = record
    OperacaoInternaId: string;
    OperacaoInternaSeqId: Integer;
    CodTpVenda: Integer;
    TipoTpVenda: string;
    DescricaoItem: string;
    RotuloExibicao: string;
    Marcado: Boolean;
  end;

  TVinculoOpInternaTipoVendaItems = TArray<TVinculoOpInternaTipoVendaItem>;

  IOpInternasTiposVendasView = interface(ICadastroEditorView)
    ['{3F8A2C51-9D4E-4B76-A1E2-8C5F0B3D9E61}']
    procedure ExibirDados(const ATituloOrigem, ADescricaoOrigem, ATituloLista: string;
      const AItens: TVinculoOpInternaTipoVendaItems);
  end;

  IOpInternasTiposVendasLauncher = interface
    ['{4A9C1E73-2F58-4D1B-8C6E-5A3D7F9B2E14}']
    procedure AbrirPorOperacaoInterna(const AOperacaoInternaId: string);
    procedure AbrirPorTipoVenda(ACodTipoVenda: Integer; const ATipoVenda: string);
  end;

implementation

end.
