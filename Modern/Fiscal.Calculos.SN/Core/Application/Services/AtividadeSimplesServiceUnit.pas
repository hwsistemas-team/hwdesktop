unit AtividadeSimplesServiceUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/atividadesimples/service/AtividadeSimplesService.java
// Diferencas aprovadas: o filtro de anexos nao e portado (D13); buscarPorCodigo
// nao normaliza codigo de um digito, mantendo a paridade com o Java (divergencia
// observada no R2).

interface

uses
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  StringNullableUnit,
  BooleanNullableUnit,
  TipoComunsUnit,
  AtividadeSimplesDomainUnit,
  IAtividadeSimplesRepositoryUnit,
  IClassificacaoTributariaSimplesRepositoryUnit;

type
  IAtividadeSimplesService = interface
    ['{B7E4D2A9-3C61-4F08-9B5A-1D8E6F2C0A47}']
    function Listar(AData: TDateTime; const ATpDoc: IntegerNullable;
      const ACClassTrib: StringNullable): AtividadeSimplesDomainArray;
    function BuscarPorCodigo(const ACodigo: string; AData: TDateTime;
      const ATpDoc: IntegerNullable; const ACClassTrib: StringNullable;
      out AAtividade: AtividadeSimplesDomain): Boolean;
  end;

  AtividadeSimplesService = class(TInterfacedObject, IAtividadeSimplesService)
  private
    FAtividadeRepository: IAtividadeSimplesRepository;
    FClassificacaoRepository: IClassificacaoTributariaSimplesRepository;
    function ValidarTpDoc(const ATpDoc: IntegerNullable): IntegerNullable;
    function ResolverVedadoNaoTributavel(const ACClassTrib: StringNullable;
      AData: TDateTime): BooleanNullable;
    function DocsAdmissiveis(const AVinculos: VinculoTpDocAtividadeArray;
      AAtividadeId: Integer): TArrayInteger;
  public
    constructor Create(
      const AAtividadeRepository: IAtividadeSimplesRepository;
      const AClassificacaoRepository: IClassificacaoTributariaSimplesRepository);
    function Listar(AData: TDateTime; const ATpDoc: IntegerNullable;
      const ACClassTrib: StringNullable): AtividadeSimplesDomainArray;
    function BuscarPorCodigo(const ACodigo: string; AData: TDateTime;
      const ATpDoc: IntegerNullable; const ACClassTrib: StringNullable;
      out AAtividade: AtividadeSimplesDomain): Boolean;
  end;

implementation

uses
  SysUtils,
  ClassificacaoTributariaSimplesUnit,
  TipoReceitaBrutaSimplesUnit,
  AtividadeSimplesCatalogoUnit,
  CatalogoAtividadeSimplesInvalidoUnit;

constructor AtividadeSimplesService.Create(
  const AAtividadeRepository: IAtividadeSimplesRepository;
  const AClassificacaoRepository: IClassificacaoTributariaSimplesRepository);
begin
  inherited Create;
  FAtividadeRepository := AAtividadeRepository;
  FClassificacaoRepository := AClassificacaoRepository;
end;

function AtividadeSimplesService.ValidarTpDoc(
  const ATpDoc: IntegerNullable): IntegerNullable;
begin
  if ATpDoc.IsNull then
  begin
    Result := IntegerNullable.NullInstance;
    Exit;
  end;

  if (ATpDoc.Value < 0) or
    (not FAtividadeRepository.ExisteTipoDfe(ATpDoc.Value)) then
    raise ECatalogoAtividadeSimplesInvalido.CreateFmt(
      'Tipo de documento fiscal desconhecido: ''%d''. Não há linha na tabela ' +
      'RTC_TIPO_DFE com TPDF_TIPO correspondente.', [ATpDoc.Value]);

  Result := IntegerNullable.Create(ATpDoc.Value);
end;

function AtividadeSimplesService.ResolverVedadoNaoTributavel(
  const ACClassTrib: StringNullable; AData: TDateTime): BooleanNullable;
var
  Classificacoes: ClassificacaoTributariaSimplesArray;
  TipoReceita: TipoReceitaBrutaSimples;
  Codigo: string;
