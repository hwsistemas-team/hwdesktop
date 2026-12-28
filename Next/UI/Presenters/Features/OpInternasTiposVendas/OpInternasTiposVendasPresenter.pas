unit OpInternasTiposVendasPresenter;

interface

uses
  AuthorizationService, PresenterAutorizacao, OpInternasTiposVendasView,
  ListarOpIntComTpVendasUseCaseUnit, ObterOperacaoInternaPorIdUseCaseUnit,
  ListarOperacoesInternasUseCaseUnit, ObterTiposVendasUseCaseUnit,
  ListarTiposVendasUseCaseUnit, VincularTiposVendasAOpInternaUseCaseUnit,
  VincularOpInternasATipoVendaUseCaseUnit;

type
  TOpInternasTiposVendasPresenter = class(TPresenterAutorizacao)
  private
    FView: IOpInternasTiposVendasView;
    FListarVinculos: ListarOpInternasComTpVendasUseCase;
    FObterOpInterna: ObterOperacaoInternaPorIdUseCase;
    FListarOpInternas: ListarOperacoesInternasUseCase;
    FObterTipoVenda: IObterTipoVendaPorIdUseCase;
    FListarTiposVendas: IListarTiposVendasPermitidasUseCase;
    FVincularTiposVendasAOpInterna: VincularTiposVendasAOpInternaUseCase;
    FVincularOpInternasATipoVenda: VincularOpInternasATipoVendaUseCase;
    FModo: TModoVinculoOpInternaTipoVenda;
    FOperacaoInternaId: string;
    FOperacaoInternaSeqId: Integer;
    FOperacaoInternaDescricao: string;
    FCodTpVenda: Integer;
    FTipoTpVenda: string;
    FTipoVendaDescricao: string;
    function SalvarTiposVendasParaOpInterna(const ASelecionados: TVinculoOpInternaTipoVendaItems): Boolean;
    function SalvarOpInternasParaTipoVenda(const ASelecionados: TVinculoOpInternaTipoVendaItems): Boolean;
  public
    constructor Create(
      const AView: IOpInternasTiposVendasView;
      const AAuthorization: IAuthorizationService;
      AListarVinculos: ListarOpInternasComTpVendasUseCase;
      AObterOpInterna: ObterOperacaoInternaPorIdUseCase;
      AListarOpInternas: ListarOperacoesInternasUseCase;
      const AObterTipoVenda: IObterTipoVendaPorIdUseCase;
      const AListarTiposVendas: IListarTiposVendasPermitidasUseCase;
      AVincularTiposVendasAOpInterna: VincularTiposVendasAOpInternaUseCase;
      AVincularOpInternasATipoVenda: VincularOpInternasATipoVendaUseCase);
    function CarregarPorOperacaoInterna(const AOperacaoInternaId: string): Boolean;
    function CarregarPorTipoVenda(ACodTipoVenda: Integer; const ATipoVenda: string): Boolean;
    function Salvar(const ASelecionados: TVinculoOpInternaTipoVendaItems): Boolean;
  end;

implementation

uses
  System.SysUtils, TipoComunsUnit, OperacaoInternaEtdUnit, TipoVendaEtdUnit,
  OpInternaComTpVendaEtdUnit, OpInternaTpVendaVinculoModelUnit,
  VincularTiposVendasAOpInternaInputUnit, VincularOpInternasATipoVendaInputUnit,
  CreateEntityUseCaseOutputUnit;

const
  ProcessoVincularTiposVendasAOpInterna = 'MOD026';
  ProcessoVincularOpInternasATipoVenda = 'MOD027';
  TabelaOpInternasTpVendas = 'OP_INTERNAS_TPVENDAS';

constructor TOpInternasTiposVendasPresenter.Create(
  const AView: IOpInternasTiposVendasView;
  const AAuthorization: IAuthorizationService;
  AListarVinculos: ListarOpInternasComTpVendasUseCase;
  AObterOpInterna: ObterOperacaoInternaPorIdUseCase;
  AListarOpInternas: ListarOperacoesInternasUseCase;
  const AObterTipoVenda: IObterTipoVendaPorIdUseCase;
  const AListarTiposVendas: IListarTiposVendasPermitidasUseCase;
  AVincularTiposVendasAOpInterna: VincularTiposVendasAOpInternaUseCase;
  AVincularOpInternasATipoVenda: VincularOpInternasATipoVendaUseCase);
