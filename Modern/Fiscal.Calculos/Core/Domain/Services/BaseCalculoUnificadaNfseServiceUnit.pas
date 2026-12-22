unit BaseCalculoUnificadaNfseServiceUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/domain/service/basecalculo/BaseCalculoUnificadaNfseService.java
// Mapeamento: nucleo exato em DecimalCalculo com conversao para CurrencyNullable somente na entrada e
// na publicacao; cada base publicada e arredondada uma vez (2 casas, HALF_EVEN).

interface

uses
  CurrencyNullableUnit,
  DecimalCalculoUnit,
  DocumentoAjusteNfseInputUnit,
  BaseCalculoUnificadaNfseInputUnit,
  BaseCalculoUnificadaNfseOutputUnit,
  SituacaoOperacaoNfseEnumUnit;

type
  IBaseCalculoUnificadaNfseService = interface
    ['{A3F0C9D4-7B21-4E86-9C5A-1D8E2F6B4A73}']
    function Calcular(
      const AInput: BaseCalculoUnificadaNfseInput): BaseCalculoUnificadaNfseOutput;
  end;

  BaseCalculoUnificadaNfseService = class(TInterfacedObject,
    IBaseCalculoUnificadaNfseService)
  private
    function ValorOuZero(
      const AValor: CurrencyNullable): DecimalCalculo;
    procedure ValidarEstruturaLocacao(
      const AInput: BaseCalculoUnificadaNfseInput);
    procedure ValidarNegocio(const AInput: BaseCalculoUnificadaNfseInput;
      var AErros: ErroBaseCalculoNfseList);
    procedure ScanDocumentos(
      const ADocumentos: DocumentoAjusteNfseInputList;
      var AAvisos: AvisosNfse; var AErros: ErroBaseCalculoNfseList;
      out ADocumentosValidos: DocumentoAjusteNfseInputList);
    function CalcularSomaIbsCbs(
      const ADocumentos: DocumentoAjusteNfseInputList;
      ASituacao: SituacaoOperacaoNfse): DecimalCalculo;
    function CalcularSomaAjustesProfissionalParceiro(
      const ADocumentos: DocumentoAjusteNfseInputList;
      ASituacao: SituacaoOperacaoNfse): DecimalCalculo;
    procedure AplicarRegrasDefensivas(
      const AInput: BaseCalculoUnificadaNfseInput;
      const ADocumentos: DocumentoAjusteNfseInputList;
      var AAvisos: AvisosNfse);
    function CalcularBaseRG(const AInput: BaseCalculoUnificadaNfseInput;
      const AVCalcAjusteBCIBSCBS: DecimalCalculo): DecimalCalculo;
    function CalcularBaseRGLocacao(
      const AInput: BaseCalculoUnificadaNfseInput): DecimalCalculo;
    function CalcularBaseSN(const AInput: BaseCalculoUnificadaNfseInput;
      const AVCalcAjusteBCIBSCBS, ASomaAjustesProfissionalParceiro: DecimalCalculo;
      out ABaseSN: DecimalCalculo): Boolean;
    function CalcularBaseSNLocacao(
      const AInput: BaseCalculoUnificadaNfseInput): DecimalCalculo;
  public
    function Calcular(
      const AInput: BaseCalculoUnificadaNfseInput): BaseCalculoUnificadaNfseOutput;
  end;

implementation

uses
  SysUtils,
  StringNullableUnit,
  LocacaoNfseInputUnit,
  ArredondamentoCalculoUnit,
  OpcaoSimplesNacionalEnumUnit,
  RegimeApuracaoIbsCbsSNEnumUnit,
  TipoAjusteNfseEnumUnit,
  EValidacaoRTCUnit,
  InicioVigenciaRtcUnit;

