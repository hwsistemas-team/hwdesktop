unit AtividadesSimplesSelecoesBuilder;

interface

uses
  AtividadeSimplesSelecaoOption, AtividadeSimplesServiceUnit,
  ObterRegraFiscalIbsCbsPorIdUseCaseUnit;

// A data de referencia e elevada ao inicio do catalogo (DA-05b); o modo
// "todas" ignora a disponibilidade e monta a lista inteira do catalogo.
function CriarCarregadorAtividadesSimples(
  const AAtividades: IAtividadeSimplesService;
  const AObterRegra: ObterRegraFiscalIbsCbsPorIdUseCase):
  TCarregarAtividadeSimplesSelecao;

implementation

uses
  System.SysUtils,
  IntegerNullableUnit,
  StringNullableUnit,
  AtividadeSimplesDomainUnit,
  RegraFiscalIbsCbsEtdUnit,
  CatalogoAtividadeSimplesInvalidoUnit,
  SituacaoSimplesDocumentoTypesUnit;

function DataReferenciaSn(const ADataReferencia: TDate): TDate;
begin
  Result := Trunc(ADataReferencia);
  if Result < InicioTributacaoSnRtc then
    Result := InicioTributacaoSnRtc;
end;

function CClassTribDaRegra(
  const AObterRegra: ObterRegraFiscalIbsCbsPorIdUseCase;
  const ARegraFiscalId: string): StringNullable;
var
  Regra: RegraFiscalIbsCbsEtd;
begin
  Result := StringNullable.NullInstance;
  if (AObterRegra = nil) or (Trim(ARegraFiscalId) = '') then
    Exit;

  Regra := nil;
  try
    Regra := AObterRegra.Executar(ARegraFiscalId);
    if (Regra <> nil) and (Trim(Regra.CClassTrib) <> '') then
      Result := StringNullable.Create(Regra.CClassTrib);
  finally
    Regra.Free;
  end;
end;

function AdmitidaNoDocumento(const AAtividade: AtividadeSimplesDomain;
  ATpDoc: Integer): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to High(AAtividade.TpDocsAdmissiveis) do
    if AAtividade.TpDocsAdmissiveis[I] = ATpDoc then
      Exit(True);
end;

function CriarCarregadorAtividadesSimples(
  const AAtividades: IAtividadeSimplesService;
  const AObterRegra: ObterRegraFiscalIbsCbsPorIdUseCase):
  TCarregarAtividadeSimplesSelecao;
begin
  Result :=
    function(const ADataReferencia: TDate; const ARegraFiscalId: string;
      ATodas: Boolean; out AOpcoes: TAtividadeSimplesSelecaoOptions;
      out ADataUsada: TDate): string
    var
      Atividades: AtividadeSimplesDomainArray;
      Atividade: AtividadeSimplesDomain;
      Opcao: TAtividadeSimplesSelecaoOption;
      CClassTrib: StringNullable;
      I: Integer;
    begin
      SetLength(AOpcoes, 0);
      Result := '';
      ADataUsada := DataReferenciaSn(ADataReferencia);

      try
        CClassTrib := CClassTribDaRegra(AObterRegra, ARegraFiscalId);
        Atividades := AAtividades.Listar(ADataUsada,
          IntegerNullable.NullInstance, CClassTrib);

        for I := 0 to High(Atividades) do
        begin
          Atividade := Atividades[I];
          if (not ATodas) and
            ((not Atividade.Disponivel) or
             ((not AdmitidaNoDocumento(Atividade, 55)) and
              (not AdmitidaNoDocumento(Atividade, 65)))) then
            Continue;

          Opcao.Codigo := Atividade.Codigo.ToText('');
          Opcao.Ordem := Atividade.Ordem;
          Opcao.Descricao := Atividade.Descricao;
          Opcao.Texto := Format('%s - %s',
            [Opcao.Codigo, Opcao.Descricao]);
          SetLength(AOpcoes, Length(AOpcoes) + 1);
          AOpcoes[High(AOpcoes)] := Opcao;
        end;
      except
        on E: ECatalogoAtividadeSimplesInvalido do
        begin
          SetLength(AOpcoes, 0);
          Result := E.Message;
        end;
      end;
    end;
end;

end.