begin
  inherited Create(AAuthorization, TabelaOpInternasTpVendas);
  if AView = nil then
    raise Exception.Create('A view de vínculos não foi informada.');
  if AListarVinculos = nil then
    raise Exception.Create('O caso de uso de listagem de vínculos não foi informado.');
  if AObterOpInterna = nil then
    raise Exception.Create('O caso de uso de obtenção de operação interna não foi informado.');
  if AListarOpInternas = nil then
    raise Exception.Create('O caso de uso de listagem de operações internas não foi informado.');
  if AObterTipoVenda = nil then
    raise Exception.Create('O caso de uso de obtenção de tipo de venda não foi informado.');
  if AListarTiposVendas = nil then
    raise Exception.Create('O caso de uso de listagem de tipos de venda não foi informado.');
  if AVincularTiposVendasAOpInterna = nil then
    raise Exception.Create('O caso de uso de vínculo de tipos de venda não foi informado.');
  if AVincularOpInternasATipoVenda = nil then
    raise Exception.Create('O caso de uso de vínculo de operações internas não foi informado.');

  FView := AView;
  FListarVinculos := AListarVinculos;
  FObterOpInterna := AObterOpInterna;
  FListarOpInternas := AListarOpInternas;
  FObterTipoVenda := AObterTipoVenda;
  FListarTiposVendas := AListarTiposVendas;
  FVincularTiposVendasAOpInterna := AVincularTiposVendasAOpInterna;
  FVincularOpInternasATipoVenda := AVincularOpInternasATipoVenda;
end;

function TOpInternasTiposVendasPresenter.CarregarPorOperacaoInterna(const AOperacaoInternaId: string): Boolean;
var
  OpId: string;
  Vinculos: OpInternasComTpVendasEtd;
  Op: OperacaoInternaEtd;
  OpOrigem: OperacaoInternaEtd;
  TiposPermitidos: TArrayString;
  TiposVendas: TipoVendaEtdList;
  Itens: TVinculoOpInternaTipoVendaItems;
  I, J: Integer;
  Tv: TipoVendaEtd;
  Vinculo: OpInternaComTpVendaEtd;
begin
  Result := False;
  OpId := Trim(AOperacaoInternaId);
  if OpId = '' then
  begin
    FView.ShowError('Operação interna não informada.');
    Exit;
  end;

  try
    Vinculos := FListarVinculos.Executar(OpId);
    try
      Op := nil;
      try
        OpOrigem := nil;
        if (Vinculos <> nil) and (Vinculos.Count > 0) then
          OpOrigem := OpInternaComTpVendaEtd(Vinculos[0]).OperacaoInterna;

        if OpOrigem = nil then
        begin
          Op := FObterOpInterna.Executar(OpId);
          OpOrigem := Op;
        end;

        if OpOrigem = nil then
        begin
          FView.ShowWarning('Operação Interna não encontrada.');
          Exit;
        end;

        FModo := mvTiposVendasParaOpInterna;
        FOperacaoInternaId := OpOrigem.Id;
        FOperacaoInternaSeqId := OpOrigem.SeqId;
        FOperacaoInternaDescricao := OpOrigem.Descricao;
        FCodTpVenda := 0;
        FTipoTpVenda := '';
        FTipoVendaDescricao := '';
      finally
        Op.Free;
      end;

      SetLength(TiposPermitidos, 2);
      TiposPermitidos[0] := 'REQ';
      TiposPermitidos[1] := 'OS';

      // TiposVendasRepository mantem cache proprio da lista: apenas leitura, sem liberar ou mutar.
      TiposVendas := FListarTiposVendas.Executar(TiposPermitidos);
      SetLength(Itens, 0);
      if TiposVendas <> nil then
      begin
        SetLength(Itens, TiposVendas.Count);
        for I := 0 to TiposVendas.Count - 1 do
        begin
          Tv := TipoVendaEtd(TiposVendas[I]);
          Itens[I] := Default(TVinculoOpInternaTipoVendaItem);
          Itens[I].CodTpVenda := Tv.Codigo;
          Itens[I].TipoTpVenda := Tv.Tipo;
          Itens[I].DescricaoItem := Tv.Descricao;
          Itens[I].RotuloExibicao := Format('[%s] - %s', [Tv.Tipo, Tv.Descricao]);
          if Vinculos <> nil then
            for J := 0 to Vinculos.Count - 1 do
            begin
              Vinculo := OpInternaComTpVendaEtd(Vinculos[J]);
              if (Vinculo.CodTpVenda = Tv.Codigo) and
                SameText(Trim(Vinculo.TipoTpVenda), Trim(Tv.Tipo)) then
              begin
                Itens[I].Marcado := True;
                Break;
              end;
            end;
        end;
      end;

      FView.ExibirDados('Operação Interna', FOperacaoInternaDescricao,
        'Selecione os Tipos de Venda', Itens);
      Result := True;
    finally
      Vinculos.Free;
    end;
  except
    on E: Exception do
      ResolverErro(E, FView, 'Não foi possível carregar os vínculos da operação interna.');
  end;
