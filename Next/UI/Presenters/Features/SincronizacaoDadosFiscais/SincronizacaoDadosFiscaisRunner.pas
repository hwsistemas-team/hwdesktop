unit SincronizacaoDadosFiscaisRunner;

interface

uses
  SincronizacaoDadosFiscaisContracts;

type
  TSincronizacaoDadosFiscaisRunner = class(TInterfacedObject, ISincronizacaoDadosFiscaisRunner)
  private
    FFactory: ISincronizacaoDadosFiscaisFactory;
    FUi: ISincronizacaoDadosFiscaisUi;
  public
    constructor Create(
      const AFactory: ISincronizacaoDadosFiscaisFactory;
      const AUi: ISincronizacaoDadosFiscaisUi);
    procedure Executar(ASilenciarSemAtualizacao: Boolean);
  end;

implementation

uses
  System.SysUtils, System.StrUtils,
  IProgressObserverUnit,
  AtualizacaoCalculadoraModelUnit,
  ObterArquivosFiscaisModificadosUseCaseUnit;

constructor TSincronizacaoDadosFiscaisRunner.Create(
  const AFactory: ISincronizacaoDadosFiscaisFactory;
  const AUi: ISincronizacaoDadosFiscaisUi);
begin
  inherited Create;
  FFactory := AFactory;
  FUi := AUi;
end;

procedure TSincronizacaoDadosFiscaisRunner.Executar(
  ASilenciarSemAtualizacao: Boolean);
var
  Observer: IProgressObserver;
  FiscalDist: TArquivosDownload;
  VerAtualizacao: AtualizacaoCalculadoraModel;
  ExisteAtualizacao: Boolean;
  Resumo: string;
  Mensagem: string;
begin
  Observer := nil;
  try
    Observer := FUi.CreateVerificacaoObserver('Verificando atualização');

    FiscalDist := FFactory.CreateObterArquivosFiscaisModificadosUseCase.Executar;
    VerAtualizacao := FFactory.CreateObterAtualizacaoCalculadoraUseCase(Observer).Executar;

    Observer := nil;

    Resumo := '';
    ExisteAtualizacao := (Length(FiscalDist) > 0) or
      (VerAtualizacao.Estado = enNovaVersaoDisponivel);

    case VerAtualizacao.Estado of
      enNovaVersaoERP:
        FUi.MostrarAviso(
          Format(
            'Existe uma versão nova da base de dados da calculadora RTC que requer atualização do ' +
            'Sistema. ' + sLineBreak +
            'Atualize seu sistema quando possível para se manter em conformidade fiscal.' + sLineBreak + sLineBreak +
            'Versão da base de dados instalada: %s' + sLineBreak +
            'Versão da base de dados mais recente: %s' + sLineBreak,
            [VerAtualizacao.VersaoLocal, VerAtualizacao.VersaoRemoto]
          )
        );

      enVersaoCompativel:
        Resumo := Resumo + IfThen(Resumo <> '', sLineBreak) +
          Format('Banco de dados da calculadora RTC já atualizado: %s',
            [VerAtualizacao.VersaoRemoto]);

      enNovaVersaoDisponivel:
        Resumo := Resumo + IfThen(Resumo <> '', sLineBreak) +
          Format('Dados da calculadora RTC local: %s', [VerAtualizacao.VersaoLocal]) + sLineBreak +
          Format('Dados da calculadora RTC remoto: %s', [VerAtualizacao.VersaoRemoto]);
    end;

    if Length(FiscalDist) > 0 then
      Resumo := Resumo + IfThen(Resumo <> '', sLineBreak) +
        Format('Outros Arquivos fiscais: %d ', [Length(FiscalDist)]);

    if ExisteAtualizacao then
    begin
      Mensagem := 'Novas atualizações fiscais ' + sLineBreak + sLineBreak + Resumo +
        sLineBreak + sLineBreak + 'Deseja atualizar agora?';
      if not FUi.ConfirmarAtualizacao(Mensagem) then
        Exit;

      FUi.ExecutarModalAtualizacao(FFactory, FiscalDist, VerAtualizacao);
    end
    else if not ASilenciarSemAtualizacao then
    begin
      Mensagem := 'Sem novas atualizações fiscais' +
        IfThen(Resumo <> '', sLineBreak + sLineBreak + Resumo);
      FUi.MostrarAviso(Mensagem);
    end;
  finally
    Observer := nil;
  end;
end;

end.