const
  ANO_EXTINCAO_ISSQN = 2033;

  MSG_LOCACAO_OBRIGATORIA =
    'Campo locacao obrigatório quando situacao é locacao9903';
  MSG_REGAP_OBRIGATORIO =
    'Campo regApIBSCBSSN obrigatório para optante do Simples Nacional';
  MSG_REGAP_PROIBIDO =
    'Campo regApIBSCBSSN proibido para não optante do Simples Nacional';
  MSG_LOCACAO_SIMPLES =
    'Locação de imóveis incompatível com optante do Simples Nacional';
  MSG_TIPO_DESCONHECIDO =
    'Tipo de ajuste ''%s'' desconhecido: documento ignorado';
  MSG_DESCRICAO_OBRIGATORIA =
    'Campo xTpAjusteBC obrigatório para tipo de ajuste %s';
  MSG_DOCUMENTOS_IGNORADOS =
    'Documentos de ajuste ignorados em contexto de locação de imóveis';
  MSG_LOCACAO_IGNORADA =
    'Grupo locacao ignorado fora de contexto de locação de imóveis';
  MSG_MEI = 'E1302: Operação MEI: bases de cálculo não aplicáveis';
  MSG_DOCUMENTOS_MEI =
    'Documentos de ajuste não são permitidos para MEI';
  MSG_E1534 =
    'Soma dos ajustes (%s) excede ou iguala o valor do serviço (%s)';
  MSG_OPTANTE_PENDENTE =
    'Optante pendente: cálculo realizado com ressalva';
  MSG_BASE_NEGATIVA_RG = 'Base de cálculo RG negativa: %s';
  MSG_BASE_NEGATIVA_SN = 'Base de cálculo SN negativa: %s';

procedure AdicionarAviso(var AAvisos: AvisosNfse; const AAviso: string);
begin
  SetLength(AAvisos, Length(AAvisos) + 1);
  AAvisos[High(AAvisos)] := AAviso;
end;

procedure AdicionarErro(var AErros: ErroBaseCalculoNfseList;
  const AErro: ErroBaseCalculoNfse);
begin
  SetLength(AErros, Length(AErros) + 1);
  AErros[High(AErros)] := AErro;
end;

{ BaseCalculoUnificadaNfseService }

function BaseCalculoUnificadaNfseService.ValorOuZero(
  const AValor: CurrencyNullable): DecimalCalculo;
begin
  if AValor.IsNull then
    Result := DecimalCalculo.Zero
  else
    Result := DecimalCalculo.DeCurrency(AValor.Value);
end;

procedure BaseCalculoUnificadaNfseService.ValidarEstruturaLocacao(
  const AInput: BaseCalculoUnificadaNfseInput);
var
  situacao: SituacaoOperacaoNfse;
  locacao: LocacaoNfseInput;
begin
  situacao := AInput.Situacao;
  if not SituacaoOperacaoNfseEhLocacao(situacao) then
    Exit;

  locacao := AInput.Locacao;
  if locacao.IsNull then
    raise EValidacaoRTC.Create(MSG_LOCACAO_OBRIGATORIA);
end;

procedure BaseCalculoUnificadaNfseService.ValidarNegocio(
  const AInput: BaseCalculoUnificadaNfseInput;
  var AErros: ErroBaseCalculoNfseList);
var
  opcao: OpcaoSimplesNacional;
  regime: RegimeApuracaoIbsCbsSN;
  situacao: SituacaoOperacaoNfse;
begin
  opcao := AInput.OpSimpNac;
  regime := AInput.RegApIBSCBSSN;

  if OpcaoSimplesNacionalExigeRegimeApuracao(opcao) and
    (regime = raicsnNaoDefinido) then
    AdicionarErro(AErros, ErroBaseCalculoNfse.Create('EXXX-REGAP',
      MSG_REGAP_OBRIGATORIO));

  if OpcaoSimplesNacionalProibeRegimeApuracao(opcao) and
    (regime <> raicsnNaoDefinido) then
    AdicionarErro(AErros, ErroBaseCalculoNfse.Create('EXXX-REGAP',
      MSG_REGAP_PROIBIDO));

  situacao := AInput.Situacao;
  if OpcaoSimplesNacionalVedaLocacao(opcao) and
    SituacaoOperacaoNfseEhLocacao(situacao) then
    AdicionarErro(AErros, ErroBaseCalculoNfse.Create('EXXX-LOC-SN',
      MSG_LOCACAO_SIMPLES));
end;

procedure BaseCalculoUnificadaNfseService.ScanDocumentos(
  const ADocumentos: DocumentoAjusteNfseInputList;
  var AAvisos: AvisosNfse; var AErros: ErroBaseCalculoNfseList;
  out ADocumentosValidos: DocumentoAjusteNfseInputList);
var
  I: Integer;
  documento: DocumentoAjusteNfseInput;
  descricao: StringNullable;