end;

function TOpInternasTiposVendasPresenter.CarregarPorTipoVenda(
  ACodTipoVenda: Integer; const ATipoVenda: string): Boolean;
var
  Tipo: string;
  Vinculos: OpInternasComTpVendasEtd;
  TvOrigem: TipoVendaEtd;
  Operacoes: OperacoesInternasEtd;
  Itens: TVinculoOpInternaTipoVendaItems;
  I, J: Integer;
  Op: OperacaoInternaEtd;
  Vinculo: OpInternaComTpVendaEtd;
begin
  Result := False;
  Tipo := Trim(ATipoVenda);
  if (ACodTipoVenda <= 0) or (Tipo = '') then
  begin
    FView.ShowError('Tipo de venda não informado.');
    Exit;
  end;

  try
    Vinculos := FListarVinculos.Executar(ACodTipoVenda, Tipo);
    try
      TvOrigem := nil;
      if (Vinculos <> nil) and (Vinculos.Count > 0) then
        TvOrigem := OpInternaComTpVendaEtd(Vinculos[0]).TipoVenda;

      if TvOrigem = nil then
        // TiposVendasRepository mantem cache proprio da entidade: nao liberar.
        TvOrigem := FObterTipoVenda.Executar(ACodTipoVenda, Tipo);

      if TvOrigem = nil then
      begin
        FView.ShowWarning('Tipo de Venda não encontrado.');
        Exit;
      end;

      FModo := mvOpInternasParaTipoVenda;
      FOperacaoInternaId := '';
      FOperacaoInternaSeqId := 0;
      FOperacaoInternaDescricao := '';
      FCodTpVenda := TvOrigem.Codigo;
      FTipoTpVenda := TvOrigem.Tipo;
      FTipoVendaDescricao := TvOrigem.Descricao;

      Operacoes := FListarOpInternas.Executar('');
      try
        SetLength(Itens, 0);
        if Operacoes <> nil then
        begin
          SetLength(Itens, Operacoes.Count);
          for I := 0 to Operacoes.Count - 1 do
          begin
            Op := OperacaoInternaEtd(Operacoes[I]);
            Itens[I] := Default(TVinculoOpInternaTipoVendaItem);
            Itens[I].OperacaoInternaId := Op.Id;
            Itens[I].OperacaoInternaSeqId := Op.SeqId;
            Itens[I].DescricaoItem := Op.Descricao;
            Itens[I].RotuloExibicao := Format('%d - %s', [Op.SeqId, Op.Descricao]);
            if Vinculos <> nil then
              for J := 0 to Vinculos.Count - 1 do
              begin
                Vinculo := OpInternaComTpVendaEtd(Vinculos[J]);
                if SameText(Trim(Vinculo.OperacaoInternaId), Trim(Op.Id)) then
                begin
                  Itens[I].Marcado := True;
                  Break;
                end;
              end;
          end;
        end;
      finally
        Operacoes.Free;
      end;

      FView.ExibirDados('Tipo de Venda', Format('[%s] - %s', [FTipoTpVenda, FTipoVendaDescricao]),
        'Selecione as Operações Internas', Itens);
      Result := True;
    finally
      Vinculos.Free;
    end;
  except
    on E: Exception do
      ResolverErro(E, FView, 'Não foi possível carregar os vínculos do tipo de venda.');
  end;
end;

function TOpInternasTiposVendasPresenter.Salvar(
  const ASelecionados: TVinculoOpInternaTipoVendaItems): Boolean;
