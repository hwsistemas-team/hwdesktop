unit ExcluirRegimeSimplesUseCaseUnit;

interface

uses
  TipoComunsUnit,
  IDataBaseConnectionUnit,
  ISessionContextUnit,
  IRegimesSimplesRepositoryUnit,
  DateAndTimeNullableUnit,
  RegimeSimplesTypesUnit;

type
  IExcluirRegimeSimplesUseCase = interface
    ['{A5AC73B4-18B0-4086-98B3-5AAC00496AF2}']
    procedure Executar(const AId: string; AInicioVigencia: TDate;
      const AFimVigencia: DateNullable; ARegime: RegimeApuracaoSimples);
  end;

  ExcluirRegimeSimplesUseCase = class(TInterfacedObject, IExcluirRegimeSimplesUseCase)
  private
    FConnection: IDataBaseConnection;
    FSession: ISessionContext;
    FRegimesRepo: IRegimesSimplesRepository;
  public
    constructor Create(AConnection: IDataBaseConnection; ASession: ISessionContext;
      ARegimesRepo: IRegimesSimplesRepository);

    procedure Executar(const AId: string; AInicioVigencia: TDate;
      const AFimVigencia: DateNullable; ARegime: RegimeApuracaoSimples);
  end;

implementation

uses
  SysUtils,
  ITransactionUnit,
  EValidacaoNegocioUnit,
  RegimeSimplesEtdUnit,
  RegimeSimplesServiceUnit;

function MesmoFimVigencia(const AAtual, AAutorizado: DateNullable): Boolean;
begin
  if AAtual.HasValue <> AAutorizado.HasValue then
    Result := False
  else if not AAtual.HasValue then
    Result := True
  else
    Result := Trunc(AAtual.Value) = Trunc(AAutorizado.Value);
end;

{ ExcluirRegimeSimplesUseCase }

constructor ExcluirRegimeSimplesUseCase.Create(AConnection: IDataBaseConnection;
  ASession: ISessionContext; ARegimesRepo: IRegimesSimplesRepository);
begin
  FConnection := AConnection;
  FSession := ASession;
  FRegimesRepo := ARegimesRepo;
end;

procedure ExcluirRegimeSimplesUseCase.Executar(const AId: string; AInicioVigencia: TDate;
  const AFimVigencia: DateNullable; ARegime: RegimeApuracaoSimples);
var
  empresaId: Integer;
  empresaTexto: string;
  vigencias: RegimeSimplesEtdList;
  vigencia: RegimeSimplesEtd;
  posterior: RegimeSimplesEtd;
  existente: RegimeSimplesEtd;
  predecessor: RegimeSimplesEtd;
  indice: Integer;
  transacao: ITransaction;
begin
  empresaId := FSession.EmpresaId;
  empresaTexto := RegimeSimplesService.TextoEmpresa(empresaId, FSession.EmpresaNome);
  vigencias := nil;

  // Bloqueia as vigências da empresa antes de validar a ordem sequencial e excluir.
  transacao := FConnection.BeginTransaction();
  try
    try
      vigencias := FRegimesRepo.ListarPorEmpresaParaGravacao(empresaId);
      vigencia := nil;

      for indice := 0 to vigencias.Count - 1 do
        if RegimeSimplesEtd(vigencias[indice]).Id = AId then
        begin
          vigencia := RegimeSimplesEtd(vigencias[indice]);
          Break;
        end;

      if vigencia = nil then
        raise EValidacaoNegocio.Create('Empresa ' + empresaTexto + ': a vigência de regime não foi encontrada.');

      if (Trunc(vigencia.InicioVigencia) <> Trunc(AInicioVigencia)) or (vigencia.Regime <> ARegime) or
         not MesmoFimVigencia(vigencia.FimVigencia, AFimVigencia) then
        raise EValidacaoNegocio.Create('Empresa ' + empresaTexto + ': a vigência foi alterada desde a conferência. ' +
          'Consulte o cadastro novamente.');

      posterior := RegimeSimplesService.EncontrarVigenciaPosterior(vigencia, vigencias);

      if posterior <> nil then
        raise EValidacaoNegocio.Create('Empresa ' + empresaTexto + ': a vigência ' +
          RegimeSimplesService.DescreverPeriodo(vigencia.InicioVigencia, vigencia.FimVigencia) +
          ' não pode ser excluída porque existe uma vigência posterior (' +
          RegimeSimplesService.DescreverPeriodo(posterior.InicioVigencia, posterior.FimVigencia) +
          '). Exclua primeiro a vigência mais recente.');

      if not FRegimesRepo.Excluir(AId, empresaId, AInicioVigencia, AFimVigencia, ARegime) then
        raise EValidacaoNegocio.Create('Empresa ' + empresaTexto + ': a vigência de regime foi alterada ' +
          'por outra estação. Consulte o cadastro novamente.');

      if not vigencia.FimVigencia.HasValue then
      begin
        predecessor := nil;

        for indice := 0 to vigencias.Count - 1 do
        begin
          existente := RegimeSimplesEtd(vigencias[indice]);

          if (existente.Id <> vigencia.Id) and existente.FimVigencia.HasValue and
             (Trunc(existente.FimVigencia.Value) = Trunc(vigencia.InicioVigencia) - 1) then
            predecessor := existente;
        end;

        if predecessor <> nil then
          if not FRegimesRepo.LimparFim(predecessor.Id, empresaId) then
            raise EValidacaoNegocio.Create('Empresa ' + empresaTexto +
              ': a vigência anterior foi alterada por outra estação enquanto a exclusão era preparada. ' +
              'Consulte o cadastro novamente.');
      end;

      transacao.Commit();
    except
      transacao.Rollback();
      raise;
    end;
  finally
    vigencias.Free();
    transacao.FreeTransaction();
  end;
end;

end.
