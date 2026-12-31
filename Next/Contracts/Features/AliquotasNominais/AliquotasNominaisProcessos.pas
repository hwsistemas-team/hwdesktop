unit AliquotasNominaisProcessos;

interface

const
  // Processos registrados no lote 11 da atualização de processos Next.
  ProcessoConsultarAliquotaNominal = 'ALIQ001';
  ProcessoIncluirAliquotaNominal = 'ALIQ002';
  ProcessoAlterarAliquotaNominal = 'ALIQ003';
  ProcessoSalvarAliquotaNominal = 'ALIQ004';
  ProcessoExcluirAliquotaNominal = 'ALIQ005';
  ProcessoRevisarAliquotaNominal = 'ALIQ006';
  ProcessoSincronizarAliquotaNominal = 'ALIQ007';

  AliquotaNominalApiNaoAlteravelMessage =
    'Esta alíquota é sincronizada pela API e não pode ser alterada. Apenas registros do usuário podem ser editados.';
  AliquotaNominalApiNaoExcluivelMessage =
    'Esta alíquota é sincronizada pela API e não pode ser excluída. Apenas registros do usuário podem ser excluídos.';
  AliquotaNominalApiNaoRevisavelMessage =
    'Esta alíquota é sincronizada pela API e não possui revisão. Apenas registros do usuário podem ser revisados.';
  AliquotaNominalIndisponivelMessage = 'Registro não se encontra mais disponível. Repita a pesquisa.';

implementation

end.