begin
  ADocumentosValidos := nil;

  for I := 0 to Length(ADocumentos) - 1 do
  begin
    documento := ADocumentos[I];

    if not TipoAjusteNfseEhConhecido(documento.TpAjusteBC) then
    begin
      AdicionarAviso(AAvisos, Format(MSG_TIPO_DESCONHECIDO,
        [documento.TpAjusteBC]));
      Continue;
    end;

    descricao := documento.XTpAjusteBC;
    if TipoAjusteNfseRequerDescricao(documento.TpAjusteBC) and
      descricao.IsNullOrWhiteSpace then
    begin
      AdicionarErro(AErros, ErroBaseCalculoNfse.Create('LEIAUTE-XTP',
        Format(MSG_DESCRICAO_OBRIGATORIA,
          [TipoAjusteNfseCodigo(tanOutros)])));
      Continue;
    end;

    SetLength(ADocumentosValidos, Length(ADocumentosValidos) + 1);
    ADocumentosValidos[High(ADocumentosValidos)] := documento;
  end;
end;

function BaseCalculoUnificadaNfseService.CalcularSomaIbsCbs(
  const ADocumentos: DocumentoAjusteNfseInputList;
  ASituacao: SituacaoOperacaoNfse): DecimalCalculo;
var
  I: Integer;
  documento: DocumentoAjusteNfseInput;
begin
  if SituacaoOperacaoNfseIgnoraDocumentos(ASituacao) then
  begin
    Result := DecimalCalculo.Zero;
    Exit;
  end;

  Result := DecimalCalculo.Zero;
  for I := 0 to Length(ADocumentos) - 1 do
  begin
    documento := ADocumentos[I];
    if TipoAjusteNfseRepercuteIbsCbs(documento.TpAjusteBC) then
      Result := Result.Somar(documento.VAjusteAplic);
  end;
end;

function BaseCalculoUnificadaNfseService.CalcularSomaAjustesProfissionalParceiro(
  const ADocumentos: DocumentoAjusteNfseInputList;
  ASituacao: SituacaoOperacaoNfse): DecimalCalculo;
var
  I: Integer;
  documento: DocumentoAjusteNfseInput;
begin
  if SituacaoOperacaoNfseIgnoraDocumentos(ASituacao) then
  begin
    Result := DecimalCalculo.Zero;
    Exit;
  end;

  Result := DecimalCalculo.Zero;
  for I := 0 to Length(ADocumentos) - 1 do
  begin
    documento := ADocumentos[I];
    if TipoAjusteNfseRepercuteSN(documento.TpAjusteBC) then
      Result := Result.Somar(documento.VAjusteAplic);
  end;
end;

procedure BaseCalculoUnificadaNfseService.AplicarRegrasDefensivas(
  const AInput: BaseCalculoUnificadaNfseInput;
  const ADocumentos: DocumentoAjusteNfseInputList;
  var AAvisos: AvisosNfse);
var
  situacao: SituacaoOperacaoNfse;
  locacao: LocacaoNfseInput;
begin
  situacao := AInput.Situacao;
  locacao := AInput.Locacao;

  if SituacaoOperacaoNfseEhLocacao(situacao) and (Length(ADocumentos) > 0) then
    AdicionarAviso(AAvisos, MSG_DOCUMENTOS_IGNORADOS);

  if not SituacaoOperacaoNfseEhLocacao(situacao) and not locacao.IsNull then
    AdicionarAviso(AAvisos, MSG_LOCACAO_IGNORADA);
end;

function BaseCalculoUnificadaNfseService.CalcularBaseRG(
  const AInput: BaseCalculoUnificadaNfseInput;
  const AVCalcAjusteBCIBSCBS: DecimalCalculo): DecimalCalculo;
var
  situacao: SituacaoOperacaoNfse;
  vServ, vDescIncond, deduzISSQN, deduzPIS, deduzCOFINS: DecimalCalculo;
  ano: Integer;
begin
  situacao := AInput.Situacao;
  if SituacaoOperacaoNfseEhLocacao(situacao) then
  begin
    Result := CalcularBaseRGLocacao(AInput);
    Exit;
  end;

  vServ := ValorOuZero(AInput.VServ);
  vDescIncond := ValorOuZero(AInput.VDescIncond);
  ano := AInput.AnoFatoGerador;

  if ano < ANO_EXTINCAO_ISSQN then
    deduzISSQN := ValorOuZero(AInput.VISSQN)
  else
    deduzISSQN := DecimalCalculo.Zero;

  if InicioVigenciaRtc.AntesDoInicioIbsCbsFatoGerador(ano, AInput.DataFatoGerador) then
  begin
    deduzPIS := ValorOuZero(AInput.VPIS);
    deduzCOFINS := ValorOuZero(AInput.VCOFINS);
  end
  else
  begin
    deduzPIS := DecimalCalculo.Zero;
    deduzCOFINS := DecimalCalculo.Zero;
  end;

  Result := vServ;
  Result := Result.Subtrair(vDescIncond);
  Result := Result.Subtrair(AVCalcAjusteBCIBSCBS);
  Result := Result.Subtrair(deduzISSQN);
  Result := Result.Subtrair(deduzPIS);
  Result := Result.Subtrair(deduzCOFINS);
