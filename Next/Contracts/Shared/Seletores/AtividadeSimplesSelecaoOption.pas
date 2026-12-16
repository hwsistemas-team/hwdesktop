unit AtividadeSimplesSelecaoOption;

interface

uses
  System.SysUtils;

type
  // Codigo oficial cAtivSN; Texto ja inclui o codigo e a descricao.
  TAtividadeSimplesSelecaoOption = record
    Codigo: string;
    Ordem: Integer;
    Texto: string;
    Descricao: string;
  end;

  TAtividadeSimplesSelecaoOptions =
    TArray<TAtividadeSimplesSelecaoOption>;

  // ADataUsada informa a data efetivamente consultada; o resultado string e a
  // mensagem para o rotulo (vazio quando a carga foi concluida).
  TCarregarAtividadeSimplesSelecao = reference to function(
    const ADataReferencia: TDate; const ARegraFiscalId: string;
    ATodas: Boolean; out AOpcoes: TAtividadeSimplesSelecaoOptions;
    out ADataUsada: TDate): string;

implementation

end.
