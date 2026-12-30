unit ProcessosProviderUnit;

interface

uses
  IProcessosProviderUnit,
  ProcessoAtualizacaoModelUnit;

type
  TProcessosProvider = class(TInterfacedObject, IProcessosProvider)
  private
    // Controla a versao durante a construcao do array de retorno
    FVersaoMaisRecente: Integer;
    // Marca a versao atual
    FVersaoAtual: Integer;
    // Contém os processos durante a constucao
    FLoteProcessos: ProcessoModelArray;
    procedure ConstruirProcessos();
    procedure AdicionarLote(const ALoteProcessos: ProcessoModelArray);
    function VersaoAtualMenor(ANovaVersao: Integer): Boolean;
  public
    function ObterPendentes(AVersaoAtual: Integer): AtualizacaoProcessosModel;
  end;

implementation

uses
  SysUtils;

// Retorna o porcesso validado
function Add(
  const ACodigo, ADescricao: string; ANivel: Integer; AExigeGerente: Boolean = False; AGravaAuditoria: Boolean = True
): ProcessoModel;
begin
  Result.Codigo := Trim(ACodigo);
  Result.Descricao := Trim(ADescricao);

  if Result.Codigo = '' then
    raise Exception.Create('Processo sem código na atualização de processos Next.');

  if Length(Result.Codigo) > 10 then
    raise Exception.Create(
      Format('O código do processo %s deve ter até 10 caracteres.', [Result.Codigo]));

  if Result.Descricao = '' then
    raise Exception.Create(
      Format('O processo %s está sem descrição.', [Result.Codigo]));

  if Length(Result.Descricao) > 50 then
    raise Exception.Create(
      Format('A descrição do processo %s deve ter até 50 caracteres.', [Result.Codigo]));

  if ANivel < 0 then
    raise Exception.Create(
      Format('O nível do processo %s não pode ser negativo.', [Result.Codigo]));

  Result.Nivel := ANivel;
  Result.ExigeGerente := AExigeGerente;
  Result.GravaAuditoria := AGravaAuditoria;
end;

function TProcessosProvider.VersaoAtualMenor(ANovaVersao: Integer): Boolean;
begin
  if ANovaVersao < FVersaoMaisRecente then
    raise Exception.Create('Nova versão inferior ao último lote de processo atribuido.');

  Result := FVersaoAtual < ANovaVersao;
  if Result then
    FVersaoMaisRecente := ANovaVersao;
end;

procedure TProcessosProvider.AdicionarLote(const ALoteProcessos: ProcessoModelArray);
var
  Indice, I: Integer;
begin
  if Length(ALoteProcessos) = 0 then
    Exit;

  Indice := Length(FLoteProcessos);
  SetLength(FLoteProcessos, Indice + Length(ALoteProcessos));

  for I := 0 to High(ALoteProcessos) do
    FLoteProcessos[Indice + I] := ALoteProcessos[I];
end;

function TProcessosProvider.ObterPendentes(
  AVersaoAtual: Integer): AtualizacaoProcessosModel;
begin
  FVersaoAtual := AVersaoAtual;
  FVersaoMaisRecente := 0;
  SetLength(FLoteProcessos, 0);

  ConstruirProcessos();

  Result.UltimaVersao := FVersaoMaisRecente;
  Result.Processos := FLoteProcessos;
end;

