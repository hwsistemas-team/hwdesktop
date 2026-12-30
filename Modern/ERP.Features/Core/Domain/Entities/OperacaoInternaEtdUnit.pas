unit OperacaoInternaEtdUnit;

interface

uses
  StatusRegistroEnumUnit,
  TipoComunsUnit,
  EntityBaseUnit,
  OperacaoInternaTypesUnit,
  Contnrs;

type
  OperacaoInternaEtd = class(EntityBase)
  private
    FId: string;
    FSeqId: Integer;
    FDescricao: string;
    FDataCadastro: TDateTime;
    FDataAlteracao: TDateTime;
    FAtivo: StatusRegistroEnum;
    FEmpressasId: TArrayInteger;
    FSentido: SentidoOperacaoInterna;
    FConfiguracaoCusto: ConfiguracaoCustoOperacaoInterna;
    FConfiguracoesCarregadas: Boolean;
  public
    constructor Create(); overload;
    constructor Create(
      const Id: string;
      SeqId: Integer;
      const Descricao: string;
      DataCadastro: TDateTime;
      DataAlteracao: TDateTime;
      Ativo: StatusRegistroEnum;
      const EmpresasId: TArrayInteger;
      Sentido: SentidoOperacaoInterna;
      const ConfiguracaoCusto: ConfiguracaoCustoOperacaoInterna;
      ConfiguracoesCarregadas: Boolean = True
    ); overload;

    function Clone(): EntityBase; override;

    property Id: string read FId;
    property SeqId: Integer read FSeqId;
    property Descricao: string read FDescricao write FDescricao;
    property DataCadastro: TDateTime read FDataCadastro;
    property DataAlteracao: TDateTime read FDataAlteracao;
    property Ativo: StatusRegistroEnum read FAtivo write FAtivo;
    property EmpresasId: TArrayInteger read FEmpressasId write FEmpressasId;
    property Sentido: SentidoOperacaoInterna read FSentido write FSentido;
    property ConfiguracaoCusto: ConfiguracaoCustoOperacaoInterna read FConfiguracaoCusto write FConfiguracaoCusto;
    property ConfiguracoesCarregadas: Boolean read FConfiguracoesCarregadas;
  end;

  OperacoesInternasEtd = class(TObjectList);

implementation

{ OperacaoInternaEtd }

constructor OperacaoInternaEtd.Create;
begin
  FSeqId := 0;
  FAtivo := saAtivo;
  FSentido := soiNaoInformado;
  FConfiguracaoCusto := ConfiguracaoCustoOperacaoInterna.Vazia;
  FConfiguracoesCarregadas := True;
end;

function OperacaoInternaEtd.Clone: EntityBase;
begin
  Result := OperacaoInternaEtd.Create(
    FId,
    FSeqId,
    FDescricao,
    FDataCadastro,
    FDataAlteracao,
    FAtivo,
    Copy(FEmpressasId, 0, Length(FEmpressasId)),
    FSentido,
    FConfiguracaoCusto,
    FConfiguracoesCarregadas
  );
end;

constructor OperacaoInternaEtd.Create(
  const Id: string;
  SeqId: Integer;
  const Descricao: string;
  DataCadastro: TDateTime;
  DataAlteracao: TDateTime;
  Ativo: StatusRegistroEnum;
  const EmpresasId: TArrayInteger;
  Sentido: SentidoOperacaoInterna;
  const ConfiguracaoCusto: ConfiguracaoCustoOperacaoInterna;
  ConfiguracoesCarregadas: Boolean
);
begin
  FId := Id;
  FSeqId := SeqId;
  FDescricao := Descricao;
  FDataCadastro := DataCadastro;
  FDataAlteracao := DataAlteracao;
  FAtivo := Ativo;
  FEmpressasId := Copy(EmpresasId, 0, Length(EmpresasId));
  FSentido := Sentido;
  FConfiguracaoCusto := ConfiguracaoCusto;
  FConfiguracoesCarregadas := ConfiguracoesCarregadas;
end;

end.