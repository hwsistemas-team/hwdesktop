unit SituacaoSimplesDocumentoServiceUnit;

interface

uses
  SysUtils,
  TipoComunsUnit,
  RegimeSimplesTypesUnit,
  ValidacaoOutputUnit,
  SituacaoSimplesDocumentoTypesUnit;

type
  SituacaoSimplesDocumentoService = class
  public
    class function Determinar(ACrt: Integer; AExisteRegistro: Boolean;
      AApuracao: RegimeApuracaoSimples; ATpRegistro: TipoRegimeIbsCbsSimples;
      ADataDocumento: TDate; AMarcoAtivo: Boolean; AEmHomologacao: Boolean;
      ARegimeSimplesAplicavel: Boolean;
      out AValidacoes: ValidacaoOutput): ResultadoSituacaoSimplesDocumento; static;
  end;

implementation

uses
  DateTimeServiceUnit;

function DescricaoCurtaTipoRegime(ATipo: TipoRegimeIbsCbsSimples): string;
begin
  case ATipo of
    trisSnRegimeRegular:
      Result := '1 - regime regular do IBS e da CBS';
    trisPendenteCrt1:
      Result := '2 - opção pendente pelo CRT 1';
    trisPendenteCrt2:
      Result := '3 - opção pendente pelo CRT 2';
    trisPendenteRegimeRegular:
      Result := '4 - opção pendente com regime regular do IBS e da CBS';
  else
    Result := 'não informado';
  end;
end;

procedure AdicionarErro(var AValidacoes: ValidacaoOutput; const AMensagem: string);
begin
  AValidacoes.Add(AMensagem);
end;

function ResultadoSemRtc: ResultadoSituacaoSimplesDocumento;
begin
  Result := ResultadoSituacaoSimplesDocumento.Create(ssdSemRtc,
    trisNaoInformado);
end;

function ResultadoComRtc(ASituacao: SituacaoSimplesDocumento): ResultadoSituacaoSimplesDocumento;
begin
  Result := ResultadoSituacaoSimplesDocumento.Create(ASituacao, trisNaoInformado);
  case ASituacao of
    ssdSnRegimeRegular:
      Result := ResultadoSituacaoSimplesDocumento.Create(ASituacao, trisSnRegimeRegular);
    ssdPendenteCrt1:
      Result := ResultadoSituacaoSimplesDocumento.Create(ASituacao, trisPendenteCrt1);
    ssdPendenteCrt2:
      Result := ResultadoSituacaoSimplesDocumento.Create(ASituacao, trisPendenteCrt2);
    ssdPendenteRegimeRegular:
      Result := ResultadoSituacaoSimplesDocumento.Create(ASituacao, trisPendenteRegimeRegular);
  end;
end;

// Linha informada pelo cabecalho do emitente terceiro; par fora da tabela da NT nao bloqueia.
function SituacaoDoEmitente(ACrt: Integer;
  ATp: TipoRegimeIbsCbsSimples): SituacaoSimplesDocumento;
begin
  Result := ssdRegimeNormal;
  case ACrt of
    1, 2:
      if ATp = trisSnRegimeRegular then
        Result := ssdSnRegimeRegular
      else if ACrt = 1 then
        Result := ssdSnPleno
      else
        Result := ssdSnSublimite;
    3:
      case ATp of
        trisPendenteCrt1:
          Result := ssdPendenteCrt1;
        trisPendenteCrt2:
          Result := ssdPendenteCrt2;
        trisPendenteRegimeRegular:
          Result := ssdPendenteRegimeRegular;
      end;
  end;
end;

{ SituacaoSimplesDocumentoService }

class function SituacaoSimplesDocumentoService.Determinar(ACrt: Integer;
  AExisteRegistro: Boolean; AApuracao: RegimeApuracaoSimples;
  ATpRegistro: TipoRegimeIbsCbsSimples; ADataDocumento: TDate;
  AMarcoAtivo, AEmHomologacao, ARegimeSimplesAplicavel: Boolean;
  out AValidacoes: ValidacaoOutput): ResultadoSituacaoSimplesDocumento;
var
  DataTexto: string;