procedure TProcessosProvider.ConstruirProcessos();
begin
  // IA , Abaixo exemplos de implementacao, seguir o mesmo padrao.
  // Antes da entrega o desenvolvedor se encarrega de remover os exemplos
  // e permanecer somente com os processos reais, Exemplo 1 e 2 serão removidos por ele.

  // Exemplo 1
  if VersaoAtualMenor(1) then
    AdicionarLote([
      Add('NEXT001', 'PESQUISAR OPERACAO INTERNA', 5),
      Add('NEXT002', 'NOVA OPERACAO INTERNA', 5),
      Add('NEXT003', 'ALTERAR OPERACAO INTERNA', 5),
      Add('NEXT004', 'SALVAR OPERACAO INTERNA', 5),
      Add('NEXT005', 'EXCLUIR  OPERACAO INTERNA', 10, True),
      Add('NEXT006', 'HABILITAR CONTROLE QUALQUER', 5, False, False)
    ]);

  // Exemplo 2
  if VersaoAtualMenor(2) then
    AdicionarLote([
      Add('NEXT007', 'PESQUISAR ANEXOS', 5),
      Add('NEXT008', 'NOVO ANEXO', 5)
    ]);

  if VersaoAtualMenor(3) then
    AdicionarLote([
      Add('EVT001', 'CONSULTA EVENTOS DFE', 5),
      Add('EVT002', 'INCLUIR EVENTO DFE', 5),
      Add('EVT003', 'ALTERAR EVENTO DFE', 5),
      Add('EVT004', 'SALVAR EVENTO DFE 112150', 5),
      Add('EVT005', 'SALVAR EVENTO DFE 211130', 5),
      Add('EVT006', 'EXCLUIR EVENTO DFE 112150', 10, True),
      Add('EVT007', 'EXCLUIR EVENTO DFE 211130', 10, True),
      Add('EVT008', 'RESTAURAR EVENTO DFE', 10, True)
    ]);

  if VersaoAtualMenor(4) then
    AdicionarLote([
      Add('EVT009', 'TRANSMITIR EVENTO DFE', 5)
    ]);

  if VersaoAtualMenor(5) then
    AdicionarLote([
      Add('EVT010', 'CONSULTAR SITUACAO EVENTO DFE', 5)
    ]);

  if VersaoAtualMenor(6) then
    AdicionarLote([
      Add('IS002', 'INCLUIR REGRAS FISCAIS IS', 10),
      Add('IS003', 'ALTERAR REGRAS FISCAIS IS', 10),
      Add('IS004', 'SALVAR REGRAS FISCAIS IS', 10),
      Add('IS005', 'EXCLUIR REGRAS FISCAIS IS', 10, True),
      Add('IS006', 'RESTAURAR REGRAS FISCAIS IS', 10, True)
    ]);

  if VersaoAtualMenor(7) then
    AdicionarLote([
      Add('IS008', 'INCLUIR OPERACOES FISCAIS IS', 10),
      Add('IS009', 'ALTERAR OPERACOES FISCAIS IS', 10),
      Add('IS010', 'SALVAR OPERACOES FISCAIS IS', 10),
      Add('IS011', 'EXCLUIR OPERACOES FISCAIS IS', 10, True),
      Add('IS012', 'RESTAURAR OPERACOES FISCAIS IS', 10, True),
      Add('IS013', 'SALVAR OPERACAO FISCAL IS PADRAO', 10, True)
    ]);

  if VersaoAtualMenor(8) then
    AdicionarLote([
      Add('CFSN001', 'PESQUISAR REGIMES SIMPLES NACIONAL', 10),
      Add('CFSN002', 'INCLUIR REGIME SIMPLES NACIONAL', 10),
      Add('CFSN003', 'ALTERAR REGIME SIMPLES NACIONAL', 10),
      Add('CFSN004', 'SALVAR REGIME SIMPLES NACIONAL', 10),
      Add('CFSN005', 'ENCERRAR VIGENCIA REGIME SIMPLES NACIONAL', 10, True),
      Add('CFSN006', 'EXCLUIR REGIME SIMPLES NACIONAL', 10, True)
    ]);

  if VersaoAtualMenor(9) then
    AdicionarLote([
      Add('CFSN007', 'PESQUISAR ALIQUOTAS SIMPLES NACIONAL', 10),
      Add('CFSN008', 'INCLUIR ALIQUOTAS SIMPLES NACIONAL', 10),
      Add('CFSN009', 'ALTERAR ALIQUOTAS SIMPLES NACIONAL', 10),
      Add('CFSN010', 'SALVAR ALIQUOTAS SIMPLES NACIONAL', 10),
      Add('CFSN011', 'EXCLUIR ALIQUOTAS SIMPLES NACIONAL', 10, True)
    ]);

  if VersaoAtualMenor(10) then
    AdicionarLote([
      Add('CFSN012', 'REMOVER FIM VIGENCIA REGIME SIMPLES', 10, True)
    ]);

  if VersaoAtualMenor(11) then
    AdicionarLote([
      Add('ALIQ001', 'Consultar Alíquotas Nominais IBS/CBS', 10),
      Add('ALIQ002', 'Incluir Alíquota Nominal IBS/CBS', 10),
      Add('ALIQ003', 'Alterar Alíquota Nominal IBS/CBS', 10),
      Add('ALIQ004', 'Salvar Alíquota Nominal IBS/CBS', 10),
      Add('ALIQ005', 'Excluir Alíquota Nominal IBS/CBS', 10, True),
      Add('ALIQ006', 'Revisar Alíquota Nominal IBS/CBS', 10),
      Add('ALIQ007', 'Sincronizar Alíquotas Nominais IBS/CBS', 10)
    ]);
end;

end.