end;

function BaseCalculoUnificadaNfseService.CalcularBaseRGLocacao(
  const AInput: BaseCalculoUnificadaNfseInput): DecimalCalculo;
var
  locacao: LocacaoNfseInput;
  pCopropriedade, vTotOper, vDescIncondTot, somaAjustesLocImoveis: DecimalCalculo;
  fator, vServEfetivo, vDescIncondEfetivo, vCalcAjusteBCLocImoveis: DecimalCalculo;
  vPIS, vCOFINS: DecimalCalculo;
begin
  locacao := AInput.Locacao;
  pCopropriedade := locacao.PCopropriedade;
  vTotOper := locacao.VTotOper;
  vDescIncondTot := locacao.VDescIncondTot;
  somaAjustesLocImoveis := locacao.SomaAjustesLocImoveis;

  fator := ArredondamentoCalculo.PercentualParaFracao(pCopropriedade);
  vServEfetivo := fator.Multiplicar(vTotOper);
  vDescIncondEfetivo := fator.Multiplicar(vDescIncondTot);
  vCalcAjusteBCLocImoveis := fator.Multiplicar(somaAjustesLocImoveis);

  if InicioVigenciaRtc.AntesDoInicioIbsCbsFatoGerador(AInput.AnoFatoGerador, AInput.DataFatoGerador) then
  begin
    vPIS := ValorOuZero(AInput.VPIS);
    vCOFINS := ValorOuZero(AInput.VCOFINS);
  end
  else
  begin
    vPIS := DecimalCalculo.Zero;
    vCOFINS := DecimalCalculo.Zero;
  end;

  Result := vServEfetivo;
  Result := Result.Subtrair(vDescIncondEfetivo);
  Result := Result.Subtrair(vCalcAjusteBCLocImoveis);
  Result := Result.Subtrair(vPIS);
  Result := Result.Subtrair(vCOFINS);
end;

function BaseCalculoUnificadaNfseService.CalcularBaseSN(
  const AInput: BaseCalculoUnificadaNfseInput;
  const AVCalcAjusteBCIBSCBS, ASomaAjustesProfissionalParceiro: DecimalCalculo;
  out ABaseSN: DecimalCalculo): Boolean;
var
  opcao: OpcaoSimplesNacional;
  regime: RegimeApuracaoIbsCbsSN;
  situacao: SituacaoOperacaoNfse;
  base, vServ, vDescIncond: DecimalCalculo;
begin
  ABaseSN := DecimalCalculo.Zero;
  opcao := AInput.OpSimpNac;
  regime := AInput.RegApIBSCBSSN;

  if OpcaoSimplesNacionalBaseSNInaplicavel(opcao) then
  begin
    Result := False;
    Exit;
  end;
  if regime = raicsnNaoDefinido then
  begin
    Result := False;
    Exit;
  end;

  situacao := AInput.Situacao;
  if SituacaoOperacaoNfseEhLocacao(situacao) then
    base := CalcularBaseSNLocacao(AInput)
  else
  begin
    vServ := ValorOuZero(AInput.VServ);
    vDescIncond := ValorOuZero(AInput.VDescIncond);
    base := vServ.Subtrair(vDescIncond);
  end;

  base := base.Subtrair(AVCalcAjusteBCIBSCBS);

  if SituacaoOperacaoNfseEhSalaoParceiro(situacao) and
    RegimeApuracaoIbsCbsSNCalculaBaseSN(regime) then
    base := base.Subtrair(ASomaAjustesProfissionalParceiro);

  ABaseSN := base;
  Result := True;
end;

function BaseCalculoUnificadaNfseService.CalcularBaseSNLocacao(
  const AInput: BaseCalculoUnificadaNfseInput): DecimalCalculo;
var
  locacao: LocacaoNfseInput;
  pCopropriedade, vTotOper, vDescIncondTot: DecimalCalculo;
  fator, vServEfetivo, vDescIncondEfetivo: DecimalCalculo;