begin
  AValidacoes := ValidacaoOutput.Create;
  DataTexto := DateService.ParseLocal(ADataDocumento);

  if not ARegimeSimplesAplicavel then
  begin
    // Emissao de terceiros: o cabecalho pertence ao emitente da nota.
    if (ADataDocumento < InicioRtcRegimeNormal) or (ACrt = 4) then
      Result := ResultadoSemRtc
    else
      Result := ResultadoComRtc(SituacaoDoEmitente(ACrt, ATpRegistro));
    Exit;
  end;

  if (ACrt < 1) or (ACrt > 4) then
  begin
    AdicionarErro(AValidacoes, Format(
      'Código de Regime Tributário (CRT) inválido: %d.', [ACrt]));
    Result := ResultadoSemRtc;
    Exit;
  end;

  // A linha de regime vigente é a adesão aos grupos da NT 2026.005: com ela vale
  // só o marco do Simples (AMarcoAtivo). Sem linha, CRT 1 e 2 esperam também o
  // marco da reforma, para ninguém ser obrigado antes dele.
  case ACrt of
    4:
      begin
        Result := ResultadoSemRtc;
        Exit;
      end;

    1, 2:
      begin
        if (not AMarcoAtivo) or
          ((not AExisteRegistro) and (ADataDocumento < InicioTributacaoSnRtc)) then
        begin
          Result := ResultadoSemRtc;
          Exit;
        end;

        if not AExisteRegistro then
        begin
          if ACrt = 1 then
            Result := ResultadoComRtc(ssdSnPleno)
          else
            Result := ResultadoComRtc(ssdSnSublimite);
          Exit;
        end;

        if not (ATpRegistro in [trisNaoInformado, trisSnRegimeRegular]) then
        begin
          AdicionarErro(AValidacoes, Format(
            'Para CRT %d o tipo de regime IBS/CBS deve ser não informado ou 1; ' +
            'o regime do Simples Nacional vigente em %s informa %s.',
            [ACrt, DataTexto, DescricaoCurtaTipoRegime(ATpRegistro)]));
          Result := ResultadoSemRtc;
          Exit;
        end;

        if (ATpRegistro = trisSnRegimeRegular) and
          (AApuracao <> rasAmbosRegulares) then
        begin
          AdicionarErro(AValidacoes, Format(
            'O tipo de regime IBS/CBS %s é incompatível com a apuração %s do ' +
            'regime do Simples Nacional vigente em %s.',
            [DescricaoCurtaTipoRegime(ATpRegistro),
             RegimeApuracaoSimplesDescricao(AApuracao), DataTexto]));
          Result := ResultadoSemRtc;
          Exit;
        end;

        if (ATpRegistro = trisNaoInformado) and
          (AApuracao = rasAmbosRegulares) then
        begin
          AdicionarErro(AValidacoes, Format(
            'O tipo de regime IBS/CBS não informado é incompatível com a ' +
            'apuração %s do regime do Simples Nacional vigente em %s.',
            [RegimeApuracaoSimplesDescricao(AApuracao), DataTexto]));
          Result := ResultadoSemRtc;
          Exit;
        end;

        if (ACrt = 1) and (AApuracao = rasCbsNoDASIbsRegular) then
        begin
          AdicionarErro(AValidacoes, Format(
            'CRT 1 é incompatível com a apuração %s do regime do Simples ' +
            'Nacional vigente em %s.',
            [RegimeApuracaoSimplesDescricao(AApuracao), DataTexto]));
          Result := ResultadoSemRtc;
          Exit;
        end;

        if (ACrt = 2) and (AApuracao = rasIbsCbsNoDAS) then
        begin
          AdicionarErro(AValidacoes, Format(
            'CRT 2 é incompatível com a apuração %s do regime do Simples ' +
            'Nacional vigente em %s.',
            [RegimeApuracaoSimplesDescricao(AApuracao), DataTexto]));
          Result := ResultadoSemRtc;
          Exit;
        end;

        case AApuracao of
          rasAmbosRegulares:
            Result := ResultadoComRtc(ssdSnRegimeRegular);
          rasIbsCbsNoDAS:
            Result := ResultadoComRtc(ssdSnPleno);
          rasCbsNoDASIbsRegular:
            Result := ResultadoComRtc(ssdSnSublimite);
        else
          AdicionarErro(AValidacoes, Format(
            'A apuração do regime do Simples Nacional vigente em %s não foi ' +
            'informada.', [DataTexto]));
          Result := ResultadoSemRtc;
        end;
      end;

    3:
      begin
        if ADataDocumento < InicioRtcRegimeNormal then
        begin
          Result := ResultadoSemRtc;
          Exit;
        end;

        if (not AExisteRegistro) or (not AMarcoAtivo) then
        begin
          Result := ResultadoSituacaoSimplesDocumento.Create(ssdRegimeNormal,
            trisNaoInformado);
          Exit;
        end;

        if ATpRegistro in [trisNaoInformado, trisSnRegimeRegular] then
        begin
          AdicionarErro(AValidacoes, Format(
            'Empresa com CRT 3 e regime do Simples Nacional vigente em %s: o ' +
            'tipo de regime IBS/CBS deve ser 2, 3 ou 4.',
            [DataTexto]));
          Result := ResultadoSemRtc;
          Exit;
        end;

        if ((ATpRegistro = trisPendenteCrt1) and
          (AApuracao <> rasIbsCbsNoDAS)) or
          ((ATpRegistro = trisPendenteCrt2) and
          (AApuracao <> rasCbsNoDASIbsRegular)) or
          ((ATpRegistro = trisPendenteRegimeRegular) and
          (AApuracao <> rasAmbosRegulares)) then
        begin
          AdicionarErro(AValidacoes, Format(
            'O tipo de regime IBS/CBS %s é incompatível com a apuração %s do ' +
            'regime do Simples Nacional vigente em %s.',
            [DescricaoCurtaTipoRegime(ATpRegistro),
             RegimeApuracaoSimplesDescricao(AApuracao), DataTexto]));
          Result := ResultadoSemRtc;
          Exit;
        end;

        case ATpRegistro of
          trisPendenteCrt1:
            Result := ResultadoComRtc(ssdPendenteCrt1);
          trisPendenteCrt2:
            Result := ResultadoComRtc(ssdPendenteCrt2);
          trisPendenteRegimeRegular:
            Result := ResultadoComRtc(ssdPendenteRegimeRegular);
        end;
      end;
  end;
end;

end.