begin
  if FModo = mvTiposVendasParaOpInterna then
    Result := SalvarTiposVendasParaOpInterna(ASelecionados)
  else
    Result := SalvarOpInternasParaTipoVenda(ASelecionados);
end;

function TOpInternasTiposVendasPresenter.SalvarTiposVendasParaOpInterna(
  const ASelecionados: TVinculoOpInternaTipoVendaItems): Boolean;
var
  ChaveNegocio: string;
  Vinculos: OpInternaTpVendaVinculoModelArray;
  SAudit: string;
  I: Integer;
  Resultado: CreateEntityUseCaseOutPut;
begin
  Result := False;
  if FOperacaoInternaSeqId > 0 then
    ChaveNegocio := IntToStr(FOperacaoInternaSeqId)
  else
    ChaveNegocio := FOperacaoInternaId;

  if not Autorizar(ProcessoVincularTiposVendasAOpInterna, aaAlterar,
    TabelaOpInternasTpVendas, ChaveNegocio) then
    Exit;

  SetLength(Vinculos, Length(ASelecionados));
  SAudit := FOperacaoInternaDescricao;
  for I := Low(ASelecionados) to High(ASelecionados) do
  begin
    Vinculos[I] := OpInternaTpVendaVinculoModel.Create(
      FOperacaoInternaId,
      ASelecionados[I].CodTpVenda,
      ASelecionados[I].TipoTpVenda,
      False
    );
    SAudit := SAudit + Format(', (%s %s)', [ASelecionados[I].TipoTpVenda, ASelecionados[I].DescricaoItem]);
  end;

  Resultado := nil;
  try
    try
      Resultado := FVincularTiposVendasAOpInterna.Executar(
        VincularTiposVendasAOpInternaInput.Create(FOperacaoInternaId, Vinculos));

      if not Resultado.Validation.IsValid then
      begin
        FView.ShowValidation(Resultado.Validation);
        Exit;
      end;

      AuditarSucesso(ProcessoVincularTiposVendasAOpInterna, aaAlterar,
        TabelaOpInternasTpVendas, ChaveNegocio, SAudit);
      Result := True;
    except
      on E: Exception do
        ResolverErro(E, FView, 'Não foi possível salvar os vínculos da operação interna.');
    end;
  finally
    Resultado.Free;
  end;
end;

function TOpInternasTiposVendasPresenter.SalvarOpInternasParaTipoVenda(
  const ASelecionados: TVinculoOpInternaTipoVendaItems): Boolean;
var
  ChaveNegocio: string;
  Vinculos: OpInternaTpVendaVinculoModelArray;
  SAudit: string;
  I: Integer;
  Resultado: CreateEntityUseCaseOutPut;
begin
  Result := False;
  ChaveNegocio := Format('%d-%s', [FCodTpVenda, Trim(FTipoTpVenda)]);

  if not Autorizar(ProcessoVincularOpInternasATipoVenda, aaAlterar,
    TabelaOpInternasTpVendas, ChaveNegocio) then
    Exit;

  SetLength(Vinculos, Length(ASelecionados));
  SAudit := FTipoTpVenda + FTipoVendaDescricao;
  for I := Low(ASelecionados) to High(ASelecionados) do
  begin
    Vinculos[I] := OpInternaTpVendaVinculoModel.Create(
      ASelecionados[I].OperacaoInternaId,
      FCodTpVenda,
      FTipoTpVenda,
      False
    );
    SAudit := SAudit + Format(', (%d %s)', [
      ASelecionados[I].OperacaoInternaSeqId, ASelecionados[I].DescricaoItem]);
  end;

  Resultado := nil;
  try
    try
      Resultado := FVincularOpInternasATipoVenda.Executar(
        VincularOpInternasATipoVendaInput.Create(FCodTpVenda, FTipoTpVenda, Vinculos));

      if not Resultado.Validation.IsValid then
      begin
        FView.ShowValidation(Resultado.Validation);
        Exit;
      end;

      AuditarSucesso(ProcessoVincularOpInternasATipoVenda, aaAlterar,
        TabelaOpInternasTpVendas, ChaveNegocio, SAudit);
      Result := True;
    except
      on E: Exception do
        ResolverErro(E, FView, 'Não foi possível salvar os vínculos do tipo de venda.');
    end;
  finally
    Resultado.Free;
  end;
end;

end.