begin
  if ACClassTrib.IsNullOrWhiteSpace then
  begin
    Result := BooleanNullable.NullInstance;
    Exit;
  end;

  Codigo := Trim(ACClassTrib.Value);
  Classificacoes := FClassificacaoRepository.BuscarVigentes(Codigo, AData);
  if Length(Classificacoes) = 0 then
    raise ECatalogoAtividadeSimplesInvalido.CreateFmt(
      'Código de classificação tributária desconhecido ou fora de vigência: ' +
      '''%s''. Informe um cClassTrib do grupo da CBS vigente na data de ' +
      'referência.', [Codigo]);

  if not FAtividadeRepository.BuscarTipoReceitaBrutaPadrao(
    Classificacoes[0].TpRBSN, AData, TipoReceita) then
    raise ECatalogoAtividadeSimplesInvalido.CreateFmt(
      'Não há parametrização de efeito vigente para o tipo de receita bruta ' +
      'tpRBSN=%d do cClassTrib ''%s'' na data de referência.',
      [Classificacoes[0].TpRBSN, Codigo]);

  Result := BooleanNullable.Create(TipoReceita.VedadoNaoTributavel);
end;

function AtividadeSimplesService.DocsAdmissiveis(
  const AVinculos: VinculoTpDocAtividadeArray;
  AAtividadeId: Integer): TArrayInteger;
var
  I, Posicao, Total, Temp: Integer;
begin
  SetLength(Result, 0);
  Total := 0;

  for I := 0 to High(AVinculos) do
    if AVinculos[I].AtividadeId = AAtividadeId then
    begin
      SetLength(Result, Total + 1);
      Result[Total] := AVinculos[I].TpDoc;
      Inc(Total);
    end;

  // Ordenacao por insercao: a lista tem no maximo os documentos do catalogo.
  for I := 1 to High(Result) do
  begin
    Posicao := I;
    while (Posicao > 0) and (Result[Posicao - 1] > Result[Posicao]) do
    begin
      Temp := Result[Posicao - 1];
      Result[Posicao - 1] := Result[Posicao];
      Result[Posicao] := Temp;
      Dec(Posicao);
    end;
  end;
end;

function AtividadeSimplesService.Listar(AData: TDateTime;
  const ATpDoc: IntegerNullable;
  const ACClassTrib: StringNullable): AtividadeSimplesDomainArray;
var
  Atividades: AtividadeSimplesCatalogoArray;
  Vinculos: VinculoTpDocAtividadeArray;
  TpDocValidado: IntegerNullable;
  Vedado: BooleanNullable;
  Admissivel: BooleanNullable;
  Compativel: BooleanNullable;
  Docs: TArrayInteger;
  Disponivel: Boolean;
  I, J: Integer;
begin
  SetLength(Result, 0);

  TpDocValidado := ValidarTpDoc(ATpDoc);
  Vedado := ResolverVedadoNaoTributavel(ACClassTrib, AData);
  Atividades := FAtividadeRepository.BuscarVigentes(AData);
  Vinculos := FAtividadeRepository.BuscarVinculosTpDocVigentes(AData);

  SetLength(Result, Length(Atividades));
  for I := 0 to High(Atividades) do
  begin
    Docs := DocsAdmissiveis(Vinculos, Atividades[I].Id);

    if TpDocValidado.IsNull then
      Admissivel := BooleanNullable.NullInstance
    else
    begin
      Admissivel := BooleanNullable.Create(False);
      for J := 0 to High(Docs) do
        if Docs[J] = TpDocValidado.Value then
        begin
          Admissivel := BooleanNullable.Create(True);
          Break;
        end;
    end;

    if Vedado.IsNull then
      Compativel := BooleanNullable.NullInstance
    else
      Compativel := BooleanNullable.Create(
        not (Vedado.Value and Atividades[I].NaoTributavel));

    Disponivel :=
      (Admissivel.IsNull or Admissivel.Value) and
      (Compativel.IsNull or Compativel.Value);

    Result[I] := AtividadeSimplesDomain.Create(
      Atividades[I].Codigo,
      Atividades[I].Ordem,
      Atividades[I].Descricao,
      Atividades[I].AnexoSemFatorR,
      Atividades[I].AnexoComFatorR,
      not Atividades[I].AnexoComFatorR.IsNull,
      Atividades[I].RotuloAnexo,
      Atividades[I].RotuloCurtoAnexo,
      Disponivel,
      Docs,
      Admissivel,
      Compativel);
  end;
end;

function AtividadeSimplesService.BuscarPorCodigo(const ACodigo: string;
  AData: TDateTime; const ATpDoc: IntegerNullable;
  const ACClassTrib: StringNullable;
  out AAtividade: AtividadeSimplesDomain): Boolean;
var
  Atividades: AtividadeSimplesDomainArray;
  I: Integer;
begin
  Result := False;
  if ACodigo = '' then
    Exit;

  Atividades := Listar(AData, ATpDoc, ACClassTrib);
  for I := 0 to High(Atividades) do
    if (not Atividades[I].Codigo.IsNull) and
      (Atividades[I].Codigo.Value = ACodigo) then
    begin
      AAtividade := Atividades[I];
      Result := True;
      Exit;
    end;
end;

end.