begin
  locacao := AInput.Locacao;
  pCopropriedade := locacao.PCopropriedade;
  vTotOper := locacao.VTotOper;
  vDescIncondTot := locacao.VDescIncondTot;

  fator := ArredondamentoCalculo.PercentualParaFracao(pCopropriedade);
  vServEfetivo := fator.Multiplicar(vTotOper);
  vDescIncondEfetivo := fator.Multiplicar(vDescIncondTot);

  Result := vServEfetivo.Subtrair(vDescIncondEfetivo);
end;

function BaseCalculoUnificadaNfseService.Calcular(
  const AInput: BaseCalculoUnificadaNfseInput): BaseCalculoUnificadaNfseOutput;
var
  avisos: AvisosNfse;
  erros: ErroBaseCalculoNfseList;
  documentos, documentosValidos: DocumentoAjusteNfseInputList;
  opcao: OpcaoSimplesNacional;
  situacao: SituacaoOperacaoNfse;
  vCalcAjusteBCIBSCBS, somaAjustesProfissionalParceiro, vServ: DecimalCalculo;
  baseRG, baseSN, baseRGFinal, baseSNFinal: DecimalCalculo;
  temBaseSN: Boolean;
  baseRGPublicada, baseSNPublicada: CurrencyNullable;
begin
  avisos := nil;
  erros := nil;
  documentos := AInput.Documentos;

  ValidarEstruturaLocacao(AInput);
  ValidarNegocio(AInput, erros);
  ScanDocumentos(documentos, avisos, erros, documentosValidos);

  opcao := AInput.OpSimpNac;
  if OpcaoSimplesNacionalEhMei(opcao) then
  begin
    AdicionarAviso(avisos, MSG_MEI);
    if Length(documentos) > 0 then
      AdicionarErro(erros, ErroBaseCalculoNfse.Create('E0436',
        MSG_DOCUMENTOS_MEI));

    Result := BaseCalculoUnificadaNfseOutput.Create(
      CurrencyNullable.NullInstance(), CurrencyNullable.NullInstance(),
      avisos, erros);
    Exit;
  end;

  situacao := AInput.Situacao;
  vCalcAjusteBCIBSCBS := CalcularSomaIbsCbs(documentosValidos, situacao);
  somaAjustesProfissionalParceiro :=
    CalcularSomaAjustesProfissionalParceiro(documentosValidos, situacao);

  vServ := ValorOuZero(AInput.VServ);
  if vCalcAjusteBCIBSCBS.MaiorQue(DecimalCalculo.Zero) and
    vCalcAjusteBCIBSCBS.MaiorOuIgual(vServ) then
    AdicionarErro(erros, ErroBaseCalculoNfse.Create('E1534',
      Format(MSG_E1534, [vCalcAjusteBCIBSCBS.ParaTexto(2),
        vServ.ParaTexto(2)])));

  AplicarRegrasDefensivas(AInput, documentos, avisos);

  baseRG := CalcularBaseRG(AInput, vCalcAjusteBCIBSCBS);
  temBaseSN := CalcularBaseSN(AInput, vCalcAjusteBCIBSCBS,
    somaAjustesProfissionalParceiro, baseSN);

  if OpcaoSimplesNacionalEhPendente(opcao) then
    AdicionarAviso(avisos, MSG_OPTANTE_PENDENTE);

  baseRGFinal := ArredondamentoCalculo.ValorFiscal(baseRG);
  if temBaseSN then
    baseSNFinal := ArredondamentoCalculo.ValorFiscal(baseSN);

  if baseRGFinal.Negativo then
    AdicionarErro(erros, ErroBaseCalculoNfse.Create('BASE-NEGATIVA',
      Format(MSG_BASE_NEGATIVA_RG, [baseRGFinal.ParaTexto(2)])));

  if temBaseSN and baseSNFinal.Negativo then
    AdicionarErro(erros, ErroBaseCalculoNfse.Create('BASE-NEGATIVA',
      Format(MSG_BASE_NEGATIVA_SN, [baseSNFinal.ParaTexto(2)])));

  baseRGPublicada := CurrencyNullable.Create(baseRGFinal.ParaCurrency);
  if temBaseSN then
    baseSNPublicada := CurrencyNullable.Create(baseSNFinal.ParaCurrency)
  else
    baseSNPublicada := CurrencyNullable.NullInstance();

  Result := BaseCalculoUnificadaNfseOutput.Create(baseRGPublicada,
    baseSNPublicada, avisos, erros);
end;

end.
