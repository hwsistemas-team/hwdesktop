unit notafiscal_class;

interface

uses
{$IFDEF VER180}
  Classes,
  Contnrs,
  DB,
  IBQuery,
  Variants;
{$ELSE}
  System.Classes,
  System.Contnrs,
  Data.DB,
  IBX.IBQuery,
  System.Variants;
{$ENDIF}

type
  TNotafiscal_class = class(TObject)
  private
    Fcod_nf                  : Integer;
    Fcod_empresa             : Integer;
    Fnatureza_nf             : string;
    Ftipo_nf                 : string;
    Fnum_nf                  : Integer;
    Fserie                   : string;
    Fcodigo_nop              : Double;
    Fdesc_natop              : string;
    Fcodigo_tr               : Integer;
    Fcod_cliente             : Integer;
    Fcod_cond_pag            : Integer;
    Fcod_vendedor            : Integer;
    Fnum_nfem                : Integer;
    Fdata_contabil           : TDateTime;
    Fdata_lanc               : TDateTime;
    Fdata_ent_saida          : TDateTime;
    Fhora_ent_saida          : TDateTime;
    Fvalor_total             : Double;
    Fvalor_prod              : Double;
    Fvalor_serv              : Double;
    Faliq_icm                : Double;
    Fbase_icm                : Double;
    Fvalor_icm               : Double;
    Fvalor_desc              : Double;
    Fvalor_desc_p            : Double;
    Fvalor_desc_s            : Double;
    Faliq_irrf               : Double;
    Faliq_iss                : Double;
    Fbase_iss                : Double;
    Fvalor_iss               : Double;
    Fbase_icmsub             : Double;
    Fvalor_icmsub            : Double;
    Fbase_ipi                : Double;
    Fvalor_ipi               : Double;
    Fvalor_frete             : Double;
    Fvalor_seguro            : Double;
    Fvalor_out_desp          : Double;
    Fvalor_desp_pf           : Double;
    Fvalor_acres_fin         : Double;
    Fvalor_pis               : Double;
    Fvalor_pis_st            : Double;
    Fvalor_cofins            : Double;
    Fvalor_cofins_st         : Double;
    Fbase_irrf               : Double;
    Fvalor_irrf              : Double;
    Fstatus                  : string;
    Fobs                     : TStrings;
    Ffrete_base_ipi          : string;
    Ffrete_f_nfe             : string;
    Ffrete_base_icm          : string;
    Ffreteconta_tr           : string;
    Fplaca_tr                : string;
    Fuf_placa_tr             : string;
    Fqtde_volumes_tr         : Integer;
    Fespecie_tr              : string;
    Fmarca_tr                : string;
    Fnumero_tr               : string;
    Fcrt                     : string;
    Fresultado_envio         : string;
    Fdata_autorizacao        : TDateTime;
    Fsituacao_nfe            : string;
    Fdigest                  : string;
    Fprotocolo               : string;
    Fcodigoerro              : string;
    Fdescricaoerro           : string;
    Ftemporesposta           : Integer;
    Fhora_envio              : string;
    Ftiponfe                 : string;
    Fdanfeimpresso           : string;
    Fdatahora_envio          : TDateTime;
    Fchave_nfe               : string;
    Fsel_nfe                 : Integer;
    Fn_form_seguranca        : Integer;
    Fnum_nf_vndant           : Integer;
    Fsub_serieant            : Integer;
    Fjust_cancelamento       : string;
    Fmodelo_nf               : string;
    Fsubserie                : string;
    Fcom_prod                : string;
    Fcom_serv                : string;
    Finutilnfant             : string;
    Femissao_propria         : string;
    Fnum_ped                 : Integer;
    Fantec_trib              : string;
    Fdevolucao               : string;
    Fbenef_fiscal            : string;
    Fconf_ent                : string;
    Ftp_nf                   : string;
    Fda                      : string;
    Fmnf                     : string;
    Fcod_usuario             : Integer;
    Fextemporaneo            : string;
    Ftipo_emissao            : string;
    Fnum_nf_emt              : Integer;
    Fserie_emt               : string;
    Fcod_nf_ref              : Integer;
    Fnum_nf_compl            : Integer;
    Fserie_compl             : string;
    Ftipo_desconto           : string;
    Fpeso_b                  : Double;
    Fpeso_l                  : Double;
    Fn_comando               : Integer;
    Fativo                   : Integer;
    Fcod_cons                : string;
    Fvl_forn                 : Double;
    Fvl_terc                 : Double;
    Ftp_ligacao              : Integer;
    Fcod_grupo_tensao        : string;
    Fcst_despesa             : string;
    Fvl_serv                 : Double;
    Fvl_serv_nt              : Double;
    Ftp_assinante            : string;
    Fdados_interesse_fisco   : TStrings;
    Fdados_lancamento_fiscal : TStrings;
    Fnfe_cmsg                : Integer;
    Fnfe_xmsg                : string;
    Fnfe_dhcont              : TDateTime;
    Fnfe_xjust               : string;
    Fnfe_dpec_cstat          : Integer;
    Fnfe_dpec_xmotivo        : string;
    Fnfe_dpec_nregdpec       : string;
    Faliq_icm_simples        : Double;
    Fbase_icm_simples        : Double;
    Fvalor_icm_simples       : Double;
    Finscricao_substituto    : string;
    Fcnae_fiscal             : string;
    Fim_emp                  : string;
    Fnum_gerado              : string;
    Fn_caixa                 : Integer;
    Finf_corpo_v             : TStrings;
    Fnped                    : Integer;
    Ftipo_ped                : string;
    Flote_nfe                : Integer;
    Fipi_base_icm            : string;
    Fconf_piscofins          : string;
    Fcomplementar_ent        : string;
    Ftem_piscofins_st        : string;
    Fadd_piscofins_st_totalnf: string;
    Fvalor_ii                : Double;
    Fpath_xml_import         : string;
    Fcod_carga               : Integer;
    Fcod_devolucao           : Integer;
    Fcod_nf_rem_vfe          : Integer;
    Fnfe_recibo              : string;
    Fstat_nferecibo          : string;
    Fufembarq                : string;
    Fxlocembarq              : string;
    Fsem_serie               : string;
    Fconsumidor_final        : string;
    Fverificar_mud_cfop      : string;
    Fvtottrib                : Double;
    Fcod_nf_transf           : Integer;
    Fcod_emp_transf          : Integer;
    Fdup_xml_entrada         : TStrings;
    Fcod_producao_mp         : Integer;
    Fsomenserv               : string;
    Fmod_des_bh              : string;
    Fchave_nfse              : string;
    Fmotivo_nao_retencao     : string;
    Ftipo_rec_issqn          : string;
    Flocal_incidencia        : Integer;
    Fid_modelo21             : string;
    Flote_conferencia        : Integer;
    Fhora_emissao            : string;
    Fnfe_indpres             : string;
    Fnfe_iddest              : string;
    Fxlocdespacho            : string;
    Fdata_estoque            : TDateTime;
    Fvfcpufdest              : Double;
    Fvicmsufdest             : Double;
    Fvicmsufremet            : Double;
    Fnfe_indiedest           : Integer;
    Ftpimp                   : Integer;
    Fxml_nfe                 : TStrings;
    Fcnfe                    : Integer;
    Ffcp_vfcp                : Double;
    Ffcp_vfcpst              : Double;
    Ffcp_vfcpstret           : Double;
    Fipi_vipidevol           : Double;
    Fnome_cliente            : string;
    Frazao                   : string;
    Fcpfcgc                  : string;
    Fdest_idestrangeiro      : string;
    Fdest_isuf               : string;
    Fdest_im                 : string;
    Fdest_email              : string;
    Fdest_xlgr               : string;
    Fdest_nro                : string;
    Fdest_xcpl               : string;
    Fdest_xbairro            : string;
    Fdest_cmun               : Integer;
    Fdest_xmun               : string;
    Fdest_uf                 : string;
    Fdest_cep                : string;
    Fdest_cpais              : Integer;
    Fdest_xpais              : string;
    Fdest_fone               : string;
    Finsc_est                : string;
    Fdest_seqid              : Integer;
    Fpag_vtroco              : Double;
    Ffat_nfat                : string;
    Ffat_vorig               : Double;
    Ffat_vdesc               : Double;
    Ffat_vliq                : Double;
    Fnfe_versao              : string;
    Fnfe_tpemis              : string;
    Fnfe_tpamb               : string;
    Ftr_rntc                 : string;
    Fnfe_cstat               : Integer;
    Fobs_bol1                : string;
    Fcl_clultimacompra       : string;
    Fcl_status_f             : string;
    Flote_fat                : Integer;
    Fid_ajuste               : Integer;
    Fvicmdeson               : Double;
    Ffinalidadeid            : Integer;
    Ftipo_seguro             : string;
    Ftipo_outdesp            : string;
    Ftipo_frete              : string;
    Fcl_gerar_pontos         : string;
    Ftotais_com_deson        : string;
    Fimport_xml              : string;
    Fefdrestcomplicms_id     : Integer;
    Findintermed             : string;
    Finfintermed_cnpj        : string;
    Finfintermed_idcadinttran: string;
    Fconf_bc                 : TStrings;
    Fvpisdeson               : Double;
    Fvcofinsdeson            : Double;
    Fconf_isuf               : string;
    Fcompra_xnemp            : string;
    Fcompra_xped             : string;
    Fcompra_xcont            : string;
    Ftipo_desppf             : string;
    Fvretpis                 : Double;
    Fvretcofins              : Double;
    Fvretcsll                : Double;
    Fvbcretprev              : Double;
    Fvretprev                : Double;
    Fqbcmono                 : Double;
    Fvicmsmono               : Double;
    Fqbcmonoreten            : Double;
    Fvicmsmonoreten          : Double;
    Fqbcmonoret              : Double;
    Fvicmsmonoret            : Double;
    Fret_fed                 : Integer;
    Fcod_cli_ped             : Integer;
    Fop_interna_id           : string;
    Fcmunfg                  : Integer;
    Fcmunfgibs               : Integer;
    Fdpreventrega            : TDateTime;
    Fvnftot                  : Double;
    Fvbcibscbs               : Double;
    Fibsuf_vdif              : Double;
    Fibsuf_vdevtrib          : Double;
    Fvibsuf                  : Double;
    Fibsmun_vdif             : Double;
    Fibsmun_vdevtrib         : Double;
    Fvibsmun                 : Double;
    Fvibs                    : Double;
    Fibs_vcredpres           : Double;
    Fibs_vcredprescondsus    : Double;
    Fcbs_vdif                : Double;
    Fcbs_vdevtrib            : Double;
    Fvcbs                    : Double;
    Fcbs_vcredpres           : Double;
    Fcbs_vcredprescondsus    : Double;
    Fvibsmono                : Double;
    Fvcbsmono                : Double;
    Fvibsmonoreten           : Double;
    Fvcbsmonoreten           : Double;
    Fvibsmonoret             : Double;
    Fvcbsmonoret             : Double;
    Fvibsestcred             : Double;
    Fvcbsestcred             : Double;
    Fvis                     : Double;
    Fcindop                  : string;
    Ftpregimeibscbs          : Variant;
    Ftpnfcredito             : Variant;
    Ftpnfdebito              : Variant;
    Fvibssn                  : Variant;
    Fvcbssn                  : Variant;
    Fpc_corte_sit            : Variant;
  public
    constructor Create;
    destructor Destroy; override;

    procedure SetValuesFrom(ADataSet: TDataSet; AcheckFields: Boolean = False); virtual;

    function SetValuesInParams(ADataSet: TIBQuery; AcheckParams: Boolean = False): TIBQuery;

    class function GetFieldsSql(Aalias: string = ''): string;

    property cod_nf                  : Integer   read Fcod_nf                   write Fcod_nf;
    property cod_empresa             : Integer   read Fcod_empresa              write Fcod_empresa;
    property natureza_nf             : string    read Fnatureza_nf              write Fnatureza_nf;
    property tipo_nf                 : string    read Ftipo_nf                  write Ftipo_nf;
    property num_nf                  : Integer   read Fnum_nf                   write Fnum_nf;
    property serie                   : string    read Fserie                    write Fserie;
    property codigo_nop              : Double    read Fcodigo_nop               write Fcodigo_nop;
    property desc_natop              : string    read Fdesc_natop               write Fdesc_natop;
    property codigo_tr               : Integer   read Fcodigo_tr                write Fcodigo_tr;
    property cod_cliente             : Integer   read Fcod_cliente              write Fcod_cliente;
    property cod_cond_pag            : Integer   read Fcod_cond_pag             write Fcod_cond_pag;
    property cod_vendedor            : Integer   read Fcod_vendedor             write Fcod_vendedor;
    property num_nfem                : Integer   read Fnum_nfem                 write Fnum_nfem;
    property data_contabil           : TDateTime read Fdata_contabil            write Fdata_contabil;
    property data_lanc               : TDateTime read Fdata_lanc                write Fdata_lanc;
    property data_ent_saida          : TDateTime read Fdata_ent_saida           write Fdata_ent_saida;
    property hora_ent_saida          : TDateTime read Fhora_ent_saida           write Fhora_ent_saida;
    property valor_total             : Double    read Fvalor_total              write Fvalor_total;
    property valor_prod              : Double    read Fvalor_prod               write Fvalor_prod;
    property valor_serv              : Double    read Fvalor_serv               write Fvalor_serv;
    property aliq_icm                : Double    read Faliq_icm                 write Faliq_icm;
    property base_icm                : Double    read Fbase_icm                 write Fbase_icm;
    property valor_icm               : Double    read Fvalor_icm                write Fvalor_icm;
    property valor_desc              : Double    read Fvalor_desc               write Fvalor_desc;
    property valor_desc_p            : Double    read Fvalor_desc_p             write Fvalor_desc_p;
    property valor_desc_s            : Double    read Fvalor_desc_s             write Fvalor_desc_s;
    property aliq_irrf               : Double    read Faliq_irrf                write Faliq_irrf;
    property aliq_iss                : Double    read Faliq_iss                 write Faliq_iss;
    property base_iss                : Double    read Fbase_iss                 write Fbase_iss;
    property valor_iss               : Double    read Fvalor_iss                write Fvalor_iss;
    property base_icmsub             : Double    read Fbase_icmsub              write Fbase_icmsub;
    property valor_icmsub            : Double    read Fvalor_icmsub             write Fvalor_icmsub;
    property base_ipi                : Double    read Fbase_ipi                 write Fbase_ipi;
    property valor_ipi               : Double    read Fvalor_ipi                write Fvalor_ipi;
    property valor_frete             : Double    read Fvalor_frete              write Fvalor_frete;
    property valor_seguro            : Double    read Fvalor_seguro             write Fvalor_seguro;
    property valor_out_desp          : Double    read Fvalor_out_desp           write Fvalor_out_desp;
    property valor_desp_pf           : Double    read Fvalor_desp_pf            write Fvalor_desp_pf;
    property valor_acres_fin         : Double    read Fvalor_acres_fin          write Fvalor_acres_fin;
    property valor_pis               : Double    read Fvalor_pis                write Fvalor_pis;
    property valor_pis_st            : Double    read Fvalor_pis_st             write Fvalor_pis_st;
    property valor_cofins            : Double    read Fvalor_cofins             write Fvalor_cofins;
    property valor_cofins_st         : Double    read Fvalor_cofins_st          write Fvalor_cofins_st;
    property base_irrf               : Double    read Fbase_irrf                write Fbase_irrf;
    property valor_irrf              : Double    read Fvalor_irrf               write Fvalor_irrf;
    property status                  : string    read Fstatus                   write Fstatus;
    property obs                     : TStrings  read Fobs                      write Fobs;
    property frete_base_ipi          : string    read Ffrete_base_ipi           write Ffrete_base_ipi;
    property frete_f_nfe             : string    read Ffrete_f_nfe              write Ffrete_f_nfe;
    property frete_base_icm          : string    read Ffrete_base_icm           write Ffrete_base_icm;
    property freteconta_tr           : string    read Ffreteconta_tr            write Ffreteconta_tr;
    property placa_tr                : string    read Fplaca_tr                 write Fplaca_tr;
    property uf_placa_tr             : string    read Fuf_placa_tr              write Fuf_placa_tr;
    property qtde_volumes_tr         : Integer   read Fqtde_volumes_tr          write Fqtde_volumes_tr;
    property especie_tr              : string    read Fespecie_tr               write Fespecie_tr;
    property marca_tr                : string    read Fmarca_tr                 write Fmarca_tr;
    property numero_tr               : string    read Fnumero_tr                write Fnumero_tr;
    property crt                     : string    read Fcrt                      write Fcrt;
    property resultado_envio         : string    read Fresultado_envio          write Fresultado_envio;
    property data_autorizacao        : TDateTime read Fdata_autorizacao         write Fdata_autorizacao;
    property situacao_nfe            : string    read Fsituacao_nfe             write Fsituacao_nfe;
    property digest                  : string    read Fdigest                   write Fdigest;
    property protocolo               : string    read Fprotocolo                write Fprotocolo;
    property codigoerro              : string    read Fcodigoerro               write Fcodigoerro;
    property descricaoerro           : string    read Fdescricaoerro            write Fdescricaoerro;
    property temporesposta           : Integer   read Ftemporesposta            write Ftemporesposta;
    property hora_envio              : string    read Fhora_envio               write Fhora_envio;
    property tiponfe                 : string    read Ftiponfe                  write Ftiponfe;
    property danfeimpresso           : string    read Fdanfeimpresso            write Fdanfeimpresso;
    property datahora_envio          : TDateTime read Fdatahora_envio           write Fdatahora_envio;
    property chave_nfe               : string    read Fchave_nfe                write Fchave_nfe;
    property sel_nfe                 : Integer   read Fsel_nfe                  write Fsel_nfe;
    property n_form_seguranca        : Integer   read Fn_form_seguranca         write Fn_form_seguranca;
    property num_nf_vndant           : Integer   read Fnum_nf_vndant            write Fnum_nf_vndant;
    property sub_serieant            : Integer   read Fsub_serieant             write Fsub_serieant;
    property just_cancelamento       : string    read Fjust_cancelamento        write Fjust_cancelamento;
    property modelo_nf               : string    read Fmodelo_nf                write Fmodelo_nf;
    property subserie                : string    read Fsubserie                 write Fsubserie;
    property com_prod                : string    read Fcom_prod                 write Fcom_prod;
    property com_serv                : string    read Fcom_serv                 write Fcom_serv;
    property inutilnfant             : string    read Finutilnfant              write Finutilnfant;
    property emissao_propria         : string    read Femissao_propria          write Femissao_propria;
    property num_ped                 : Integer   read Fnum_ped                  write Fnum_ped;
    property antec_trib              : string    read Fantec_trib               write Fantec_trib;
    property devolucao               : string    read Fdevolucao                write Fdevolucao;
    property benef_fiscal            : string    read Fbenef_fiscal             write Fbenef_fiscal;
    property conf_ent                : string    read Fconf_ent                 write Fconf_ent;
    property tp_nf                   : string    read Ftp_nf                    write Ftp_nf;
    property da                      : string    read Fda                       write Fda;
    property mnf                     : string    read Fmnf                      write Fmnf;
    property cod_usuario             : Integer   read Fcod_usuario              write Fcod_usuario;
    property extemporaneo            : string    read Fextemporaneo             write Fextemporaneo;
    property tipo_emissao            : string    read Ftipo_emissao             write Ftipo_emissao;
    property num_nf_emt              : Integer   read Fnum_nf_emt               write Fnum_nf_emt;
    property serie_emt               : string    read Fserie_emt                write Fserie_emt;
    property cod_nf_ref              : Integer   read Fcod_nf_ref               write Fcod_nf_ref;
    property num_nf_compl            : Integer   read Fnum_nf_compl             write Fnum_nf_compl;
    property serie_compl             : string    read Fserie_compl              write Fserie_compl;
    property tipo_desconto           : string    read Ftipo_desconto            write Ftipo_desconto;
    property peso_b                  : Double    read Fpeso_b                   write Fpeso_b;
    property peso_l                  : Double    read Fpeso_l                   write Fpeso_l;
    property n_comando               : Integer   read Fn_comando                write Fn_comando;
    property ativo                   : Integer   read Fativo                    write Fativo;
    property cod_cons                : string    read Fcod_cons                 write Fcod_cons;
    property vl_forn                 : Double    read Fvl_forn                  write Fvl_forn;
    property vl_terc                 : Double    read Fvl_terc                  write Fvl_terc;
    property tp_ligacao              : Integer   read Ftp_ligacao               write Ftp_ligacao;
    property cod_grupo_tensao        : string    read Fcod_grupo_tensao         write Fcod_grupo_tensao;
    property cst_despesa             : string    read Fcst_despesa              write Fcst_despesa;
    property vl_serv                 : Double    read Fvl_serv                  write Fvl_serv;
    property vl_serv_nt              : Double    read Fvl_serv_nt               write Fvl_serv_nt;
    property tp_assinante            : string    read Ftp_assinante             write Ftp_assinante;
    property dados_interesse_fisco   : TStrings  read Fdados_interesse_fisco    write Fdados_interesse_fisco;
    property dados_lancamento_fiscal : TStrings  read Fdados_lancamento_fiscal  write Fdados_lancamento_fiscal;
    property nfe_cmsg                : Integer   read Fnfe_cmsg                 write Fnfe_cmsg;
    property nfe_xmsg                : string    read Fnfe_xmsg                 write Fnfe_xmsg;
    property nfe_dhcont              : TDateTime read Fnfe_dhcont               write Fnfe_dhcont;
    property nfe_xjust               : string    read Fnfe_xjust                write Fnfe_xjust;
    property nfe_dpec_cstat          : Integer   read Fnfe_dpec_cstat           write Fnfe_dpec_cstat;
    property nfe_dpec_xmotivo        : string    read Fnfe_dpec_xmotivo         write Fnfe_dpec_xmotivo;
    property nfe_dpec_nregdpec       : string    read Fnfe_dpec_nregdpec        write Fnfe_dpec_nregdpec;
    property aliq_icm_simples        : Double    read Faliq_icm_simples         write Faliq_icm_simples;
    property base_icm_simples        : Double    read Fbase_icm_simples         write Fbase_icm_simples;
    property valor_icm_simples       : Double    read Fvalor_icm_simples        write Fvalor_icm_simples;
    property inscricao_substituto    : string    read Finscricao_substituto     write Finscricao_substituto;
    property cnae_fiscal             : string    read Fcnae_fiscal              write Fcnae_fiscal;
    property im_emp                  : string    read Fim_emp                   write Fim_emp;
    property num_gerado              : string    read Fnum_gerado               write Fnum_gerado;
    property n_caixa                 : Integer   read Fn_caixa                  write Fn_caixa;
    property inf_corpo_v             : TStrings  read Finf_corpo_v              write Finf_corpo_v;
    property nped                    : Integer   read Fnped                     write Fnped;
    property tipo_ped                : string    read Ftipo_ped                 write Ftipo_ped;
    property lote_nfe                : Integer   read Flote_nfe                 write Flote_nfe;
    property ipi_base_icm            : string    read Fipi_base_icm             write Fipi_base_icm;
    property conf_piscofins          : string    read Fconf_piscofins           write Fconf_piscofins;
    property complementar_ent        : string    read Fcomplementar_ent         write Fcomplementar_ent;
    property tem_piscofins_st        : string    read Ftem_piscofins_st         write Ftem_piscofins_st;
    property add_piscofins_st_totalnf: string    read Fadd_piscofins_st_totalnf write Fadd_piscofins_st_totalnf;
    property valor_ii                : Double    read Fvalor_ii                 write Fvalor_ii;
    property path_xml_import         : string    read Fpath_xml_import          write Fpath_xml_import;
    property cod_carga               : Integer   read Fcod_carga                write Fcod_carga;
    property cod_devolucao           : Integer   read Fcod_devolucao            write Fcod_devolucao;
    property cod_nf_rem_vfe          : Integer   read Fcod_nf_rem_vfe           write Fcod_nf_rem_vfe;
    property nfe_recibo              : string    read Fnfe_recibo               write Fnfe_recibo;
    property stat_nferecibo          : string    read Fstat_nferecibo           write Fstat_nferecibo;
    property ufembarq                : string    read Fufembarq                 write Fufembarq;
    property xlocembarq              : string    read Fxlocembarq               write Fxlocembarq;
    property sem_serie               : string    read Fsem_serie                write Fsem_serie;
    property consumidor_final        : string    read Fconsumidor_final         write Fconsumidor_final;
    property verificar_mud_cfop      : string    read Fverificar_mud_cfop       write Fverificar_mud_cfop;
    property vtottrib                : Double    read Fvtottrib                 write Fvtottrib;
    property cod_nf_transf           : Integer   read Fcod_nf_transf            write Fcod_nf_transf;
    property cod_emp_transf          : Integer   read Fcod_emp_transf           write Fcod_emp_transf;
    property dup_xml_entrada         : TStrings  read Fdup_xml_entrada          write Fdup_xml_entrada;
    property cod_producao_mp         : Integer   read Fcod_producao_mp          write Fcod_producao_mp;
    property somenserv               : string    read Fsomenserv                write Fsomenserv;
    property mod_des_bh              : string    read Fmod_des_bh               write Fmod_des_bh;
    property chave_nfse              : string    read Fchave_nfse               write Fchave_nfse;
    property motivo_nao_retencao     : string    read Fmotivo_nao_retencao      write Fmotivo_nao_retencao;
    property tipo_rec_issqn          : string    read Ftipo_rec_issqn           write Ftipo_rec_issqn;
    property local_incidencia        : Integer   read Flocal_incidencia         write Flocal_incidencia;
    property id_modelo21             : string    read Fid_modelo21              write Fid_modelo21;
    property lote_conferencia        : Integer   read Flote_conferencia         write Flote_conferencia;
    property hora_emissao            : string    read Fhora_emissao             write Fhora_emissao;
    property nfe_indpres             : string    read Fnfe_indpres              write Fnfe_indpres;
    property nfe_iddest              : string    read Fnfe_iddest               write Fnfe_iddest;
    property xlocdespacho            : string    read Fxlocdespacho             write Fxlocdespacho;
    property data_estoque            : TDateTime read Fdata_estoque             write Fdata_estoque;
    property vfcpufdest              : Double    read Fvfcpufdest               write Fvfcpufdest;
    property vicmsufdest             : Double    read Fvicmsufdest              write Fvicmsufdest;
    property vicmsufremet            : Double    read Fvicmsufremet             write Fvicmsufremet;
    property nfe_indiedest           : Integer   read Fnfe_indiedest            write Fnfe_indiedest;
    property tpimp                   : Integer   read Ftpimp                    write Ftpimp;
    property xml_nfe                 : TStrings  read Fxml_nfe                  write Fxml_nfe;
    property cnfe                    : Integer   read Fcnfe                     write Fcnfe;
    property fcp_vfcp                : Double    read Ffcp_vfcp                 write Ffcp_vfcp;
    property fcp_vfcpst              : Double    read Ffcp_vfcpst               write Ffcp_vfcpst;
    property fcp_vfcpstret           : Double    read Ffcp_vfcpstret            write Ffcp_vfcpstret;
    property ipi_vipidevol           : Double    read Fipi_vipidevol            write Fipi_vipidevol;
    property nome_cliente            : string    read Fnome_cliente             write Fnome_cliente;
    property razao                   : string    read Frazao                    write Frazao;
    property cpfcgc                  : string    read Fcpfcgc                   write Fcpfcgc;
    property dest_idestrangeiro      : string    read Fdest_idestrangeiro       write Fdest_idestrangeiro;
    property dest_isuf               : string    read Fdest_isuf                write Fdest_isuf;
    property dest_im                 : string    read Fdest_im                  write Fdest_im;
    property dest_email              : string    read Fdest_email               write Fdest_email;
    property dest_xlgr               : string    read Fdest_xlgr                write Fdest_xlgr;
    property dest_nro                : string    read Fdest_nro                 write Fdest_nro;
    property dest_xcpl               : string    read Fdest_xcpl                write Fdest_xcpl;
    property dest_xbairro            : string    read Fdest_xbairro             write Fdest_xbairro;
    property dest_cmun               : Integer   read Fdest_cmun                write Fdest_cmun;
    property dest_xmun               : string    read Fdest_xmun                write Fdest_xmun;
    property dest_uf                 : string    read Fdest_uf                  write Fdest_uf;
    property dest_cep                : string    read Fdest_cep                 write Fdest_cep;
    property dest_cpais              : Integer   read Fdest_cpais               write Fdest_cpais;
    property dest_xpais              : string    read Fdest_xpais               write Fdest_xpais;
    property dest_fone               : string    read Fdest_fone                write Fdest_fone;
    property insc_est                : string    read Finsc_est                 write Finsc_est;
    property dest_seqid              : Integer   read Fdest_seqid               write Fdest_seqid;
    property pag_vtroco              : Double    read Fpag_vtroco               write Fpag_vtroco;
    property fat_nfat                : string    read Ffat_nfat                 write Ffat_nfat;
    property fat_vorig               : Double    read Ffat_vorig                write Ffat_vorig;
    property fat_vdesc               : Double    read Ffat_vdesc                write Ffat_vdesc;
    property fat_vliq                : Double    read Ffat_vliq                 write Ffat_vliq;
    property nfe_versao              : string    read Fnfe_versao               write Fnfe_versao;
    property nfe_tpemis              : string    read Fnfe_tpemis               write Fnfe_tpemis;
    property nfe_tpamb               : string    read Fnfe_tpamb                write Fnfe_tpamb;
    property tr_rntc                 : string    read Ftr_rntc                  write Ftr_rntc;
    property nfe_cstat               : Integer   read Fnfe_cstat                write Fnfe_cstat;
    property obs_bol1                : string    read Fobs_bol1                 write Fobs_bol1;
    property cl_clultimacompra       : string    read Fcl_clultimacompra        write Fcl_clultimacompra;
    property cl_status_f             : string    read Fcl_status_f              write Fcl_status_f;
    property lote_fat                : Integer   read Flote_fat                 write Flote_fat;
    property id_ajuste               : Integer   read Fid_ajuste                write Fid_ajuste;
    property vicmdeson               : Double    read Fvicmdeson                write Fvicmdeson;
    property finalidadeid            : Integer   read Ffinalidadeid             write Ffinalidadeid;
    property tipo_seguro             : string    read Ftipo_seguro              write Ftipo_seguro;
    property tipo_outdesp            : string    read Ftipo_outdesp             write Ftipo_outdesp;
    property tipo_frete              : string    read Ftipo_frete               write Ftipo_frete;
    property cl_gerar_pontos         : string    read Fcl_gerar_pontos          write Fcl_gerar_pontos;
    property totais_com_deson        : string    read Ftotais_com_deson         write Ftotais_com_deson;
    property import_xml              : string    read Fimport_xml               write Fimport_xml;
    property efdrestcomplicms_id     : Integer   read Fefdrestcomplicms_id      write Fefdrestcomplicms_id;
    property indintermed             : string    read Findintermed              write Findintermed;
    property infintermed_cnpj        : string    read Finfintermed_cnpj         write Finfintermed_cnpj;
    property infintermed_idcadinttran: string    read Finfintermed_idcadinttran write Finfintermed_idcadinttran;
    property conf_bc                 : TStrings  read Fconf_bc                  write Fconf_bc;
    property vpisdeson               : Double    read Fvpisdeson                write Fvpisdeson;
    property vcofinsdeson            : Double    read Fvcofinsdeson             write Fvcofinsdeson;
    property conf_isuf               : string    read Fconf_isuf                write Fconf_isuf;
    property compra_xnemp            : string    read Fcompra_xnemp             write Fcompra_xnemp;
    property compra_xped             : string    read Fcompra_xped              write Fcompra_xped;
    property compra_xcont            : string    read Fcompra_xcont             write Fcompra_xcont;
    property tipo_desppf             : string    read Ftipo_desppf              write Ftipo_desppf;
    property vretpis                 : Double    read Fvretpis                  write Fvretpis;
    property vretcofins              : Double    read Fvretcofins               write Fvretcofins;
    property vretcsll                : Double    read Fvretcsll                 write Fvretcsll;
    property vbcretprev              : Double    read Fvbcretprev               write Fvbcretprev;
    property vretprev                : Double    read Fvretprev                 write Fvretprev;
    property qbcmono                 : Double    read Fqbcmono                  write Fqbcmono;
    property vicmsmono               : Double    read Fvicmsmono                write Fvicmsmono;
    property qbcmonoreten            : Double    read Fqbcmonoreten             write Fqbcmonoreten;
    property vicmsmonoreten          : Double    read Fvicmsmonoreten           write Fvicmsmonoreten;
    property qbcmonoret              : Double    read Fqbcmonoret               write Fqbcmonoret;
    property vicmsmonoret            : Double    read Fvicmsmonoret             write Fvicmsmonoret;
    property ret_fed                 : Integer   read Fret_fed                  write Fret_fed;
    property cod_cli_ped             : Integer   read Fcod_cli_ped              write Fcod_cli_ped;
    property op_interna_id           : string    read Fop_interna_id            write Fop_interna_id;
    property cmunfg                  : Integer   read Fcmunfg                   write Fcmunfg;
    property cmunfgibs               : Integer   read Fcmunfgibs                write Fcmunfgibs;
    property dpreventrega            : TDateTime read Fdpreventrega             write Fdpreventrega;
    property vnftot                  : Double    read Fvnftot                   write Fvnftot;
    property vbcibscbs               : Double    read Fvbcibscbs                write Fvbcibscbs;
    property ibsuf_vdif              : Double    read Fibsuf_vdif               write Fibsuf_vdif;
    property ibsuf_vdevtrib          : Double    read Fibsuf_vdevtrib           write Fibsuf_vdevtrib;
    property vibsuf                  : Double    read Fvibsuf                   write Fvibsuf;
    property ibsmun_vdif             : Double    read Fibsmun_vdif              write Fibsmun_vdif;
    property ibsmun_vdevtrib         : Double    read Fibsmun_vdevtrib          write Fibsmun_vdevtrib;
    property vibsmun                 : Double    read Fvibsmun                  write Fvibsmun;
    property vibs                    : Double    read Fvibs                     write Fvibs;
    property ibs_vcredpres           : Double    read Fibs_vcredpres            write Fibs_vcredpres;
    property ibs_vcredprescondsus    : Double    read Fibs_vcredprescondsus     write Fibs_vcredprescondsus;
    property cbs_vdif                : Double    read Fcbs_vdif                 write Fcbs_vdif;
    property cbs_vdevtrib            : Double    read Fcbs_vdevtrib             write Fcbs_vdevtrib;
    property vcbs                    : Double    read Fvcbs                     write Fvcbs;
    property cbs_vcredpres           : Double    read Fcbs_vcredpres            write Fcbs_vcredpres;
    property cbs_vcredprescondsus    : Double    read Fcbs_vcredprescondsus     write Fcbs_vcredprescondsus;
    property vibsmono                : Double    read Fvibsmono                 write Fvibsmono;
    property vcbsmono                : Double    read Fvcbsmono                 write Fvcbsmono;
    property vibsmonoreten           : Double    read Fvibsmonoreten            write Fvibsmonoreten;
    property vcbsmonoreten           : Double    read Fvcbsmonoreten            write Fvcbsmonoreten;
    property vibsmonoret             : Double    read Fvibsmonoret              write Fvibsmonoret;
    property vcbsmonoret             : Double    read Fvcbsmonoret              write Fvcbsmonoret;
    property vibsestcred             : Double    read Fvibsestcred              write Fvibsestcred;
    property vcbsestcred             : Double    read Fvcbsestcred              write Fvcbsestcred;
    property vis                     : Double    read Fvis                      write Fvis;
    property cindop                  : string    read Fcindop                   write Fcindop;
    property tpregimeibscbs          : Variant   read Ftpregimeibscbs           write Ftpregimeibscbs;
    property tpnfcredito             : Variant   read Ftpnfcredito              write Ftpnfcredito;
    property tpnfdebito              : Variant   read Ftpnfdebito               write Ftpnfdebito;
    property vibssn                  : Variant   read Fvibssn                   write Fvibssn;
    property vcbssn                  : Variant   read Fvcbssn                   write Fvcbssn;
    property pc_corte_sit            : Variant   read Fpc_corte_sit            write Fpc_corte_sit;
  end;

  TNotafiscal_classList = class(TObjectList)
  private
    function GetItem(Index: Integer): TNotafiscal_class;
    procedure SetItem(Index: Integer; const Value: TNotafiscal_class);
  public
    function New: TNotafiscal_class;
    procedure SetValuesFrom(ADataSet: TDataSet; AcheckFields: Boolean = False); virtual;

    property Items[Index: Integer]: TNotafiscal_class read GetItem write SetItem;
  end;

implementation

uses
{$IFDEF VER180}
  SysUtils;
{$ELSE}
  System.SysUtils;
{$ENDIF}

{ TNotafiscal_class }

constructor TNotafiscal_class.Create;
begin
  Fobs                     := TStringList.Create;
  Fativo                   := 1;
  Fdados_interesse_fisco   := TStringList.Create;
  Fdados_lancamento_fiscal := TStringList.Create;
  Finf_corpo_v             := TStringList.Create;
  Fdup_xml_entrada         := TStringList.Create;
  Fxml_nfe                 := TStringList.Create;
  Fconf_bc                 := TStringList.Create;
  Ftpregimeibscbs          := Null;
  Ftpnfcredito             := Null;
  Ftpnfdebito              := Null;
  Fvibssn                  := Null;
  Fvcbssn                  := Null;
  Fpc_corte_sit            := Null;
end;

destructor TNotafiscal_class.Destroy;
begin
  if Assigned(Fobs) then
    FreeAndNil(Fobs);
  if Assigned(Fdados_interesse_fisco) then
    FreeAndNil(Fdados_interesse_fisco);
  if Assigned(Fdados_lancamento_fiscal) then
    FreeAndNil(Fdados_lancamento_fiscal);
  if Assigned(Finf_corpo_v) then
    FreeAndNil(Finf_corpo_v);
  if Assigned(Fdup_xml_entrada) then
    FreeAndNil(Fdup_xml_entrada);
  if Assigned(Fxml_nfe) then
    FreeAndNil(Fxml_nfe);
  if Assigned(Fconf_bc) then
    FreeAndNil(Fconf_bc);
  inherited;
end;

class function TNotafiscal_class.GetFieldsSql(Aalias: string): string;
begin
  Result := '@cod_nf, @cod_empresa, @natureza_nf, @tipo_nf, @num_nf, @serie, @codigo_nop, @desc_natop, @codigo_tr,' +
            ' @cod_cliente, @cod_cond_pag, @cod_vendedor, @num_nfem, @data_contabil, @data_lanc, @data_ent_saida,' +
            ' @hora_ent_saida, @valor_total, @valor_prod, @valor_serv, @aliq_icm, @base_icm, @valor_icm, @valor_desc,' +
            ' @valor_desc_p, @valor_desc_s, @aliq_irrf, @aliq_iss, @base_iss, @valor_iss, @base_icmsub, @valor_icmsub,' +
            ' @base_ipi, @valor_ipi, @valor_frete, @valor_seguro, @valor_out_desp, @valor_desp_pf, @valor_acres_fin,' +
            ' @valor_pis, @valor_pis_st, @valor_cofins, @valor_cofins_st, @base_irrf, @valor_irrf, @status, @obs,' +
            ' @frete_base_ipi, @frete_f_nfe, @frete_base_icm, @freteconta_tr, @placa_tr, @uf_placa_tr, @qtde_volumes_tr,' +
            ' @especie_tr, @marca_tr, @numero_tr, @crt, @resultado_envio, @data_autorizacao, @situacao_nfe, @digest,' +
            ' @protocolo, @codigoerro, @descricaoerro, @temporesposta, @hora_envio, @tiponfe, @danfeimpresso,' +
            ' @datahora_envio, @chave_nfe, @sel_nfe, @n_form_seguranca, @num_nf_vndant, @sub_serieant, @just_cancelamento,' +
            ' @modelo_nf, @subserie, @com_prod, @com_serv, @inutilnfant, @emissao_propria, @num_ped, @antec_trib,' +
            ' @devolucao, @benef_fiscal, @conf_ent, @tp_nf, @da, @mnf, @cod_usuario, @extemporaneo, @tipo_emissao,' +
            ' @num_nf_emt, @serie_emt, @cod_nf_ref, @num_nf_compl, @serie_compl, @tipo_desconto, @peso_b, @peso_l,' +
            ' @n_comando, @ativo, @cod_cons, @vl_forn, @vl_terc, @tp_ligacao, @cod_grupo_tensao, @cst_despesa, @vl_serv,' +
            ' @vl_serv_nt, @tp_assinante, @dados_interesse_fisco, @dados_lancamento_fiscal, @nfe_cmsg, @nfe_xmsg,' +
            ' @nfe_dhcont, @nfe_xjust, @nfe_dpec_cstat, @nfe_dpec_xmotivo, @nfe_dpec_nregdpec, @aliq_icm_simples,' +
            ' @base_icm_simples, @valor_icm_simples, @inscricao_substituto, @cnae_fiscal, @im_emp, @num_gerado, @n_caixa,' +
            ' @inf_corpo_v, @nped, @tipo_ped, @lote_nfe, @ipi_base_icm, @conf_piscofins, @complementar_ent,' +
            ' @tem_piscofins_st, @add_piscofins_st_totalnf, @valor_ii, @path_xml_import, @cod_carga, @cod_devolucao,' +
            ' @cod_nf_rem_vfe, @nfe_recibo, @stat_nferecibo, @ufembarq, @xlocembarq, @sem_serie, @consumidor_final,' +
            ' @verificar_mud_cfop, @vtottrib, @cod_nf_transf, @cod_emp_transf, @dup_xml_entrada, @cod_producao_mp,' +
            ' @somenserv, @mod_des_bh, @chave_nfse, @motivo_nao_retencao, @tipo_rec_issqn, @local_incidencia,' +
            ' @id_modelo21, @lote_conferencia, @hora_emissao, @nfe_indpres, @nfe_iddest, @xlocdespacho, @data_estoque,' +
            ' @vfcpufdest, @vicmsufdest, @vicmsufremet, @nfe_indiedest, @xml_nfe, @cnfe, @fcp_vfcp, @fcp_vfcpst,' +
            ' @fcp_vfcpstret, @ipi_vipidevol, @nome_cliente, @razao, @cpfcgc, @dest_idestrangeiro, @dest_isuf, @dest_im,' +
            ' @dest_email, @dest_xlgr, @dest_nro, @dest_xcpl, @dest_xbairro, @dest_cmun, @dest_xmun, @dest_uf, @dest_cep,' +
            ' @dest_cpais, @dest_xpais, @dest_fone, @insc_est, @dest_seqid, @pag_vtroco, @fat_nfat, @fat_vorig,' +
            ' @fat_vdesc, @fat_vliq, @nfe_versao, @nfe_tpemis, @nfe_tpamb, @tr_rntc, @nfe_cstat, @obs_bol1,' +
            ' @cl_clultimacompra, @cl_status_f, @lote_fat, @id_ajuste, @vicmdeson, @finalidadeid, @tipo_seguro,' +
            ' @tipo_outdesp, @tipo_frete, @cl_gerar_pontos, @totais_com_deson, @import_xml, @efdrestcomplicms_id,' +
            ' @indintermed, @infintermed_cnpj, @infintermed_idcadinttran, @conf_bc, @vpisdeson, @vcofinsdeson, @conf_isuf,' +
            ' @compra_xnemp, @compra_xped, @compra_xcont, @tipo_desppf, @vretpis, @vretcofins, @vretcsll, @vbcretprev,' +
            ' @vretprev, @qbcmono, @vicmsmono, @qbcmonoreten, @vicmsmonoreten, @qbcmonoret, @vicmsmonoret, @ret_fed,' +
            ' @cod_cli_ped, @op_interna_id, @cmunfg, @cmunfgibs, @dpreventrega, @vnftot, @vbcibscbs,' +
            ' @ibsuf_vdif, @ibsuf_vdevtrib, @vibsuf, @ibsmun_vdif, @ibsmun_vdevtrib, @vibsmun, @vibs, @ibs_vcredpres,' +
            ' @ibs_vcredprescondsus, @cbs_vdif, @cbs_vdevtrib, @vcbs, @cbs_vcredpres, @cbs_vcredprescondsus, @vibsmono,' +
            ' @vcbsmono, @vibsmonoreten, @vcbsmonoreten, @vibsmonoret, @vcbsmonoret, @vibsestcred, @vcbsestcred, @vis,' +
            ' @tpimp, @cindop, @tpregimeibscbs, @tpnfcredito, @tpnfdebito, @vibssn, @vcbssn, @pc_corte_sit';
  if (Trim(Aalias) <> '') and (Trim(Aalias) <> ':') then
    Aalias := Trim(Aalias) + '.';
  Result := StringReplace(Result, '@', Aalias, [rfReplaceAll]);
end;

procedure TNotafiscal_class.SetValuesFrom(ADataSet: TDataSet; AcheckFields: Boolean);
begin
  if not AcheckFields then
  begin
    Fcod_nf                       := ADataSet.FieldByName('COD_NF').AsInteger;
    Fcod_empresa                  := ADataSet.FieldByName('COD_EMPRESA').AsInteger;
    Fnatureza_nf                  := Trim(ADataSet.FieldByName('NATUREZA_NF').AsString);
    Ftipo_nf                      := Trim(ADataSet.FieldByName('TIPO_NF').AsString);
    Fnum_nf                       := ADataSet.FieldByName('NUM_NF').AsInteger;
    Fserie                        := Trim(ADataSet.FieldByName('SERIE').AsString);
    Fcodigo_nop                   := ADataSet.FieldByName('CODIGO_NOP').AsFloat;
    Fdesc_natop                   := Trim(ADataSet.FieldByName('DESC_NATOP').AsString);
    Fcodigo_tr                    := ADataSet.FieldByName('CODIGO_TR').AsInteger;
    Fcod_cliente                  := ADataSet.FieldByName('COD_CLIENTE').AsInteger;
    Fcod_cond_pag                 := ADataSet.FieldByName('COD_COND_PAG').AsInteger;
    Fcod_vendedor                 := ADataSet.FieldByName('COD_VENDEDOR').AsInteger;
    Fnum_nfem                     := ADataSet.FieldByName('NUM_NFEM').AsInteger;
    Fdata_contabil                := ADataSet.FieldByName('DATA_CONTABIL').AsDateTime;
    Fdata_lanc                    := ADataSet.FieldByName('DATA_LANC').AsDateTime;
    Fdata_ent_saida               := ADataSet.FieldByName('DATA_ENT_SAIDA').AsDateTime;
    Fhora_ent_saida               := ADataSet.FieldByName('HORA_ENT_SAIDA').AsDateTime;
    Fvalor_total                  := ADataSet.FieldByName('VALOR_TOTAL').AsFloat;
    Fvalor_prod                   := ADataSet.FieldByName('VALOR_PROD').AsFloat;
    Fvalor_serv                   := ADataSet.FieldByName('VALOR_SERV').AsFloat;
    Faliq_icm                     := ADataSet.FieldByName('ALIQ_ICM').AsFloat;
    Fbase_icm                     := ADataSet.FieldByName('BASE_ICM').AsFloat;
    Fvalor_icm                    := ADataSet.FieldByName('VALOR_ICM').AsFloat;
    Fvalor_desc                   := ADataSet.FieldByName('VALOR_DESC').AsFloat;
    Fvalor_desc_p                 := ADataSet.FieldByName('VALOR_DESC_P').AsFloat;
    Fvalor_desc_s                 := ADataSet.FieldByName('VALOR_DESC_S').AsFloat;
    Faliq_irrf                    := ADataSet.FieldByName('ALIQ_IRRF').AsFloat;
    Faliq_iss                     := ADataSet.FieldByName('ALIQ_ISS').AsFloat;
    Fbase_iss                     := ADataSet.FieldByName('BASE_ISS').AsFloat;
    Fvalor_iss                    := ADataSet.FieldByName('VALOR_ISS').AsFloat;
    Fbase_icmsub                  := ADataSet.FieldByName('BASE_ICMSUB').AsFloat;
    Fvalor_icmsub                 := ADataSet.FieldByName('VALOR_ICMSUB').AsFloat;
    Fbase_ipi                     := ADataSet.FieldByName('BASE_IPI').AsFloat;
    Fvalor_ipi                    := ADataSet.FieldByName('VALOR_IPI').AsFloat;
    Fvalor_frete                  := ADataSet.FieldByName('VALOR_FRETE').AsFloat;
    Fvalor_seguro                 := ADataSet.FieldByName('VALOR_SEGURO').AsFloat;
    Fvalor_out_desp               := ADataSet.FieldByName('VALOR_OUT_DESP').AsFloat;
    Fvalor_desp_pf                := ADataSet.FieldByName('VALOR_DESP_PF').AsFloat;
    Fvalor_acres_fin              := ADataSet.FieldByName('VALOR_ACRES_FIN').AsFloat;
    Fvalor_pis                    := ADataSet.FieldByName('VALOR_PIS').AsFloat;
    Fvalor_pis_st                 := ADataSet.FieldByName('VALOR_PIS_ST').AsFloat;
    Fvalor_cofins                 := ADataSet.FieldByName('VALOR_COFINS').AsFloat;
    Fvalor_cofins_st              := ADataSet.FieldByName('VALOR_COFINS_ST').AsFloat;
    Fbase_irrf                    := ADataSet.FieldByName('BASE_IRRF').AsFloat;
    Fvalor_irrf                   := ADataSet.FieldByName('VALOR_IRRF').AsFloat;
    Fstatus                       := Trim(ADataSet.FieldByName('STATUS').AsString);
    Fobs.Text                     := Trim(ADataSet.FieldByName('OBS').AsString);
    Ffrete_base_ipi               := Trim(ADataSet.FieldByName('FRETE_BASE_IPI').AsString);
    Ffrete_f_nfe                  := Trim(ADataSet.FieldByName('FRETE_F_NFE').AsString);
    Ffrete_base_icm               := Trim(ADataSet.FieldByName('FRETE_BASE_ICM').AsString);
    Ffreteconta_tr                := Trim(ADataSet.FieldByName('FRETECONTA_TR').AsString);
    Fplaca_tr                     := Trim(ADataSet.FieldByName('PLACA_TR').AsString);
    Fuf_placa_tr                  := Trim(ADataSet.FieldByName('UF_PLACA_TR').AsString);
    Fqtde_volumes_tr              := ADataSet.FieldByName('QTDE_VOLUMES_TR').AsInteger;
    Fespecie_tr                   := Trim(ADataSet.FieldByName('ESPECIE_TR').AsString);
    Fmarca_tr                     := Trim(ADataSet.FieldByName('MARCA_TR').AsString);
    Fnumero_tr                    := Trim(ADataSet.FieldByName('NUMERO_TR').AsString);
    Fcrt                          := Trim(ADataSet.FieldByName('CRT').AsString);
    Fresultado_envio              := Trim(ADataSet.FieldByName('RESULTADO_ENVIO').AsString);
    Fdata_autorizacao             := ADataSet.FieldByName('DATA_AUTORIZACAO').AsDateTime;
    Fsituacao_nfe                 := Trim(ADataSet.FieldByName('SITUACAO_NFE').AsString);
    Fdigest                       := Trim(ADataSet.FieldByName('DIGEST').AsString);
    Fprotocolo                    := Trim(ADataSet.FieldByName('PROTOCOLO').AsString);
    Fcodigoerro                   := Trim(ADataSet.FieldByName('CODIGOERRO').AsString);
    Fdescricaoerro                := Trim(ADataSet.FieldByName('DESCRICAOERRO').AsString);
    Ftemporesposta                := ADataSet.FieldByName('TEMPORESPOSTA').AsInteger;
    Fhora_envio                   := Trim(ADataSet.FieldByName('HORA_ENVIO').AsString);
    Ftiponfe                      := Trim(ADataSet.FieldByName('TIPONFE').AsString);
    Fdanfeimpresso                := Trim(ADataSet.FieldByName('DANFEIMPRESSO').AsString);
    Fdatahora_envio               := ADataSet.FieldByName('DATAHORA_ENVIO').AsDateTime;
    Fchave_nfe                    := Trim(ADataSet.FieldByName('CHAVE_NFE').AsString);
    Fsel_nfe                      := ADataSet.FieldByName('SEL_NFE').AsInteger;
    Fn_form_seguranca             := ADataSet.FieldByName('N_FORM_SEGURANCA').AsInteger;
    Fnum_nf_vndant                := ADataSet.FieldByName('NUM_NF_VNDANT').AsInteger;
    Fsub_serieant                 := ADataSet.FieldByName('SUB_SERIEANT').AsInteger;
    Fjust_cancelamento            := Trim(ADataSet.FieldByName('JUST_CANCELAMENTO').AsString);
    Fmodelo_nf                    := Trim(ADataSet.FieldByName('MODELO_NF').AsString);
    Fsubserie                     := Trim(ADataSet.FieldByName('SUBSERIE').AsString);
    Fcom_prod                     := Trim(ADataSet.FieldByName('COM_PROD').AsString);
    Fcom_serv                     := Trim(ADataSet.FieldByName('COM_SERV').AsString);
    Finutilnfant                  := Trim(ADataSet.FieldByName('INUTILNFANT').AsString);
    Femissao_propria              := Trim(ADataSet.FieldByName('EMISSAO_PROPRIA').AsString);
    Fnum_ped                      := ADataSet.FieldByName('NUM_PED').AsInteger;
    Fantec_trib                   := Trim(ADataSet.FieldByName('ANTEC_TRIB').AsString);
    Fdevolucao                    := Trim(ADataSet.FieldByName('DEVOLUCAO').AsString);
    Fbenef_fiscal                 := Trim(ADataSet.FieldByName('BENEF_FISCAL').AsString);
    Fconf_ent                     := Trim(ADataSet.FieldByName('CONF_ENT').AsString);
    Ftp_nf                        := Trim(ADataSet.FieldByName('TP_NF').AsString);
    Fda                           := Trim(ADataSet.FieldByName('DA').AsString);
    Fmnf                          := Trim(ADataSet.FieldByName('MNF').AsString);
    Fcod_usuario                  := ADataSet.FieldByName('COD_USUARIO').AsInteger;
    Fextemporaneo                 := Trim(ADataSet.FieldByName('EXTEMPORANEO').AsString);
    Ftipo_emissao                 := Trim(ADataSet.FieldByName('TIPO_EMISSAO').AsString);
    Fnum_nf_emt                   := ADataSet.FieldByName('NUM_NF_EMT').AsInteger;
    Fserie_emt                    := Trim(ADataSet.FieldByName('SERIE_EMT').AsString);
    Fcod_nf_ref                   := ADataSet.FieldByName('COD_NF_REF').AsInteger;
    Fnum_nf_compl                 := ADataSet.FieldByName('NUM_NF_COMPL').AsInteger;
    Fserie_compl                  := Trim(ADataSet.FieldByName('SERIE_COMPL').AsString);
    Ftipo_desconto                := Trim(ADataSet.FieldByName('TIPO_DESCONTO').AsString);
    Fpeso_b                       := ADataSet.FieldByName('PESO_B').AsFloat;
    Fpeso_l                       := ADataSet.FieldByName('PESO_L').AsFloat;
    Fn_comando                    := ADataSet.FieldByName('N_COMANDO').AsInteger;
    Fativo                        := ADataSet.FieldByName('ATIVO').AsInteger;
    Fcod_cons                     := Trim(ADataSet.FieldByName('COD_CONS').AsString);
    Fvl_forn                      := ADataSet.FieldByName('VL_FORN').AsFloat;
    Fvl_terc                      := ADataSet.FieldByName('VL_TERC').AsFloat;
    Ftp_ligacao                   := ADataSet.FieldByName('TP_LIGACAO').AsInteger;
    Fcod_grupo_tensao             := Trim(ADataSet.FieldByName('COD_GRUPO_TENSAO').AsString);
    Fcst_despesa                  := Trim(ADataSet.FieldByName('CST_DESPESA').AsString);
    Fvl_serv                      := ADataSet.FieldByName('VL_SERV').AsFloat;
    Fvl_serv_nt                   := ADataSet.FieldByName('VL_SERV_NT').AsFloat;
    Ftp_assinante                 := Trim(ADataSet.FieldByName('TP_ASSINANTE').AsString);
    Fdados_interesse_fisco.Text   := Trim(ADataSet.FieldByName('DADOS_INTERESSE_FISCO').AsString);
    Fdados_lancamento_fiscal.Text := Trim(ADataSet.FieldByName('DADOS_LANCAMENTO_FISCAL').AsString);
    Fnfe_cmsg                     := ADataSet.FieldByName('NFE_CMSG').AsInteger;
    Fnfe_xmsg                     := Trim(ADataSet.FieldByName('NFE_XMSG').AsString);
    Fnfe_dhcont                   := ADataSet.FieldByName('NFE_DHCONT').AsDateTime;
    Fnfe_xjust                    := Trim(ADataSet.FieldByName('NFE_XJUST').AsString);
    Fnfe_dpec_cstat               := ADataSet.FieldByName('NFE_DPEC_CSTAT').AsInteger;
    Fnfe_dpec_xmotivo             := Trim(ADataSet.FieldByName('NFE_DPEC_XMOTIVO').AsString);
    Fnfe_dpec_nregdpec            := Trim(ADataSet.FieldByName('NFE_DPEC_NREGDPEC').AsString);
    Faliq_icm_simples             := ADataSet.FieldByName('ALIQ_ICM_SIMPLES').AsFloat;
    Fbase_icm_simples             := ADataSet.FieldByName('BASE_ICM_SIMPLES').AsFloat;
    Fvalor_icm_simples            := ADataSet.FieldByName('VALOR_ICM_SIMPLES').AsFloat;
    Finscricao_substituto         := Trim(ADataSet.FieldByName('INSCRICAO_SUBSTITUTO').AsString);
    Fcnae_fiscal                  := Trim(ADataSet.FieldByName('CNAE_FISCAL').AsString);
    Fim_emp                       := Trim(ADataSet.FieldByName('IM_EMP').AsString);
    Fnum_gerado                   := Trim(ADataSet.FieldByName('NUM_GERADO').AsString);
    Fn_caixa                      := ADataSet.FieldByName('N_CAIXA').AsInteger;
    Finf_corpo_v.Text             := Trim(ADataSet.FieldByName('INF_CORPO_V').AsString);
    Fnped                         := ADataSet.FieldByName('NPED').AsInteger;
    Ftipo_ped                     := Trim(ADataSet.FieldByName('TIPO_PED').AsString);
    Flote_nfe                     := ADataSet.FieldByName('LOTE_NFE').AsInteger;
    Fipi_base_icm                 := Trim(ADataSet.FieldByName('IPI_BASE_ICM').AsString);
    Fconf_piscofins               := Trim(ADataSet.FieldByName('CONF_PISCOFINS').AsString);
    Fcomplementar_ent             := Trim(ADataSet.FieldByName('COMPLEMENTAR_ENT').AsString);
    Ftem_piscofins_st             := Trim(ADataSet.FieldByName('TEM_PISCOFINS_ST').AsString);
    Fadd_piscofins_st_totalnf     := Trim(ADataSet.FieldByName('ADD_PISCOFINS_ST_TOTALNF').AsString);
    Fvalor_ii                     := ADataSet.FieldByName('VALOR_II').AsFloat;
    Fpath_xml_import              := Trim(ADataSet.FieldByName('PATH_XML_IMPORT').AsString);
    Fcod_carga                    := ADataSet.FieldByName('COD_CARGA').AsInteger;
    Fcod_devolucao                := ADataSet.FieldByName('COD_DEVOLUCAO').AsInteger;
    Fcod_nf_rem_vfe               := ADataSet.FieldByName('COD_NF_REM_VFE').AsInteger;
    Fnfe_recibo                   := Trim(ADataSet.FieldByName('NFE_RECIBO').AsString);
    Fstat_nferecibo               := Trim(ADataSet.FieldByName('STAT_NFERECIBO').AsString);
    Fufembarq                     := Trim(ADataSet.FieldByName('UFEMBARQ').AsString);
    Fxlocembarq                   := Trim(ADataSet.FieldByName('XLOCEMBARQ').AsString);
    Fsem_serie                    := Trim(ADataSet.FieldByName('SEM_SERIE').AsString);
    Fconsumidor_final             := Trim(ADataSet.FieldByName('CONSUMIDOR_FINAL').AsString);
    Fverificar_mud_cfop           := Trim(ADataSet.FieldByName('VERIFICAR_MUD_CFOP').AsString);
    Fvtottrib                     := ADataSet.FieldByName('VTOTTRIB').AsFloat;
    Fcod_nf_transf                := ADataSet.FieldByName('COD_NF_TRANSF').AsInteger;
    Fcod_emp_transf               := ADataSet.FieldByName('COD_EMP_TRANSF').AsInteger;
    Fdup_xml_entrada.Text         := Trim(ADataSet.FieldByName('DUP_XML_ENTRADA').AsString);
    Fcod_producao_mp              := ADataSet.FieldByName('COD_PRODUCAO_MP').AsInteger;
    Fsomenserv                    := Trim(ADataSet.FieldByName('SOMENSERV').AsString);
    Fmod_des_bh                   := Trim(ADataSet.FieldByName('MOD_DES_BH').AsString);
    Fchave_nfse                   := Trim(ADataSet.FieldByName('CHAVE_NFSE').AsString);
    Fmotivo_nao_retencao          := Trim(ADataSet.FieldByName('MOTIVO_NAO_RETENCAO').AsString);
    Ftipo_rec_issqn               := Trim(ADataSet.FieldByName('TIPO_REC_ISSQN').AsString);
    Flocal_incidencia             := ADataSet.FieldByName('LOCAL_INCIDENCIA').AsInteger;
    Fid_modelo21                  := Trim(ADataSet.FieldByName('ID_MODELO21').AsString);
    Flote_conferencia             := ADataSet.FieldByName('LOTE_CONFERENCIA').AsInteger;
    Fhora_emissao                 := Trim(ADataSet.FieldByName('HORA_EMISSAO').AsString);
    Fnfe_indpres                  := Trim(ADataSet.FieldByName('NFE_INDPRES').AsString);
    Fnfe_iddest                   := Trim(ADataSet.FieldByName('NFE_IDDEST').AsString);
    Fxlocdespacho                 := Trim(ADataSet.FieldByName('XLOCDESPACHO').AsString);
    Fdata_estoque                 := ADataSet.FieldByName('DATA_ESTOQUE').AsDateTime;
    Fvfcpufdest                   := ADataSet.FieldByName('VFCPUFDEST').AsFloat;
    Fvicmsufdest                  := ADataSet.FieldByName('VICMSUFDEST').AsFloat;
    Fvicmsufremet                 := ADataSet.FieldByName('VICMSUFREMET').AsFloat;
    Fnfe_indiedest                := ADataSet.FieldByName('NFE_INDIEDEST').AsInteger;
    Ftpimp                        := ADataSet.FieldByName('TPIMP').AsInteger;
    Fxml_nfe.Text                 := Trim(ADataSet.FieldByName('XML_NFE').AsString);
    Fcnfe                         := ADataSet.FieldByName('CNFE').AsInteger;
    Ffcp_vfcp                     := ADataSet.FieldByName('FCP_VFCP').AsFloat;
    Ffcp_vfcpst                   := ADataSet.FieldByName('FCP_VFCPST').AsFloat;
    Ffcp_vfcpstret                := ADataSet.FieldByName('FCP_VFCPSTRET').AsFloat;
    Fipi_vipidevol                := ADataSet.FieldByName('IPI_VIPIDEVOL').AsFloat;
    Fnome_cliente                 := Trim(ADataSet.FieldByName('NOME_CLIENTE').AsString);
    Frazao                        := Trim(ADataSet.FieldByName('RAZAO').AsString);
    Fcpfcgc                       := Trim(ADataSet.FieldByName('CPFCGC').AsString);
    Fdest_idestrangeiro           := Trim(ADataSet.FieldByName('DEST_IDESTRANGEIRO').AsString);
    Fdest_isuf                    := Trim(ADataSet.FieldByName('DEST_ISUF').AsString);
    Fdest_im                      := Trim(ADataSet.FieldByName('DEST_IM').AsString);
    Fdest_email                   := Trim(ADataSet.FieldByName('DEST_EMAIL').AsString);
    Fdest_xlgr                    := Trim(ADataSet.FieldByName('DEST_XLGR').AsString);
    Fdest_nro                     := Trim(ADataSet.FieldByName('DEST_NRO').AsString);
    Fdest_xcpl                    := Trim(ADataSet.FieldByName('DEST_XCPL').AsString);
    Fdest_xbairro                 := Trim(ADataSet.FieldByName('DEST_XBAIRRO').AsString);
    Fdest_cmun                    := ADataSet.FieldByName('DEST_CMUN').AsInteger;
    Fdest_xmun                    := Trim(ADataSet.FieldByName('DEST_XMUN').AsString);
    Fdest_uf                      := Trim(ADataSet.FieldByName('DEST_UF').AsString);
    Fdest_cep                     := Trim(ADataSet.FieldByName('DEST_CEP').AsString);
    Fdest_cpais                   := ADataSet.FieldByName('DEST_CPAIS').AsInteger;
    Fdest_xpais                   := Trim(ADataSet.FieldByName('DEST_XPAIS').AsString);
    Fdest_fone                    := Trim(ADataSet.FieldByName('DEST_FONE').AsString);
    Finsc_est                     := Trim(ADataSet.FieldByName('INSC_EST').AsString);
    Fdest_seqid                   := ADataSet.FieldByName('DEST_SEQID').AsInteger;
    Fpag_vtroco                   := ADataSet.FieldByName('PAG_VTROCO').AsFloat;
    Ffat_nfat                     := Trim(ADataSet.FieldByName('FAT_NFAT').AsString);
    Ffat_vorig                    := ADataSet.FieldByName('FAT_VORIG').AsFloat;
    Ffat_vdesc                    := ADataSet.FieldByName('FAT_VDESC').AsFloat;
    Ffat_vliq                     := ADataSet.FieldByName('FAT_VLIQ').AsFloat;
    Fnfe_versao                   := Trim(ADataSet.FieldByName('NFE_VERSAO').AsString);
    Fnfe_tpemis                   := Trim(ADataSet.FieldByName('NFE_TPEMIS').AsString);
    Fnfe_tpamb                    := Trim(ADataSet.FieldByName('NFE_TPAMB').AsString);
    Ftr_rntc                      := Trim(ADataSet.FieldByName('TR_RNTC').AsString);
    Fnfe_cstat                    := ADataSet.FieldByName('NFE_CSTAT').AsInteger;
    Fobs_bol1                     := Trim(ADataSet.FieldByName('OBS_BOL1').AsString);
    Fcl_clultimacompra            := Trim(ADataSet.FieldByName('CL_CLULTIMACOMPRA').AsString);
    Fcl_status_f                  := Trim(ADataSet.FieldByName('CL_STATUS_F').AsString);
    Flote_fat                     := ADataSet.FieldByName('LOTE_FAT').AsInteger;
    Fid_ajuste                    := ADataSet.FieldByName('ID_AJUSTE').AsInteger;
    Fvicmdeson                    := ADataSet.FieldByName('VICMDESON').AsFloat;
    Ffinalidadeid                 := ADataSet.FieldByName('FINALIDADEID').AsInteger;
    Ftipo_seguro                  := Trim(ADataSet.FieldByName('TIPO_SEGURO').AsString);
    Ftipo_outdesp                 := Trim(ADataSet.FieldByName('TIPO_OUTDESP').AsString);
    Ftipo_frete                   := Trim(ADataSet.FieldByName('TIPO_FRETE').AsString);
    Fcl_gerar_pontos              := Trim(ADataSet.FieldByName('CL_GERAR_PONTOS').AsString);
    Ftotais_com_deson             := Trim(ADataSet.FieldByName('TOTAIS_COM_DESON').AsString);
    Fimport_xml                   := Trim(ADataSet.FieldByName('IMPORT_XML').AsString);
    Fefdrestcomplicms_id          := ADataSet.FieldByName('EFDRESTCOMPLICMS_ID').AsInteger;
    Findintermed                  := Trim(ADataSet.FieldByName('INDINTERMED').AsString);
    Finfintermed_cnpj             := Trim(ADataSet.FieldByName('INFINTERMED_CNPJ').AsString);
    Finfintermed_idcadinttran     := Trim(ADataSet.FieldByName('INFINTERMED_IDCADINTTRAN').AsString);
    Fconf_bc.Text                 := Trim(ADataSet.FieldByName('CONF_BC').AsString);
    Fvpisdeson                    := ADataSet.FieldByName('VPISDESON').AsFloat;
    Fvcofinsdeson                 := ADataSet.FieldByName('VCOFINSDESON').AsFloat;
    Fconf_isuf                    := Trim(ADataSet.FieldByName('CONF_ISUF').AsString);
    Fcompra_xnemp                 := Trim(ADataSet.FieldByName('COMPRA_XNEMP').AsString);
    Fcompra_xped                  := Trim(ADataSet.FieldByName('COMPRA_XPED').AsString);
    Fcompra_xcont                 := Trim(ADataSet.FieldByName('COMPRA_XCONT').AsString);
    Ftipo_desppf                  := Trim(ADataSet.FieldByName('TIPO_DESPPF').AsString);
    Fvretpis                      := ADataSet.FieldByName('VRETPIS').AsFloat;
    Fvretcofins                   := ADataSet.FieldByName('VRETCOFINS').AsFloat;
    Fvretcsll                     := ADataSet.FieldByName('VRETCSLL').AsFloat;
    Fvbcretprev                   := ADataSet.FieldByName('VBCRETPREV').AsFloat;
    Fvretprev                     := ADataSet.FieldByName('VRETPREV').AsFloat;
    Fqbcmono                      := ADataSet.FieldByName('QBCMONO').AsFloat;
    Fvicmsmono                    := ADataSet.FieldByName('VICMSMONO').AsFloat;
    Fqbcmonoreten                 := ADataSet.FieldByName('QBCMONORETEN').AsFloat;
    Fvicmsmonoreten               := ADataSet.FieldByName('VICMSMONORETEN').AsFloat;
    Fqbcmonoret                   := ADataSet.FieldByName('QBCMONORET').AsFloat;
    Fvicmsmonoret                 := ADataSet.FieldByName('VICMSMONORET').AsFloat;
    Fret_fed                      := ADataSet.FieldByName('RET_FED').AsInteger;
    Fcod_cli_ped                  := ADataSet.FieldByName('COD_CLI_PED').AsInteger;
    Fop_interna_id                := Trim(ADataSet.FieldByName('OP_INTERNA_ID').AsString);
    Fcmunfg                       := ADataSet.FieldByName('CMUNFG').AsInteger;
    Fcmunfgibs                    := ADataSet.FieldByName('CMUNFGIBS').AsInteger;
    Fdpreventrega                 := ADataSet.FieldByName('DPREVENTREGA').AsDateTime;
    Fvnftot                       := ADataSet.FieldByName('VNFTOT').AsFloat;
    Fvbcibscbs                    := ADataSet.FieldByName('VBCIBSCBS').AsFloat;
    Fibsuf_vdif                   := ADataSet.FieldByName('IBSUF_VDIF').AsFloat;
    Fibsuf_vdevtrib               := ADataSet.FieldByName('IBSUF_VDEVTRIB').AsFloat;
    Fvibsuf                       := ADataSet.FieldByName('VIBSUF').AsFloat;
    Fibsmun_vdif                  := ADataSet.FieldByName('IBSMUN_VDIF').AsFloat;
    Fibsmun_vdevtrib              := ADataSet.FieldByName('IBSMUN_VDEVTRIB').AsFloat;
    Fvibsmun                      := ADataSet.FieldByName('VIBSMUN').AsFloat;
    Fvibs                         := ADataSet.FieldByName('VIBS').AsFloat;
    Fibs_vcredpres                := ADataSet.FieldByName('IBS_VCREDPRES').AsFloat;
    Fibs_vcredprescondsus         := ADataSet.FieldByName('IBS_VCREDPRESCONDSUS').AsFloat;
    Fcbs_vdif                     := ADataSet.FieldByName('CBS_VDIF').AsFloat;
    Fcbs_vdevtrib                 := ADataSet.FieldByName('CBS_VDEVTRIB').AsFloat;
    Fvcbs                         := ADataSet.FieldByName('VCBS').AsFloat;
    Fcbs_vcredpres                := ADataSet.FieldByName('CBS_VCREDPRES').AsFloat;
    Fcbs_vcredprescondsus         := ADataSet.FieldByName('CBS_VCREDPRESCONDSUS').AsFloat;
    Fvibsmono                     := ADataSet.FieldByName('VIBSMONO').AsFloat;
    Fvcbsmono                     := ADataSet.FieldByName('VCBSMONO').AsFloat;
    Fvibsmonoreten                := ADataSet.FieldByName('VIBSMONORETEN').AsFloat;
    Fvcbsmonoreten                := ADataSet.FieldByName('VCBSMONORETEN').AsFloat;
    Fvibsmonoret                  := ADataSet.FieldByName('VIBSMONORET').AsFloat;
    Fvcbsmonoret                  := ADataSet.FieldByName('VCBSMONORET').AsFloat;
    Fvibsestcred                  := ADataSet.FieldByName('VIBSESTCRED').AsFloat;
    Fvcbsestcred                  := ADataSet.FieldByName('VCBSESTCRED').AsFloat;
    Fvis                          := ADataSet.FieldByName('VIS').AsFloat;
    Fcindop                       := Trim(ADataSet.FieldByName('CINDOP').AsString);

    if ADataSet.FieldByName('TPREGIMEIBSCBS').IsNull then
      Ftpregimeibscbs := Null
    else
      Ftpregimeibscbs := ADataSet.FieldByName('TPREGIMEIBSCBS').AsInteger;

    if ADataSet.FieldByName('TPNFCREDITO').IsNull then
      Ftpnfcredito := Null
    else
      Ftpnfcredito := ADataSet.FieldByName('TPNFCREDITO').AsInteger;

    if ADataSet.FieldByName('TPNFDEBITO').IsNull then
      Ftpnfdebito := Null
    else
      Ftpnfdebito := ADataSet.FieldByName('TPNFDEBITO').AsInteger;

    if ADataSet.FieldByName('VIBSSN').IsNull then
      Fvibssn := Null
    else
      Fvibssn := ADataSet.FieldByName('VIBSSN').AsFloat;

    if ADataSet.FieldByName('VCBSSN').IsNull then
      Fvcbssn := Null
    else
      Fvcbssn := ADataSet.FieldByName('VCBSSN').AsFloat;

    if ADataSet.FieldByName('PC_CORTE_SIT').IsNull then
      Fpc_corte_sit := Null
    else
      Fpc_corte_sit := ADataSet.FieldByName('PC_CORTE_SIT').AsInteger;
  end
  else
  begin
    if Assigned(ADataSet.FindField('COD_NF'                  )) then Fcod_nf                       := ADataSet.FieldByName('COD_NF').AsInteger;
    if Assigned(ADataSet.FindField('COD_EMPRESA'             )) then Fcod_empresa                  := ADataSet.FieldByName('COD_EMPRESA').AsInteger;
    if Assigned(ADataSet.FindField('NATUREZA_NF'             )) then Fnatureza_nf                  := Trim(ADataSet.FieldByName('NATUREZA_NF').AsString);
    if Assigned(ADataSet.FindField('TIPO_NF'                 )) then Ftipo_nf                      := Trim(ADataSet.FieldByName('TIPO_NF').AsString);
    if Assigned(ADataSet.FindField('NUM_NF'                  )) then Fnum_nf                       := ADataSet.FieldByName('NUM_NF').AsInteger;
    if Assigned(ADataSet.FindField('SERIE'                   )) then Fserie                        := Trim(ADataSet.FieldByName('SERIE').AsString);
    if Assigned(ADataSet.FindField('CODIGO_NOP'              )) then Fcodigo_nop                   := ADataSet.FieldByName('CODIGO_NOP').AsFloat;
    if Assigned(ADataSet.FindField('DESC_NATOP'              )) then Fdesc_natop                   := Trim(ADataSet.FieldByName('DESC_NATOP').AsString);
    if Assigned(ADataSet.FindField('CODIGO_TR'               )) then Fcodigo_tr                    := ADataSet.FieldByName('CODIGO_TR').AsInteger;
    if Assigned(ADataSet.FindField('COD_CLIENTE'             )) then Fcod_cliente                  := ADataSet.FieldByName('COD_CLIENTE').AsInteger;
    if Assigned(ADataSet.FindField('COD_COND_PAG'            )) then Fcod_cond_pag                 := ADataSet.FieldByName('COD_COND_PAG').AsInteger;
    if Assigned(ADataSet.FindField('COD_VENDEDOR'            )) then Fcod_vendedor                 := ADataSet.FieldByName('COD_VENDEDOR').AsInteger;
    if Assigned(ADataSet.FindField('NUM_NFEM'                )) then Fnum_nfem                     := ADataSet.FieldByName('NUM_NFEM').AsInteger;
    if Assigned(ADataSet.FindField('DATA_CONTABIL'           )) then Fdata_contabil                := ADataSet.FieldByName('DATA_CONTABIL').AsDateTime;
    if Assigned(ADataSet.FindField('DATA_LANC'               )) then Fdata_lanc                    := ADataSet.FieldByName('DATA_LANC').AsDateTime;
    if Assigned(ADataSet.FindField('DATA_ENT_SAIDA'          )) then Fdata_ent_saida               := ADataSet.FieldByName('DATA_ENT_SAIDA').AsDateTime;
    if Assigned(ADataSet.FindField('HORA_ENT_SAIDA'          )) then Fhora_ent_saida               := ADataSet.FieldByName('HORA_ENT_SAIDA').AsDateTime;
    if Assigned(ADataSet.FindField('VALOR_TOTAL'             )) then Fvalor_total                  := ADataSet.FieldByName('VALOR_TOTAL').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_PROD'              )) then Fvalor_prod                   := ADataSet.FieldByName('VALOR_PROD').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_SERV'              )) then Fvalor_serv                   := ADataSet.FieldByName('VALOR_SERV').AsFloat;
    if Assigned(ADataSet.FindField('ALIQ_ICM'                )) then Faliq_icm                     := ADataSet.FieldByName('ALIQ_ICM').AsFloat;
    if Assigned(ADataSet.FindField('BASE_ICM'                )) then Fbase_icm                     := ADataSet.FieldByName('BASE_ICM').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_ICM'               )) then Fvalor_icm                    := ADataSet.FieldByName('VALOR_ICM').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_DESC'              )) then Fvalor_desc                   := ADataSet.FieldByName('VALOR_DESC').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_DESC_P'            )) then Fvalor_desc_p                 := ADataSet.FieldByName('VALOR_DESC_P').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_DESC_S'            )) then Fvalor_desc_s                 := ADataSet.FieldByName('VALOR_DESC_S').AsFloat;
    if Assigned(ADataSet.FindField('ALIQ_IRRF'               )) then Faliq_irrf                    := ADataSet.FieldByName('ALIQ_IRRF').AsFloat;
    if Assigned(ADataSet.FindField('ALIQ_ISS'                )) then Faliq_iss                     := ADataSet.FieldByName('ALIQ_ISS').AsFloat;
    if Assigned(ADataSet.FindField('BASE_ISS'                )) then Fbase_iss                     := ADataSet.FieldByName('BASE_ISS').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_ISS'               )) then Fvalor_iss                    := ADataSet.FieldByName('VALOR_ISS').AsFloat;
    if Assigned(ADataSet.FindField('BASE_ICMSUB'             )) then Fbase_icmsub                  := ADataSet.FieldByName('BASE_ICMSUB').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_ICMSUB'            )) then Fvalor_icmsub                 := ADataSet.FieldByName('VALOR_ICMSUB').AsFloat;
    if Assigned(ADataSet.FindField('BASE_IPI'                )) then Fbase_ipi                     := ADataSet.FieldByName('BASE_IPI').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_IPI'               )) then Fvalor_ipi                    := ADataSet.FieldByName('VALOR_IPI').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_FRETE'             )) then Fvalor_frete                  := ADataSet.FieldByName('VALOR_FRETE').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_SEGURO'            )) then Fvalor_seguro                 := ADataSet.FieldByName('VALOR_SEGURO').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_OUT_DESP'          )) then Fvalor_out_desp               := ADataSet.FieldByName('VALOR_OUT_DESP').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_DESP_PF'           )) then Fvalor_desp_pf                := ADataSet.FieldByName('VALOR_DESP_PF').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_ACRES_FIN'         )) then Fvalor_acres_fin              := ADataSet.FieldByName('VALOR_ACRES_FIN').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_PIS'               )) then Fvalor_pis                    := ADataSet.FieldByName('VALOR_PIS').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_PIS_ST'            )) then Fvalor_pis_st                 := ADataSet.FieldByName('VALOR_PIS_ST').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_COFINS'            )) then Fvalor_cofins                 := ADataSet.FieldByName('VALOR_COFINS').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_COFINS_ST'         )) then Fvalor_cofins_st              := ADataSet.FieldByName('VALOR_COFINS_ST').AsFloat;
    if Assigned(ADataSet.FindField('BASE_IRRF'               )) then Fbase_irrf                    := ADataSet.FieldByName('BASE_IRRF').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_IRRF'              )) then Fvalor_irrf                   := ADataSet.FieldByName('VALOR_IRRF').AsFloat;
    if Assigned(ADataSet.FindField('STATUS'                  )) then Fstatus                       := Trim(ADataSet.FieldByName('STATUS').AsString);
    if Assigned(ADataSet.FindField('OBS'                     )) then Fobs.Text                     := Trim(ADataSet.FieldByName('OBS').AsString);
    if Assigned(ADataSet.FindField('FRETE_BASE_IPI'          )) then Ffrete_base_ipi               := Trim(ADataSet.FieldByName('FRETE_BASE_IPI').AsString);
    if Assigned(ADataSet.FindField('FRETE_F_NFE'             )) then Ffrete_f_nfe                  := Trim(ADataSet.FieldByName('FRETE_F_NFE').AsString);
    if Assigned(ADataSet.FindField('FRETE_BASE_ICM'          )) then Ffrete_base_icm               := Trim(ADataSet.FieldByName('FRETE_BASE_ICM').AsString);
    if Assigned(ADataSet.FindField('FRETECONTA_TR'           )) then Ffreteconta_tr                := Trim(ADataSet.FieldByName('FRETECONTA_TR').AsString);
    if Assigned(ADataSet.FindField('PLACA_TR'                )) then Fplaca_tr                     := Trim(ADataSet.FieldByName('PLACA_TR').AsString);
    if Assigned(ADataSet.FindField('UF_PLACA_TR'             )) then Fuf_placa_tr                  := Trim(ADataSet.FieldByName('UF_PLACA_TR').AsString);
    if Assigned(ADataSet.FindField('QTDE_VOLUMES_TR'         )) then Fqtde_volumes_tr              := ADataSet.FieldByName('QTDE_VOLUMES_TR').AsInteger;
    if Assigned(ADataSet.FindField('ESPECIE_TR'              )) then Fespecie_tr                   := Trim(ADataSet.FieldByName('ESPECIE_TR').AsString);
    if Assigned(ADataSet.FindField('MARCA_TR'                )) then Fmarca_tr                     := Trim(ADataSet.FieldByName('MARCA_TR').AsString);
    if Assigned(ADataSet.FindField('NUMERO_TR'               )) then Fnumero_tr                    := Trim(ADataSet.FieldByName('NUMERO_TR').AsString);
    if Assigned(ADataSet.FindField('CRT'                     )) then Fcrt                          := Trim(ADataSet.FieldByName('CRT').AsString);
    if Assigned(ADataSet.FindField('RESULTADO_ENVIO'         )) then Fresultado_envio              := Trim(ADataSet.FieldByName('RESULTADO_ENVIO').AsString);
    if Assigned(ADataSet.FindField('DATA_AUTORIZACAO'        )) then Fdata_autorizacao             := ADataSet.FieldByName('DATA_AUTORIZACAO').AsDateTime;
    if Assigned(ADataSet.FindField('SITUACAO_NFE'            )) then Fsituacao_nfe                 := Trim(ADataSet.FieldByName('SITUACAO_NFE').AsString);
    if Assigned(ADataSet.FindField('DIGEST'                  )) then Fdigest                       := Trim(ADataSet.FieldByName('DIGEST').AsString);
    if Assigned(ADataSet.FindField('PROTOCOLO'               )) then Fprotocolo                    := Trim(ADataSet.FieldByName('PROTOCOLO').AsString);
    if Assigned(ADataSet.FindField('CODIGOERRO'              )) then Fcodigoerro                   := Trim(ADataSet.FieldByName('CODIGOERRO').AsString);
    if Assigned(ADataSet.FindField('DESCRICAOERRO'           )) then Fdescricaoerro                := Trim(ADataSet.FieldByName('DESCRICAOERRO').AsString);
    if Assigned(ADataSet.FindField('TEMPORESPOSTA'           )) then Ftemporesposta                := ADataSet.FieldByName('TEMPORESPOSTA').AsInteger;
    if Assigned(ADataSet.FindField('HORA_ENVIO'              )) then Fhora_envio                   := Trim(ADataSet.FieldByName('HORA_ENVIO').AsString);
    if Assigned(ADataSet.FindField('TIPONFE'                 )) then Ftiponfe                      := Trim(ADataSet.FieldByName('TIPONFE').AsString);
    if Assigned(ADataSet.FindField('DANFEIMPRESSO'           )) then Fdanfeimpresso                := Trim(ADataSet.FieldByName('DANFEIMPRESSO').AsString);
    if Assigned(ADataSet.FindField('DATAHORA_ENVIO'          )) then Fdatahora_envio               := ADataSet.FieldByName('DATAHORA_ENVIO').AsDateTime;
    if Assigned(ADataSet.FindField('CHAVE_NFE'               )) then Fchave_nfe                    := Trim(ADataSet.FieldByName('CHAVE_NFE').AsString);
    if Assigned(ADataSet.FindField('SEL_NFE'                 )) then Fsel_nfe                      := ADataSet.FieldByName('SEL_NFE').AsInteger;
    if Assigned(ADataSet.FindField('N_FORM_SEGURANCA'        )) then Fn_form_seguranca             := ADataSet.FieldByName('N_FORM_SEGURANCA').AsInteger;
    if Assigned(ADataSet.FindField('NUM_NF_VNDANT'           )) then Fnum_nf_vndant                := ADataSet.FieldByName('NUM_NF_VNDANT').AsInteger;
    if Assigned(ADataSet.FindField('SUB_SERIEANT'            )) then Fsub_serieant                 := ADataSet.FieldByName('SUB_SERIEANT').AsInteger;
    if Assigned(ADataSet.FindField('JUST_CANCELAMENTO'       )) then Fjust_cancelamento            := Trim(ADataSet.FieldByName('JUST_CANCELAMENTO').AsString);
    if Assigned(ADataSet.FindField('MODELO_NF'               )) then Fmodelo_nf                    := Trim(ADataSet.FieldByName('MODELO_NF').AsString);
    if Assigned(ADataSet.FindField('SUBSERIE'                )) then Fsubserie                     := Trim(ADataSet.FieldByName('SUBSERIE').AsString);
    if Assigned(ADataSet.FindField('COM_PROD'                )) then Fcom_prod                     := Trim(ADataSet.FieldByName('COM_PROD').AsString);
    if Assigned(ADataSet.FindField('COM_SERV'                )) then Fcom_serv                     := Trim(ADataSet.FieldByName('COM_SERV').AsString);
    if Assigned(ADataSet.FindField('INUTILNFANT'             )) then Finutilnfant                  := Trim(ADataSet.FieldByName('INUTILNFANT').AsString);
    if Assigned(ADataSet.FindField('EMISSAO_PROPRIA'         )) then Femissao_propria              := Trim(ADataSet.FieldByName('EMISSAO_PROPRIA').AsString);
    if Assigned(ADataSet.FindField('NUM_PED'                 )) then Fnum_ped                      := ADataSet.FieldByName('NUM_PED').AsInteger;
    if Assigned(ADataSet.FindField('ANTEC_TRIB'              )) then Fantec_trib                   := Trim(ADataSet.FieldByName('ANTEC_TRIB').AsString);
    if Assigned(ADataSet.FindField('DEVOLUCAO'               )) then Fdevolucao                    := Trim(ADataSet.FieldByName('DEVOLUCAO').AsString);
    if Assigned(ADataSet.FindField('BENEF_FISCAL'            )) then Fbenef_fiscal                 := Trim(ADataSet.FieldByName('BENEF_FISCAL').AsString);
    if Assigned(ADataSet.FindField('CONF_ENT'                )) then Fconf_ent                     := Trim(ADataSet.FieldByName('CONF_ENT').AsString);
    if Assigned(ADataSet.FindField('TP_NF'                   )) then Ftp_nf                        := Trim(ADataSet.FieldByName('TP_NF').AsString);
    if Assigned(ADataSet.FindField('DA'                      )) then Fda                           := Trim(ADataSet.FieldByName('DA').AsString);
    if Assigned(ADataSet.FindField('MNF'                     )) then Fmnf                          := Trim(ADataSet.FieldByName('MNF').AsString);
    if Assigned(ADataSet.FindField('COD_USUARIO'             )) then Fcod_usuario                  := ADataSet.FieldByName('COD_USUARIO').AsInteger;
    if Assigned(ADataSet.FindField('EXTEMPORANEO'            )) then Fextemporaneo                 := Trim(ADataSet.FieldByName('EXTEMPORANEO').AsString);
    if Assigned(ADataSet.FindField('TIPO_EMISSAO'            )) then Ftipo_emissao                 := Trim(ADataSet.FieldByName('TIPO_EMISSAO').AsString);
    if Assigned(ADataSet.FindField('NUM_NF_EMT'              )) then Fnum_nf_emt                   := ADataSet.FieldByName('NUM_NF_EMT').AsInteger;
    if Assigned(ADataSet.FindField('SERIE_EMT'               )) then Fserie_emt                    := Trim(ADataSet.FieldByName('SERIE_EMT').AsString);
    if Assigned(ADataSet.FindField('COD_NF_REF'              )) then Fcod_nf_ref                   := ADataSet.FieldByName('COD_NF_REF').AsInteger;
    if Assigned(ADataSet.FindField('NUM_NF_COMPL'            )) then Fnum_nf_compl                 := ADataSet.FieldByName('NUM_NF_COMPL').AsInteger;
    if Assigned(ADataSet.FindField('SERIE_COMPL'             )) then Fserie_compl                  := Trim(ADataSet.FieldByName('SERIE_COMPL').AsString);
    if Assigned(ADataSet.FindField('TIPO_DESCONTO'           )) then Ftipo_desconto                := Trim(ADataSet.FieldByName('TIPO_DESCONTO').AsString);
    if Assigned(ADataSet.FindField('PESO_B'                  )) then Fpeso_b                       := ADataSet.FieldByName('PESO_B').AsFloat;
    if Assigned(ADataSet.FindField('PESO_L'                  )) then Fpeso_l                       := ADataSet.FieldByName('PESO_L').AsFloat;
    if Assigned(ADataSet.FindField('N_COMANDO'               )) then Fn_comando                    := ADataSet.FieldByName('N_COMANDO').AsInteger;
    if Assigned(ADataSet.FindField('ATIVO'                   )) then Fativo                        := ADataSet.FieldByName('ATIVO').AsInteger;
    if Assigned(ADataSet.FindField('COD_CONS'                )) then Fcod_cons                     := Trim(ADataSet.FieldByName('COD_CONS').AsString);
    if Assigned(ADataSet.FindField('VL_FORN'                 )) then Fvl_forn                      := ADataSet.FieldByName('VL_FORN').AsFloat;
    if Assigned(ADataSet.FindField('VL_TERC'                 )) then Fvl_terc                      := ADataSet.FieldByName('VL_TERC').AsFloat;
    if Assigned(ADataSet.FindField('TP_LIGACAO'              )) then Ftp_ligacao                   := ADataSet.FieldByName('TP_LIGACAO').AsInteger;
    if Assigned(ADataSet.FindField('COD_GRUPO_TENSAO'        )) then Fcod_grupo_tensao             := Trim(ADataSet.FieldByName('COD_GRUPO_TENSAO').AsString);
    if Assigned(ADataSet.FindField('CST_DESPESA'             )) then Fcst_despesa                  := Trim(ADataSet.FieldByName('CST_DESPESA').AsString);
    if Assigned(ADataSet.FindField('VL_SERV'                 )) then Fvl_serv                      := ADataSet.FieldByName('VL_SERV').AsFloat;
    if Assigned(ADataSet.FindField('VL_SERV_NT'              )) then Fvl_serv_nt                   := ADataSet.FieldByName('VL_SERV_NT').AsFloat;
    if Assigned(ADataSet.FindField('TP_ASSINANTE'            )) then Ftp_assinante                 := Trim(ADataSet.FieldByName('TP_ASSINANTE').AsString);
    if Assigned(ADataSet.FindField('DADOS_INTERESSE_FISCO'   )) then Fdados_interesse_fisco.Text   := Trim(ADataSet.FieldByName('DADOS_INTERESSE_FISCO').AsString);
    if Assigned(ADataSet.FindField('DADOS_LANCAMENTO_FISCAL' )) then Fdados_lancamento_fiscal.Text := Trim(ADataSet.FieldByName('DADOS_LANCAMENTO_FISCAL').AsString);
    if Assigned(ADataSet.FindField('NFE_CMSG'                )) then Fnfe_cmsg                     := ADataSet.FieldByName('NFE_CMSG').AsInteger;
    if Assigned(ADataSet.FindField('NFE_XMSG'                )) then Fnfe_xmsg                     := Trim(ADataSet.FieldByName('NFE_XMSG').AsString);
    if Assigned(ADataSet.FindField('NFE_DHCONT'              )) then Fnfe_dhcont                   := ADataSet.FieldByName('NFE_DHCONT').AsDateTime;
    if Assigned(ADataSet.FindField('NFE_XJUST'               )) then Fnfe_xjust                    := Trim(ADataSet.FieldByName('NFE_XJUST').AsString);
    if Assigned(ADataSet.FindField('NFE_DPEC_CSTAT'          )) then Fnfe_dpec_cstat               := ADataSet.FieldByName('NFE_DPEC_CSTAT').AsInteger;
    if Assigned(ADataSet.FindField('NFE_DPEC_XMOTIVO'        )) then Fnfe_dpec_xmotivo             := Trim(ADataSet.FieldByName('NFE_DPEC_XMOTIVO').AsString);
    if Assigned(ADataSet.FindField('NFE_DPEC_NREGDPEC'       )) then Fnfe_dpec_nregdpec            := Trim(ADataSet.FieldByName('NFE_DPEC_NREGDPEC').AsString);
    if Assigned(ADataSet.FindField('ALIQ_ICM_SIMPLES'        )) then Faliq_icm_simples             := ADataSet.FieldByName('ALIQ_ICM_SIMPLES').AsFloat;
    if Assigned(ADataSet.FindField('BASE_ICM_SIMPLES'        )) then Fbase_icm_simples             := ADataSet.FieldByName('BASE_ICM_SIMPLES').AsFloat;
    if Assigned(ADataSet.FindField('VALOR_ICM_SIMPLES'       )) then Fvalor_icm_simples            := ADataSet.FieldByName('VALOR_ICM_SIMPLES').AsFloat;
    if Assigned(ADataSet.FindField('INSCRICAO_SUBSTITUTO'    )) then Finscricao_substituto         := Trim(ADataSet.FieldByName('INSCRICAO_SUBSTITUTO').AsString);
    if Assigned(ADataSet.FindField('CNAE_FISCAL'             )) then Fcnae_fiscal                  := Trim(ADataSet.FieldByName('CNAE_FISCAL').AsString);
    if Assigned(ADataSet.FindField('IM_EMP'                  )) then Fim_emp                       := Trim(ADataSet.FieldByName('IM_EMP').AsString);
    if Assigned(ADataSet.FindField('NUM_GERADO'              )) then Fnum_gerado                   := Trim(ADataSet.FieldByName('NUM_GERADO').AsString);
    if Assigned(ADataSet.FindField('N_CAIXA'                 )) then Fn_caixa                      := ADataSet.FieldByName('N_CAIXA').AsInteger;
    if Assigned(ADataSet.FindField('INF_CORPO_V'             )) then Finf_corpo_v.Text             := Trim(ADataSet.FieldByName('INF_CORPO_V').AsString);
    if Assigned(ADataSet.FindField('NPED'                    )) then Fnped                         := ADataSet.FieldByName('NPED').AsInteger;
    if Assigned(ADataSet.FindField('TIPO_PED'                )) then Ftipo_ped                     := Trim(ADataSet.FieldByName('TIPO_PED').AsString);
    if Assigned(ADataSet.FindField('LOTE_NFE'                )) then Flote_nfe                     := ADataSet.FieldByName('LOTE_NFE').AsInteger;
    if Assigned(ADataSet.FindField('IPI_BASE_ICM'            )) then Fipi_base_icm                 := Trim(ADataSet.FieldByName('IPI_BASE_ICM').AsString);
    if Assigned(ADataSet.FindField('CONF_PISCOFINS'          )) then Fconf_piscofins               := Trim(ADataSet.FieldByName('CONF_PISCOFINS').AsString);
    if Assigned(ADataSet.FindField('COMPLEMENTAR_ENT'        )) then Fcomplementar_ent             := Trim(ADataSet.FieldByName('COMPLEMENTAR_ENT').AsString);
    if Assigned(ADataSet.FindField('TEM_PISCOFINS_ST'        )) then Ftem_piscofins_st             := Trim(ADataSet.FieldByName('TEM_PISCOFINS_ST').AsString);
    if Assigned(ADataSet.FindField('ADD_PISCOFINS_ST_TOTALNF')) then Fadd_piscofins_st_totalnf     := Trim(ADataSet.FieldByName('ADD_PISCOFINS_ST_TOTALNF').AsString);
    if Assigned(ADataSet.FindField('VALOR_II'                )) then Fvalor_ii                     := ADataSet.FieldByName('VALOR_II').AsFloat;
    if Assigned(ADataSet.FindField('PATH_XML_IMPORT'         )) then Fpath_xml_import              := Trim(ADataSet.FieldByName('PATH_XML_IMPORT').AsString);
    if Assigned(ADataSet.FindField('COD_CARGA'               )) then Fcod_carga                    := ADataSet.FieldByName('COD_CARGA').AsInteger;
    if Assigned(ADataSet.FindField('COD_DEVOLUCAO'           )) then Fcod_devolucao                := ADataSet.FieldByName('COD_DEVOLUCAO').AsInteger;
    if Assigned(ADataSet.FindField('COD_NF_REM_VFE'          )) then Fcod_nf_rem_vfe               := ADataSet.FieldByName('COD_NF_REM_VFE').AsInteger;
    if Assigned(ADataSet.FindField('NFE_RECIBO'              )) then Fnfe_recibo                   := Trim(ADataSet.FieldByName('NFE_RECIBO').AsString);
    if Assigned(ADataSet.FindField('STAT_NFERECIBO'          )) then Fstat_nferecibo               := Trim(ADataSet.FieldByName('STAT_NFERECIBO').AsString);
    if Assigned(ADataSet.FindField('UFEMBARQ'                )) then Fufembarq                     := Trim(ADataSet.FieldByName('UFEMBARQ').AsString);
    if Assigned(ADataSet.FindField('XLOCEMBARQ'              )) then Fxlocembarq                   := Trim(ADataSet.FieldByName('XLOCEMBARQ').AsString);
    if Assigned(ADataSet.FindField('SEM_SERIE'               )) then Fsem_serie                    := Trim(ADataSet.FieldByName('SEM_SERIE').AsString);
    if Assigned(ADataSet.FindField('CONSUMIDOR_FINAL'        )) then Fconsumidor_final             := Trim(ADataSet.FieldByName('CONSUMIDOR_FINAL').AsString);
    if Assigned(ADataSet.FindField('VERIFICAR_MUD_CFOP'      )) then Fverificar_mud_cfop           := Trim(ADataSet.FieldByName('VERIFICAR_MUD_CFOP').AsString);
    if Assigned(ADataSet.FindField('VTOTTRIB'                )) then Fvtottrib                     := ADataSet.FieldByName('VTOTTRIB').AsFloat;
    if Assigned(ADataSet.FindField('COD_NF_TRANSF'           )) then Fcod_nf_transf                := ADataSet.FieldByName('COD_NF_TRANSF').AsInteger;
    if Assigned(ADataSet.FindField('COD_EMP_TRANSF'          )) then Fcod_emp_transf               := ADataSet.FieldByName('COD_EMP_TRANSF').AsInteger;
    if Assigned(ADataSet.FindField('DUP_XML_ENTRADA'         )) then Fdup_xml_entrada.Text         := Trim(ADataSet.FieldByName('DUP_XML_ENTRADA').AsString);
    if Assigned(ADataSet.FindField('COD_PRODUCAO_MP'         )) then Fcod_producao_mp              := ADataSet.FieldByName('COD_PRODUCAO_MP').AsInteger;
    if Assigned(ADataSet.FindField('SOMENSERV'               )) then Fsomenserv                    := Trim(ADataSet.FieldByName('SOMENSERV').AsString);
    if Assigned(ADataSet.FindField('MOD_DES_BH'              )) then Fmod_des_bh                   := Trim(ADataSet.FieldByName('MOD_DES_BH').AsString);
    if Assigned(ADataSet.FindField('CHAVE_NFSE'              )) then Fchave_nfse                   := Trim(ADataSet.FieldByName('CHAVE_NFSE').AsString);
    if Assigned(ADataSet.FindField('MOTIVO_NAO_RETENCAO'     )) then Fmotivo_nao_retencao          := Trim(ADataSet.FieldByName('MOTIVO_NAO_RETENCAO').AsString);
    if Assigned(ADataSet.FindField('TIPO_REC_ISSQN'          )) then Ftipo_rec_issqn               := Trim(ADataSet.FieldByName('TIPO_REC_ISSQN').AsString);
    if Assigned(ADataSet.FindField('LOCAL_INCIDENCIA'        )) then Flocal_incidencia             := ADataSet.FieldByName('LOCAL_INCIDENCIA').AsInteger;
    if Assigned(ADataSet.FindField('ID_MODELO21'             )) then Fid_modelo21                  := Trim(ADataSet.FieldByName('ID_MODELO21').AsString);
    if Assigned(ADataSet.FindField('LOTE_CONFERENCIA'        )) then Flote_conferencia             := ADataSet.FieldByName('LOTE_CONFERENCIA').AsInteger;
    if Assigned(ADataSet.FindField('HORA_EMISSAO'            )) then Fhora_emissao                 := Trim(ADataSet.FieldByName('HORA_EMISSAO').AsString);
    if Assigned(ADataSet.FindField('NFE_INDPRES'             )) then Fnfe_indpres                  := Trim(ADataSet.FieldByName('NFE_INDPRES').AsString);
    if Assigned(ADataSet.FindField('NFE_IDDEST'              )) then Fnfe_iddest                   := Trim(ADataSet.FieldByName('NFE_IDDEST').AsString);
    if Assigned(ADataSet.FindField('XLOCDESPACHO'            )) then Fxlocdespacho                 := Trim(ADataSet.FieldByName('XLOCDESPACHO').AsString);
    if Assigned(ADataSet.FindField('DATA_ESTOQUE'            )) then Fdata_estoque                 := ADataSet.FieldByName('DATA_ESTOQUE').AsDateTime;
    if Assigned(ADataSet.FindField('VFCPUFDEST'              )) then Fvfcpufdest                   := ADataSet.FieldByName('VFCPUFDEST').AsFloat;
    if Assigned(ADataSet.FindField('VICMSUFDEST'             )) then Fvicmsufdest                  := ADataSet.FieldByName('VICMSUFDEST').AsFloat;
    if Assigned(ADataSet.FindField('VICMSUFREMET'            )) then Fvicmsufremet                 := ADataSet.FieldByName('VICMSUFREMET').AsFloat;
    if Assigned(ADataSet.FindField('NFE_INDIEDEST'           )) then Fnfe_indiedest                := ADataSet.FieldByName('NFE_INDIEDEST').AsInteger;
    if Assigned(ADataSet.FindField('TPIMP'                   )) then Ftpimp                        := ADataSet.FieldByName('TPIMP').AsInteger;
    if Assigned(ADataSet.FindField('XML_NFE'                 )) then Fxml_nfe.Text                 := Trim(ADataSet.FieldByName('XML_NFE').AsString);
    if Assigned(ADataSet.FindField('CNFE'                    )) then Fcnfe                         := ADataSet.FieldByName('CNFE').AsInteger;
    if Assigned(ADataSet.FindField('FCP_VFCP'                )) then Ffcp_vfcp                     := ADataSet.FieldByName('FCP_VFCP').AsFloat;
    if Assigned(ADataSet.FindField('FCP_VFCPST'              )) then Ffcp_vfcpst                   := ADataSet.FieldByName('FCP_VFCPST').AsFloat;
    if Assigned(ADataSet.FindField('FCP_VFCPSTRET'           )) then Ffcp_vfcpstret                := ADataSet.FieldByName('FCP_VFCPSTRET').AsFloat;
    if Assigned(ADataSet.FindField('IPI_VIPIDEVOL'           )) then Fipi_vipidevol                := ADataSet.FieldByName('IPI_VIPIDEVOL').AsFloat;
    if Assigned(ADataSet.FindField('NOME_CLIENTE'            )) then Fnome_cliente                 := Trim(ADataSet.FieldByName('NOME_CLIENTE').AsString);
    if Assigned(ADataSet.FindField('RAZAO'                   )) then Frazao                        := Trim(ADataSet.FieldByName('RAZAO').AsString);
    if Assigned(ADataSet.FindField('CPFCGC'                  )) then Fcpfcgc                       := Trim(ADataSet.FieldByName('CPFCGC').AsString);
    if Assigned(ADataSet.FindField('DEST_IDESTRANGEIRO'      )) then Fdest_idestrangeiro           := Trim(ADataSet.FieldByName('DEST_IDESTRANGEIRO').AsString);
    if Assigned(ADataSet.FindField('DEST_ISUF'               )) then Fdest_isuf                    := Trim(ADataSet.FieldByName('DEST_ISUF').AsString);
    if Assigned(ADataSet.FindField('DEST_IM'                 )) then Fdest_im                      := Trim(ADataSet.FieldByName('DEST_IM').AsString);
    if Assigned(ADataSet.FindField('DEST_EMAIL'              )) then Fdest_email                   := Trim(ADataSet.FieldByName('DEST_EMAIL').AsString);
    if Assigned(ADataSet.FindField('DEST_XLGR'               )) then Fdest_xlgr                    := Trim(ADataSet.FieldByName('DEST_XLGR').AsString);
    if Assigned(ADataSet.FindField('DEST_NRO'                )) then Fdest_nro                     := Trim(ADataSet.FieldByName('DEST_NRO').AsString);
    if Assigned(ADataSet.FindField('DEST_XCPL'               )) then Fdest_xcpl                    := Trim(ADataSet.FieldByName('DEST_XCPL').AsString);
    if Assigned(ADataSet.FindField('DEST_XBAIRRO'            )) then Fdest_xbairro                 := Trim(ADataSet.FieldByName('DEST_XBAIRRO').AsString);
    if Assigned(ADataSet.FindField('DEST_CMUN'               )) then Fdest_cmun                    := ADataSet.FieldByName('DEST_CMUN').AsInteger;
    if Assigned(ADataSet.FindField('DEST_XMUN'               )) then Fdest_xmun                    := Trim(ADataSet.FieldByName('DEST_XMUN').AsString);
    if Assigned(ADataSet.FindField('DEST_UF'                 )) then Fdest_uf                      := Trim(ADataSet.FieldByName('DEST_UF').AsString);
    if Assigned(ADataSet.FindField('DEST_CEP'                )) then Fdest_cep                     := Trim(ADataSet.FieldByName('DEST_CEP').AsString);
    if Assigned(ADataSet.FindField('DEST_CPAIS'              )) then Fdest_cpais                   := ADataSet.FieldByName('DEST_CPAIS').AsInteger;
    if Assigned(ADataSet.FindField('DEST_XPAIS'              )) then Fdest_xpais                   := Trim(ADataSet.FieldByName('DEST_XPAIS').AsString);
    if Assigned(ADataSet.FindField('DEST_FONE'               )) then Fdest_fone                    := Trim(ADataSet.FieldByName('DEST_FONE').AsString);
    if Assigned(ADataSet.FindField('INSC_EST'                )) then Finsc_est                     := Trim(ADataSet.FieldByName('INSC_EST').AsString);
    if Assigned(ADataSet.FindField('DEST_SEQID'              )) then Fdest_seqid                   := ADataSet.FieldByName('DEST_SEQID').AsInteger;
    if Assigned(ADataSet.FindField('PAG_VTROCO'              )) then Fpag_vtroco                   := ADataSet.FieldByName('PAG_VTROCO').AsFloat;
    if Assigned(ADataSet.FindField('FAT_NFAT'                )) then Ffat_nfat                     := Trim(ADataSet.FieldByName('FAT_NFAT').AsString);
    if Assigned(ADataSet.FindField('FAT_VORIG'               )) then Ffat_vorig                    := ADataSet.FieldByName('FAT_VORIG').AsFloat;
    if Assigned(ADataSet.FindField('FAT_VDESC'               )) then Ffat_vdesc                    := ADataSet.FieldByName('FAT_VDESC').AsFloat;
    if Assigned(ADataSet.FindField('FAT_VLIQ'                )) then Ffat_vliq                     := ADataSet.FieldByName('FAT_VLIQ').AsFloat;
    if Assigned(ADataSet.FindField('NFE_VERSAO'              )) then Fnfe_versao                   := Trim(ADataSet.FieldByName('NFE_VERSAO').AsString);
    if Assigned(ADataSet.FindField('NFE_TPEMIS'              )) then Fnfe_tpemis                   := Trim(ADataSet.FieldByName('NFE_TPEMIS').AsString);
    if Assigned(ADataSet.FindField('NFE_TPAMB'               )) then Fnfe_tpamb                    := Trim(ADataSet.FieldByName('NFE_TPAMB').AsString);
    if Assigned(ADataSet.FindField('TR_RNTC'                 )) then Ftr_rntc                      := Trim(ADataSet.FieldByName('TR_RNTC').AsString);
    if Assigned(ADataSet.FindField('NFE_CSTAT'               )) then Fnfe_cstat                    := ADataSet.FieldByName('NFE_CSTAT').AsInteger;
    if Assigned(ADataSet.FindField('OBS_BOL1'                )) then Fobs_bol1                     := Trim(ADataSet.FieldByName('OBS_BOL1').AsString);
    if Assigned(ADataSet.FindField('CL_CLULTIMACOMPRA'       )) then Fcl_clultimacompra            := Trim(ADataSet.FieldByName('CL_CLULTIMACOMPRA').AsString);
    if Assigned(ADataSet.FindField('CL_STATUS_F'             )) then Fcl_status_f                  := Trim(ADataSet.FieldByName('CL_STATUS_F').AsString);
    if Assigned(ADataSet.FindField('LOTE_FAT'                )) then Flote_fat                     := ADataSet.FieldByName('LOTE_FAT').AsInteger;
    if Assigned(ADataSet.FindField('ID_AJUSTE'               )) then Fid_ajuste                    := ADataSet.FieldByName('ID_AJUSTE').AsInteger;
    if Assigned(ADataSet.FindField('VICMDESON'               )) then Fvicmdeson                    := ADataSet.FieldByName('VICMDESON').AsFloat;
    if Assigned(ADataSet.FindField('FINALIDADEID'            )) then Ffinalidadeid                 := ADataSet.FieldByName('FINALIDADEID').AsInteger;
    if Assigned(ADataSet.FindField('TIPO_SEGURO'             )) then Ftipo_seguro                  := Trim(ADataSet.FieldByName('TIPO_SEGURO').AsString);
    if Assigned(ADataSet.FindField('TIPO_OUTDESP'            )) then Ftipo_outdesp                 := Trim(ADataSet.FieldByName('TIPO_OUTDESP').AsString);
    if Assigned(ADataSet.FindField('TIPO_FRETE'              )) then Ftipo_frete                   := Trim(ADataSet.FieldByName('TIPO_FRETE').AsString);
    if Assigned(ADataSet.FindField('CL_GERAR_PONTOS'         )) then Fcl_gerar_pontos              := Trim(ADataSet.FieldByName('CL_GERAR_PONTOS').AsString);
    if Assigned(ADataSet.FindField('TOTAIS_COM_DESON'        )) then Ftotais_com_deson             := Trim(ADataSet.FieldByName('TOTAIS_COM_DESON').AsString);
    if Assigned(ADataSet.FindField('IMPORT_XML'              )) then Fimport_xml                   := Trim(ADataSet.FieldByName('IMPORT_XML').AsString);
    if Assigned(ADataSet.FindField('EFDRESTCOMPLICMS_ID'     )) then Fefdrestcomplicms_id          := ADataSet.FieldByName('EFDRESTCOMPLICMS_ID').AsInteger;
    if Assigned(ADataSet.FindField('INDINTERMED'             )) then Findintermed                  := Trim(ADataSet.FieldByName('INDINTERMED').AsString);
    if Assigned(ADataSet.FindField('INFINTERMED_CNPJ'        )) then Finfintermed_cnpj             := Trim(ADataSet.FieldByName('INFINTERMED_CNPJ').AsString);
    if Assigned(ADataSet.FindField('INFINTERMED_IDCADINTTRAN')) then Finfintermed_idcadinttran     := Trim(ADataSet.FieldByName('INFINTERMED_IDCADINTTRAN').AsString);
    if Assigned(ADataSet.FindField('CONF_BC'                 )) then Fconf_bc.Text                 := Trim(ADataSet.FieldByName('CONF_BC').AsString);
    if Assigned(ADataSet.FindField('VPISDESON'               )) then Fvpisdeson                    := ADataSet.FieldByName('VPISDESON').AsFloat;
    if Assigned(ADataSet.FindField('VCOFINSDESON'            )) then Fvcofinsdeson                 := ADataSet.FieldByName('VCOFINSDESON').AsFloat;
    if Assigned(ADataSet.FindField('CONF_ISUF'               )) then Fconf_isuf                    := Trim(ADataSet.FieldByName('CONF_ISUF').AsString);
    if Assigned(ADataSet.FindField('COMPRA_XNEMP'            )) then Fcompra_xnemp                 := Trim(ADataSet.FieldByName('COMPRA_XNEMP').AsString);
    if Assigned(ADataSet.FindField('COMPRA_XPED'             )) then Fcompra_xped                  := Trim(ADataSet.FieldByName('COMPRA_XPED').AsString);
    if Assigned(ADataSet.FindField('COMPRA_XCONT'            )) then Fcompra_xcont                 := Trim(ADataSet.FieldByName('COMPRA_XCONT').AsString);
    if Assigned(ADataSet.FindField('TIPO_DESPPF'             )) then Ftipo_desppf                  := Trim(ADataSet.FieldByName('TIPO_DESPPF').AsString);
    if Assigned(ADataSet.FindField('VRETPIS'                 )) then Fvretpis                      := ADataSet.FieldByName('VRETPIS').AsFloat;
    if Assigned(ADataSet.FindField('VRETCOFINS'              )) then Fvretcofins                   := ADataSet.FieldByName('VRETCOFINS').AsFloat;
    if Assigned(ADataSet.FindField('VRETCSLL'                )) then Fvretcsll                     := ADataSet.FieldByName('VRETCSLL').AsFloat;
    if Assigned(ADataSet.FindField('VBCRETPREV'              )) then Fvbcretprev                   := ADataSet.FieldByName('VBCRETPREV').AsFloat;
    if Assigned(ADataSet.FindField('VRETPREV'                )) then Fvretprev                     := ADataSet.FieldByName('VRETPREV').AsFloat;
    if Assigned(ADataSet.FindField('QBCMONO'                 )) then Fqbcmono                      := ADataSet.FieldByName('QBCMONO').AsFloat;
    if Assigned(ADataSet.FindField('VICMSMONO'               )) then Fvicmsmono                    := ADataSet.FieldByName('VICMSMONO').AsFloat;
    if Assigned(ADataSet.FindField('QBCMONORETEN'            )) then Fqbcmonoreten                 := ADataSet.FieldByName('QBCMONORETEN').AsFloat;
    if Assigned(ADataSet.FindField('VICMSMONORETEN'          )) then Fvicmsmonoreten               := ADataSet.FieldByName('VICMSMONORETEN').AsFloat;
    if Assigned(ADataSet.FindField('QBCMONORET'              )) then Fqbcmonoret                   := ADataSet.FieldByName('QBCMONORET').AsFloat;
    if Assigned(ADataSet.FindField('VICMSMONORET'            )) then Fvicmsmonoret                 := ADataSet.FieldByName('VICMSMONORET').AsFloat;
    if Assigned(ADataSet.FindField('RET_FED'                 )) then Fret_fed                      := ADataSet.FieldByName('RET_FED').AsInteger;
    if Assigned(ADataSet.FindField('COD_CLI_PED'             )) then Fcod_cli_ped                  := ADataSet.FieldByName('COD_CLI_PED').AsInteger;
    if Assigned(ADataSet.FindField('OP_INTERNA_ID'           )) then Fop_interna_id                := Trim(ADataSet.FieldByName('OP_INTERNA_ID').AsString);
    if Assigned(ADataSet.FindField('CMUNFG'                  )) then Fcmunfg                       := ADataSet.FieldByName('CMUNFG').AsInteger;
    if Assigned(ADataSet.FindField('CMUNFGIBS'               )) then Fcmunfgibs                    := ADataSet.FieldByName('CMUNFGIBS').AsInteger;
    if Assigned(ADataSet.FindField('DPREVENTREGA'            )) then Fdpreventrega                 := ADataSet.FieldByName('DPREVENTREGA').AsDateTime;
    if Assigned(ADataSet.FindField('VNFTOT'                  )) then Fvnftot                       := ADataSet.FieldByName('VNFTOT').AsFloat;
    if Assigned(ADataSet.FindField('VBCIBSCBS'               )) then Fvbcibscbs                    := ADataSet.FieldByName('VBCIBSCBS').AsFloat;
    if Assigned(ADataSet.FindField('IBSUF_VDIF'              )) then Fibsuf_vdif                   := ADataSet.FieldByName('IBSUF_VDIF').AsFloat;
    if Assigned(ADataSet.FindField('IBSUF_VDEVTRIB'          )) then Fibsuf_vdevtrib               := ADataSet.FieldByName('IBSUF_VDEVTRIB').AsFloat;
    if Assigned(ADataSet.FindField('VIBSUF'                  )) then Fvibsuf                       := ADataSet.FieldByName('VIBSUF').AsFloat;
    if Assigned(ADataSet.FindField('IBSMUN_VDIF'             )) then Fibsmun_vdif                  := ADataSet.FieldByName('IBSMUN_VDIF').AsFloat;
    if Assigned(ADataSet.FindField('IBSMUN_VDEVTRIB'         )) then Fibsmun_vdevtrib              := ADataSet.FieldByName('IBSMUN_VDEVTRIB').AsFloat;
    if Assigned(ADataSet.FindField('VIBSMUN'                 )) then Fvibsmun                      := ADataSet.FieldByName('VIBSMUN').AsFloat;
    if Assigned(ADataSet.FindField('VIBS'                    )) then Fvibs                         := ADataSet.FieldByName('VIBS').AsFloat;
    if Assigned(ADataSet.FindField('IBS_VCREDPRES'           )) then Fibs_vcredpres                := ADataSet.FieldByName('IBS_VCREDPRES').AsFloat;
    if Assigned(ADataSet.FindField('IBS_VCREDPRESCONDSUS'    )) then Fibs_vcredprescondsus         := ADataSet.FieldByName('IBS_VCREDPRESCONDSUS').AsFloat;
    if Assigned(ADataSet.FindField('CBS_VDIF'                )) then Fcbs_vdif                     := ADataSet.FieldByName('CBS_VDIF').AsFloat;
    if Assigned(ADataSet.FindField('CBS_VDEVTRIB'            )) then Fcbs_vdevtrib                 := ADataSet.FieldByName('CBS_VDEVTRIB').AsFloat;
    if Assigned(ADataSet.FindField('VCBS'                    )) then Fvcbs                         := ADataSet.FieldByName('VCBS').AsFloat;
    if Assigned(ADataSet.FindField('CBS_VCREDPRES'           )) then Fcbs_vcredpres                := ADataSet.FieldByName('CBS_VCREDPRES').AsFloat;
    if Assigned(ADataSet.FindField('CBS_VCREDPRESCONDSUS'    )) then Fcbs_vcredprescondsus         := ADataSet.FieldByName('CBS_VCREDPRESCONDSUS').AsFloat;
    if Assigned(ADataSet.FindField('VIBSMONO'                )) then Fvibsmono                     := ADataSet.FieldByName('VIBSMONO').AsFloat;
    if Assigned(ADataSet.FindField('VCBSMONO'                )) then Fvcbsmono                     := ADataSet.FieldByName('VCBSMONO').AsFloat;
    if Assigned(ADataSet.FindField('VIBSMONORETEN'           )) then Fvibsmonoreten                := ADataSet.FieldByName('VIBSMONORETEN').AsFloat;
    if Assigned(ADataSet.FindField('VCBSMONORETEN'           )) then Fvcbsmonoreten                := ADataSet.FieldByName('VCBSMONORETEN').AsFloat;
    if Assigned(ADataSet.FindField('VIBSMONORET'             )) then Fvibsmonoret                  := ADataSet.FieldByName('VIBSMONORET').AsFloat;
    if Assigned(ADataSet.FindField('VCBSMONORET'             )) then Fvcbsmonoret                  := ADataSet.FieldByName('VCBSMONORET').AsFloat;
    if Assigned(ADataSet.FindField('VIBSESTCRED'             )) then Fvibsestcred                  := ADataSet.FieldByName('VIBSESTCRED').AsFloat;
    if Assigned(ADataSet.FindField('VCBSESTCRED'             )) then Fvcbsestcred                  := ADataSet.FieldByName('VCBSESTCRED').AsFloat;
    if Assigned(ADataSet.FindField('VIS'                     )) then Fvis                          := ADataSet.FieldByName('VIS').AsFloat;
    if Assigned(ADataSet.FindField('CINDOP'                  )) then Fcindop                       := Trim(ADataSet.FieldByName('CINDOP').AsString);

    if Assigned(ADataSet.FindField('TPREGIMEIBSCBS')) then
    begin
      if ADataSet.FieldByName('TPREGIMEIBSCBS').IsNull then
        Ftpregimeibscbs := Null
      else
        Ftpregimeibscbs := ADataSet.FieldByName('TPREGIMEIBSCBS').AsInteger;
    end;

    if Assigned(ADataSet.FindField('TPNFCREDITO')) then
    begin
      if ADataSet.FieldByName('TPNFCREDITO').IsNull then
        Ftpnfcredito := Null
      else
        Ftpnfcredito := ADataSet.FieldByName('TPNFCREDITO').AsInteger;
    end;

    if Assigned(ADataSet.FindField('TPNFDEBITO')) then
    begin
      if ADataSet.FieldByName('TPNFDEBITO').IsNull then
        Ftpnfdebito := Null
      else
        Ftpnfdebito := ADataSet.FieldByName('TPNFDEBITO').AsInteger;
    end;

    if Assigned(ADataSet.FindField('VIBSSN')) then
    begin
      if ADataSet.FieldByName('VIBSSN').IsNull then
        Fvibssn := Null
      else
        Fvibssn := ADataSet.FieldByName('VIBSSN').AsFloat;
    end;

    if Assigned(ADataSet.FindField('VCBSSN')) then
    begin
      if ADataSet.FieldByName('VCBSSN').IsNull then
        Fvcbssn := Null
      else
        Fvcbssn := ADataSet.FieldByName('VCBSSN').AsFloat;
    end;

    if Assigned(ADataSet.FindField('PC_CORTE_SIT')) then
    begin
      if ADataSet.FieldByName('PC_CORTE_SIT').IsNull then
        Fpc_corte_sit := Null
      else
        Fpc_corte_sit := ADataSet.FieldByName('PC_CORTE_SIT').AsInteger;
    end;
  end;
end;

function TNotafiscal_class.SetValuesInParams(ADataSet: TIBQuery; AcheckParams: Boolean): TIBQuery;
begin
  Result := ADataSet;

  if not AcheckParams then
  begin
    ADataSet.ParamByName('COD_NF').AsInteger                  := Fcod_nf;
    ADataSet.ParamByName('COD_EMPRESA').AsInteger             := Fcod_empresa;
    ADataSet.ParamByName('NATUREZA_NF').AsString              := Copy(Fnatureza_nf             , 1, 1);
    ADataSet.ParamByName('TIPO_NF').AsString                  := Copy(Ftipo_nf                 , 1, 1);
    ADataSet.ParamByName('NUM_NF').AsInteger                  := Fnum_nf;
    ADataSet.ParamByName('SERIE').AsString                    := Copy(Fserie                   , 1, 5);
    ADataSet.ParamByName('CODIGO_NOP').AsFloat                := Fcodigo_nop;
    ADataSet.ParamByName('DESC_NATOP').AsString               := Copy(Fdesc_natop              , 1, 128);
    ADataSet.ParamByName('CODIGO_TR').AsInteger               := Fcodigo_tr;
    ADataSet.ParamByName('COD_CLIENTE').AsInteger             := Fcod_cliente;
    ADataSet.ParamByName('COD_COND_PAG').AsInteger            := Fcod_cond_pag;
    ADataSet.ParamByName('COD_VENDEDOR').AsInteger            := Fcod_vendedor;
    ADataSet.ParamByName('NUM_NFEM').AsInteger                := Fnum_nfem;
    ADataSet.ParamByName('DATA_CONTABIL').AsDateTime          := Fdata_contabil;
    ADataSet.ParamByName('DATA_LANC').AsDateTime              := Fdata_lanc;
    ADataSet.ParamByName('DATA_ENT_SAIDA').AsDateTime         := Fdata_ent_saida;
    ADataSet.ParamByName('HORA_ENT_SAIDA').AsDateTime         := Fhora_ent_saida;
    ADataSet.ParamByName('VALOR_TOTAL').AsFloat               := Fvalor_total;
    ADataSet.ParamByName('VALOR_PROD').AsFloat                := Fvalor_prod;
    ADataSet.ParamByName('VALOR_SERV').AsFloat                := Fvalor_serv;
    ADataSet.ParamByName('ALIQ_ICM').AsFloat                  := Faliq_icm;
    ADataSet.ParamByName('BASE_ICM').AsFloat                  := Fbase_icm;
    ADataSet.ParamByName('VALOR_ICM').AsFloat                 := Fvalor_icm;
    ADataSet.ParamByName('VALOR_DESC').AsFloat                := Fvalor_desc;
    ADataSet.ParamByName('VALOR_DESC_P').AsFloat              := Fvalor_desc_p;
    ADataSet.ParamByName('VALOR_DESC_S').AsFloat              := Fvalor_desc_s;
    ADataSet.ParamByName('ALIQ_IRRF').AsFloat                 := Faliq_irrf;
    ADataSet.ParamByName('ALIQ_ISS').AsFloat                  := Faliq_iss;
    ADataSet.ParamByName('BASE_ISS').AsFloat                  := Fbase_iss;
    ADataSet.ParamByName('VALOR_ISS').AsFloat                 := Fvalor_iss;
    ADataSet.ParamByName('BASE_ICMSUB').AsFloat               := Fbase_icmsub;
    ADataSet.ParamByName('VALOR_ICMSUB').AsFloat              := Fvalor_icmsub;
    ADataSet.ParamByName('BASE_IPI').AsFloat                  := Fbase_ipi;
    ADataSet.ParamByName('VALOR_IPI').AsFloat                 := Fvalor_ipi;
    ADataSet.ParamByName('VALOR_FRETE').AsFloat               := Fvalor_frete;
    ADataSet.ParamByName('VALOR_SEGURO').AsFloat              := Fvalor_seguro;
    ADataSet.ParamByName('VALOR_OUT_DESP').AsFloat            := Fvalor_out_desp;
    ADataSet.ParamByName('VALOR_DESP_PF').AsFloat             := Fvalor_desp_pf;
    ADataSet.ParamByName('VALOR_ACRES_FIN').AsFloat           := Fvalor_acres_fin;
    ADataSet.ParamByName('VALOR_PIS').AsFloat                 := Fvalor_pis;
    ADataSet.ParamByName('VALOR_PIS_ST').AsFloat              := Fvalor_pis_st;
    ADataSet.ParamByName('VALOR_COFINS').AsFloat              := Fvalor_cofins;
    ADataSet.ParamByName('VALOR_COFINS_ST').AsFloat           := Fvalor_cofins_st;
    ADataSet.ParamByName('BASE_IRRF').AsFloat                 := Fbase_irrf;
    ADataSet.ParamByName('VALOR_IRRF').AsFloat                := Fvalor_irrf;
    ADataSet.ParamByName('STATUS').AsString                   := Copy(Fstatus                  , 1, 10);
    ADataSet.ParamByName('OBS').AsString                      := Fobs.Text;
    ADataSet.ParamByName('FRETE_BASE_IPI').AsString           := Copy(Ffrete_base_ipi          , 1, 1);
    ADataSet.ParamByName('FRETE_F_NFE').AsString              := Copy(Ffrete_f_nfe             , 1, 1);
    ADataSet.ParamByName('FRETE_BASE_ICM').AsString           := Copy(Ffrete_base_icm          , 1, 1);
    ADataSet.ParamByName('FRETECONTA_TR').AsString            := Copy(Ffreteconta_tr           , 1, 1);
    ADataSet.ParamByName('PLACA_TR').AsString                 := Copy(Fplaca_tr                , 1, 7);
    ADataSet.ParamByName('UF_PLACA_TR').AsString              := Copy(Fuf_placa_tr             , 1, 2);
    ADataSet.ParamByName('QTDE_VOLUMES_TR').AsInteger         := Fqtde_volumes_tr;
    ADataSet.ParamByName('ESPECIE_TR').AsString               := Copy(Fespecie_tr              , 1, 15);
    ADataSet.ParamByName('MARCA_TR').AsString                 := Copy(Fmarca_tr                , 1, 15);
    ADataSet.ParamByName('NUMERO_TR').AsString                := Copy(Fnumero_tr               , 1, 15);
    ADataSet.ParamByName('CRT').AsString                      := Copy(Fcrt                     , 1, 1);
    ADataSet.ParamByName('RESULTADO_ENVIO').AsString          := Copy(Fresultado_envio         , 1, 30);
    ADataSet.ParamByName('DATA_AUTORIZACAO').AsDateTime       := Fdata_autorizacao;
    ADataSet.ParamByName('SITUACAO_NFE').AsString             := Copy(Fsituacao_nfe            , 1, 40);
    ADataSet.ParamByName('DIGEST').AsString                   := Copy(Fdigest                  , 1, 40);
    ADataSet.ParamByName('PROTOCOLO').AsString                := Copy(Fprotocolo               , 1, 40);
    ADataSet.ParamByName('CODIGOERRO').AsString               := Copy(Fcodigoerro              , 1, 10);
    ADataSet.ParamByName('DESCRICAOERRO').AsString            := Copy(Fdescricaoerro           , 1, 50);
    ADataSet.ParamByName('TEMPORESPOSTA').AsInteger           := Ftemporesposta;
    ADataSet.ParamByName('HORA_ENVIO').AsString               := Copy(Fhora_envio              , 1, 8);
    ADataSet.ParamByName('TIPONFE').AsString                  := Copy(Ftiponfe                 , 1, 40);
    ADataSet.ParamByName('DANFEIMPRESSO').AsString            := Copy(Fdanfeimpresso           , 1, 5);
    ADataSet.ParamByName('DATAHORA_ENVIO').AsDateTime         := Fdatahora_envio;
    ADataSet.ParamByName('CHAVE_NFE').AsString                := Copy(Fchave_nfe               , 1, 60);
    ADataSet.ParamByName('SEL_NFE').AsInteger                 := Fsel_nfe;
    ADataSet.ParamByName('N_FORM_SEGURANCA').AsInteger        := Fn_form_seguranca;
    ADataSet.ParamByName('NUM_NF_VNDANT').AsInteger           := Fnum_nf_vndant;
    ADataSet.ParamByName('SUB_SERIEANT').AsInteger            := Fsub_serieant;
    ADataSet.ParamByName('JUST_CANCELAMENTO').AsString        := Copy(Fjust_cancelamento       , 1, 61);
    ADataSet.ParamByName('MODELO_NF').AsString                := Copy(Fmodelo_nf               , 1, 3);
    ADataSet.ParamByName('SUBSERIE').AsString                 := Copy(Fsubserie                , 1, 5);
    ADataSet.ParamByName('COM_PROD').AsString                 := Copy(Fcom_prod                , 1, 1);
    ADataSet.ParamByName('COM_SERV').AsString                 := Copy(Fcom_serv                , 1, 1);
    ADataSet.ParamByName('INUTILNFANT').AsString              := Copy(Finutilnfant             , 1, 1);
    ADataSet.ParamByName('EMISSAO_PROPRIA').AsString          := Copy(Femissao_propria         , 1, 1);
    ADataSet.ParamByName('NUM_PED').AsInteger                 := Fnum_ped;
    ADataSet.ParamByName('ANTEC_TRIB').AsString               := Copy(Fantec_trib              , 1, 1);
    ADataSet.ParamByName('DEVOLUCAO').AsString                := Copy(Fdevolucao               , 1, 3);
    ADataSet.ParamByName('BENEF_FISCAL').AsString             := Copy(Fbenef_fiscal            , 1, 1);
    ADataSet.ParamByName('CONF_ENT').AsString                 := Copy(Fconf_ent                , 1, 1);
    ADataSet.ParamByName('TP_NF').AsString                    := Copy(Ftp_nf                   , 1, 1);
    ADataSet.ParamByName('DA').AsString                       := Copy(Fda                      , 1, 1);
    ADataSet.ParamByName('MNF').AsString                      := Copy(Fmnf                     , 1, 1);
    ADataSet.ParamByName('COD_USUARIO').AsInteger             := Fcod_usuario;
    ADataSet.ParamByName('EXTEMPORANEO').AsString             := Copy(Fextemporaneo            , 1, 1);
    ADataSet.ParamByName('TIPO_EMISSAO').AsString             := Copy(Ftipo_emissao            , 1, 1);
    ADataSet.ParamByName('NUM_NF_EMT').AsInteger              := Fnum_nf_emt;
    ADataSet.ParamByName('SERIE_EMT').AsString                := Copy(Fserie_emt               , 1, 5);
    ADataSet.ParamByName('COD_NF_REF').AsInteger              := Fcod_nf_ref;
    ADataSet.ParamByName('NUM_NF_COMPL').AsInteger            := Fnum_nf_compl;
    ADataSet.ParamByName('SERIE_COMPL').AsString              := Copy(Fserie_compl             , 1, 5);
    ADataSet.ParamByName('TIPO_DESCONTO').AsString            := Copy(Ftipo_desconto           , 1, 1);
    ADataSet.ParamByName('PESO_B').AsFloat                    := Fpeso_b;
    ADataSet.ParamByName('PESO_L').AsFloat                    := Fpeso_l;
    ADataSet.ParamByName('N_COMANDO').AsInteger               := Fn_comando;
    ADataSet.ParamByName('ATIVO').AsInteger                   := Fativo;
    ADataSet.ParamByName('COD_CONS').AsString                 := Copy(Fcod_cons                , 1, 2);
    ADataSet.ParamByName('VL_FORN').AsFloat                   := Fvl_forn;
    ADataSet.ParamByName('VL_TERC').AsFloat                   := Fvl_terc;
    ADataSet.ParamByName('TP_LIGACAO').AsInteger              := Ftp_ligacao;
    ADataSet.ParamByName('COD_GRUPO_TENSAO').AsString         := Copy(Fcod_grupo_tensao        , 1, 2);
    ADataSet.ParamByName('CST_DESPESA').AsString              := Copy(Fcst_despesa             , 1, 3);
    ADataSet.ParamByName('VL_SERV').AsFloat                   := Fvl_serv;
    ADataSet.ParamByName('VL_SERV_NT').AsFloat                := Fvl_serv_nt;
    ADataSet.ParamByName('TP_ASSINANTE').AsString             := Copy(Ftp_assinante            , 1, 1);
    ADataSet.ParamByName('DADOS_INTERESSE_FISCO').AsString    := Fdados_interesse_fisco.Text;
    ADataSet.ParamByName('DADOS_LANCAMENTO_FISCAL').AsString  := Fdados_lancamento_fiscal.Text;
    ADataSet.ParamByName('NFE_CMSG').AsInteger                := Fnfe_cmsg;
    ADataSet.ParamByName('NFE_XMSG').AsString                 := Copy(Fnfe_xmsg                , 1, 200);
    ADataSet.ParamByName('NFE_DHCONT').AsDateTime             := Fnfe_dhcont;
    ADataSet.ParamByName('NFE_XJUST').AsString                := Copy(Fnfe_xjust               , 1, 256);
    ADataSet.ParamByName('NFE_DPEC_CSTAT').AsInteger          := Fnfe_dpec_cstat;
    ADataSet.ParamByName('NFE_DPEC_XMOTIVO').AsString         := Copy(Fnfe_dpec_xmotivo        , 1, 256);
    ADataSet.ParamByName('NFE_DPEC_NREGDPEC').AsString        := Copy(Fnfe_dpec_nregdpec       , 1, 17);
    ADataSet.ParamByName('ALIQ_ICM_SIMPLES').AsFloat          := Faliq_icm_simples;
    ADataSet.ParamByName('BASE_ICM_SIMPLES').AsFloat          := Fbase_icm_simples;
    ADataSet.ParamByName('VALOR_ICM_SIMPLES').AsFloat         := Fvalor_icm_simples;
    ADataSet.ParamByName('INSCRICAO_SUBSTITUTO').AsString     := Copy(Finscricao_substituto    , 1, 18);
    ADataSet.ParamByName('CNAE_FISCAL').AsString              := Copy(Fcnae_fiscal             , 1, 7);
    ADataSet.ParamByName('IM_EMP').AsString                   := Copy(Fim_emp                  , 1, 18);
    ADataSet.ParamByName('NUM_GERADO').AsString               := Copy(Fnum_gerado              , 1, 1);
    ADataSet.ParamByName('N_CAIXA').AsInteger                 := Fn_caixa;
    ADataSet.ParamByName('INF_CORPO_V').AsString              := Finf_corpo_v.Text;
    ADataSet.ParamByName('NPED').AsInteger                    := Fnped;
    ADataSet.ParamByName('TIPO_PED').AsString                 := Copy(Ftipo_ped                , 1, 3);
    ADataSet.ParamByName('LOTE_NFE').AsInteger                := Flote_nfe;
    ADataSet.ParamByName('IPI_BASE_ICM').AsString             := Copy(Fipi_base_icm            , 1, 1);
    ADataSet.ParamByName('CONF_PISCOFINS').AsString           := Copy(Fconf_piscofins          , 1, 1);
    ADataSet.ParamByName('COMPLEMENTAR_ENT').AsString         := Copy(Fcomplementar_ent        , 1, 1);
    ADataSet.ParamByName('TEM_PISCOFINS_ST').AsString         := Copy(Ftem_piscofins_st        , 1, 1);
    ADataSet.ParamByName('ADD_PISCOFINS_ST_TOTALNF').AsString := Copy(Fadd_piscofins_st_totalnf, 1, 1);
    ADataSet.ParamByName('VALOR_II').AsFloat                  := Fvalor_ii;
    ADataSet.ParamByName('PATH_XML_IMPORT').AsString          := Copy(Fpath_xml_import         , 1, 256);
    ADataSet.ParamByName('COD_CARGA').AsInteger               := Fcod_carga;
    ADataSet.ParamByName('COD_DEVOLUCAO').AsInteger           := Fcod_devolucao;
    ADataSet.ParamByName('COD_NF_REM_VFE').AsInteger          := Fcod_nf_rem_vfe;
    ADataSet.ParamByName('NFE_RECIBO').AsString               := Copy(Fnfe_recibo              , 1, 20);
    ADataSet.ParamByName('STAT_NFERECIBO').AsString           := Copy(Fstat_nferecibo          , 1, 20);
    ADataSet.ParamByName('UFEMBARQ').AsString                 := Copy(Fufembarq                , 1, 2);
    ADataSet.ParamByName('XLOCEMBARQ').AsString               := Copy(Fxlocembarq              , 1, 60);
    ADataSet.ParamByName('SEM_SERIE').AsString                := Copy(Fsem_serie               , 1, 1);
    ADataSet.ParamByName('CONSUMIDOR_FINAL').AsString         := Copy(Fconsumidor_final        , 1, 1);
    ADataSet.ParamByName('VERIFICAR_MUD_CFOP').AsString       := Copy(Fverificar_mud_cfop      , 1, 1);
    ADataSet.ParamByName('VTOTTRIB').AsFloat                  := Fvtottrib;
    ADataSet.ParamByName('COD_NF_TRANSF').AsInteger           := Fcod_nf_transf;
    ADataSet.ParamByName('COD_EMP_TRANSF').AsInteger          := Fcod_emp_transf;
    ADataSet.ParamByName('DUP_XML_ENTRADA').AsString          := Fdup_xml_entrada.Text;
    ADataSet.ParamByName('COD_PRODUCAO_MP').AsInteger         := Fcod_producao_mp;
    ADataSet.ParamByName('SOMENSERV').AsString                := Copy(Fsomenserv               , 1, 1);
    ADataSet.ParamByName('MOD_DES_BH').AsString               := Copy(Fmod_des_bh              , 1, 2);
    ADataSet.ParamByName('CHAVE_NFSE').AsString               := Copy(Fchave_nfse              , 1, 60);
    ADataSet.ParamByName('MOTIVO_NAO_RETENCAO').AsString      := Copy(Fmotivo_nao_retencao     , 1, 2);
    ADataSet.ParamByName('TIPO_REC_ISSQN').AsString           := Copy(Ftipo_rec_issqn          , 1, 1);
    ADataSet.ParamByName('LOCAL_INCIDENCIA').AsInteger        := Flocal_incidencia;
    ADataSet.ParamByName('ID_MODELO21').AsString              := Copy(Fid_modelo21             , 1, 6);
    ADataSet.ParamByName('LOTE_CONFERENCIA').AsInteger        := Flote_conferencia;
    ADataSet.ParamByName('HORA_EMISSAO').AsString             := Copy(Fhora_emissao            , 1, 8);
    ADataSet.ParamByName('NFE_INDPRES').AsString              := Copy(Fnfe_indpres             , 1, 1);
    ADataSet.ParamByName('NFE_IDDEST').AsString               := Copy(Fnfe_iddest              , 1, 1);
    ADataSet.ParamByName('XLOCDESPACHO').AsString             := Copy(Fxlocdespacho            , 1, 60);
    ADataSet.ParamByName('DATA_ESTOQUE').AsDateTime           := Fdata_estoque;
    ADataSet.ParamByName('VFCPUFDEST').AsFloat                := Fvfcpufdest;
    ADataSet.ParamByName('VICMSUFDEST').AsFloat               := Fvicmsufdest;
    ADataSet.ParamByName('VICMSUFREMET').AsFloat              := Fvicmsufremet;
    ADataSet.ParamByName('NFE_INDIEDEST').AsInteger           := Fnfe_indiedest;
    ADataSet.ParamByName('TPIMP').AsInteger                   := Ftpimp;
    ADataSet.ParamByName('XML_NFE').AsString                  := Fxml_nfe.Text;
    ADataSet.ParamByName('CNFE').AsInteger                    := Fcnfe;
    ADataSet.ParamByName('FCP_VFCP').AsFloat                  := Ffcp_vfcp;
    ADataSet.ParamByName('FCP_VFCPST').AsFloat                := Ffcp_vfcpst;
    ADataSet.ParamByName('FCP_VFCPSTRET').AsFloat             := Ffcp_vfcpstret;
    ADataSet.ParamByName('IPI_VIPIDEVOL').AsFloat             := Fipi_vipidevol;
    ADataSet.ParamByName('NOME_CLIENTE').AsString             := Copy(Fnome_cliente            , 1, 60);
    ADataSet.ParamByName('RAZAO').AsString                    := Copy(Frazao                   , 1, 60);
    ADataSet.ParamByName('CPFCGC').AsString                   := Copy(Fcpfcgc                  , 1, 14);
    ADataSet.ParamByName('DEST_IDESTRANGEIRO').AsString       := Copy(Fdest_idestrangeiro      , 1, 20);
    ADataSet.ParamByName('DEST_ISUF').AsString                := Copy(Fdest_isuf               , 1, 9);
    ADataSet.ParamByName('DEST_IM').AsString                  := Copy(Fdest_im                 , 1, 15);
    ADataSet.ParamByName('DEST_EMAIL').AsString               := Copy(Fdest_email              , 1, 60);
    ADataSet.ParamByName('DEST_XLGR').AsString                := Copy(Fdest_xlgr               , 1, 60);
    ADataSet.ParamByName('DEST_NRO').AsString                 := Copy(Fdest_nro                , 1, 60);
    ADataSet.ParamByName('DEST_XCPL').AsString                := Copy(Fdest_xcpl               , 1, 60);
    ADataSet.ParamByName('DEST_XBAIRRO').AsString             := Copy(Fdest_xbairro            , 1, 60);
    ADataSet.ParamByName('DEST_CMUN').AsInteger               := Fdest_cmun;
    ADataSet.ParamByName('DEST_XMUN').AsString                := Copy(Fdest_xmun               , 1, 60);
    ADataSet.ParamByName('DEST_UF').AsString                  := Copy(Fdest_uf                 , 1, 2);
    ADataSet.ParamByName('DEST_CEP').AsString                 := Copy(Fdest_cep                , 1, 8);
    ADataSet.ParamByName('DEST_CPAIS').AsInteger              := Fdest_cpais;
    ADataSet.ParamByName('DEST_XPAIS').AsString               := Copy(Fdest_xpais              , 1, 60);
    ADataSet.ParamByName('DEST_FONE').AsString                := Copy(Fdest_fone               , 1, 14);
    ADataSet.ParamByName('INSC_EST').AsString                 := Copy(Finsc_est                , 1, 14);
    ADataSet.ParamByName('DEST_SEQID').AsInteger              := Fdest_seqid;
    ADataSet.ParamByName('PAG_VTROCO').AsFloat                := Fpag_vtroco;
    ADataSet.ParamByName('FAT_NFAT').AsString                 := Copy(Ffat_nfat                , 1, 60);
    ADataSet.ParamByName('FAT_VORIG').AsFloat                 := Ffat_vorig;
    ADataSet.ParamByName('FAT_VDESC').AsFloat                 := Ffat_vdesc;
    ADataSet.ParamByName('FAT_VLIQ').AsFloat                  := Ffat_vliq;
    ADataSet.ParamByName('NFE_VERSAO').AsString               := Copy(Fnfe_versao              , 1, 8);
    ADataSet.ParamByName('NFE_TPEMIS').AsString               := Copy(Fnfe_tpemis              , 1, 1);
    ADataSet.ParamByName('NFE_TPAMB').AsString                := Copy(Fnfe_tpamb               , 1, 1);
    ADataSet.ParamByName('TR_RNTC').AsString                  := Copy(Ftr_rntc                 , 1, 20);
    ADataSet.ParamByName('NFE_CSTAT').AsInteger               := Fnfe_cstat;
    ADataSet.ParamByName('OBS_BOL1').AsString                 := Copy(Fobs_bol1                , 1, 45);
    ADataSet.ParamByName('CL_CLULTIMACOMPRA').AsString        := Copy(Fcl_clultimacompra       , 1, 2);
    ADataSet.ParamByName('CL_STATUS_F').AsString              := Copy(Fcl_status_f             , 1, 10);
    ADataSet.ParamByName('LOTE_FAT').AsInteger                := Flote_fat;
    ADataSet.ParamByName('ID_AJUSTE').AsInteger               := Fid_ajuste;
    ADataSet.ParamByName('VICMDESON').AsFloat                 := Fvicmdeson;
    ADataSet.ParamByName('FINALIDADEID').AsInteger            := Ffinalidadeid;
    ADataSet.ParamByName('TIPO_SEGURO').AsString              := Copy(Ftipo_seguro             , 1, 1);
    ADataSet.ParamByName('TIPO_OUTDESP').AsString             := Copy(Ftipo_outdesp            , 1, 1);
    ADataSet.ParamByName('TIPO_FRETE').AsString               := Copy(Ftipo_frete              , 1, 1);
    ADataSet.ParamByName('CL_GERAR_PONTOS').AsString          := Copy(Fcl_gerar_pontos         , 1, 1);
    ADataSet.ParamByName('TOTAIS_COM_DESON').AsString         := Copy(Ftotais_com_deson        , 1, 1);
    ADataSet.ParamByName('IMPORT_XML').AsString               := Copy(Fimport_xml              , 1, 16);
    ADataSet.ParamByName('EFDRESTCOMPLICMS_ID').AsInteger     := Fefdrestcomplicms_id;
    ADataSet.ParamByName('INDINTERMED').AsString              := Copy(Findintermed             , 1, 1);
    ADataSet.ParamByName('INFINTERMED_CNPJ').AsString         := Copy(Finfintermed_cnpj        , 1, 14);
    ADataSet.ParamByName('INFINTERMED_IDCADINTTRAN').AsString := Copy(Finfintermed_idcadinttran, 1, 60);
    ADataSet.ParamByName('CONF_BC').AsString                  := Fconf_bc.Text;
    ADataSet.ParamByName('VPISDESON').AsFloat                 := Fvpisdeson;
    ADataSet.ParamByName('VCOFINSDESON').AsFloat              := Fvcofinsdeson;
    ADataSet.ParamByName('CONF_ISUF').AsString                := Copy(Fconf_isuf               , 1, 1);
    ADataSet.ParamByName('COMPRA_XNEMP').AsString             := Copy(Fcompra_xnemp            , 1, 22);
    ADataSet.ParamByName('COMPRA_XPED').AsString              := Copy(Fcompra_xped             , 1, 60);
    ADataSet.ParamByName('COMPRA_XCONT').AsString             := Copy(Fcompra_xcont            , 1, 60);
    ADataSet.ParamByName('TIPO_DESPPF').AsString              := Copy(Ftipo_desppf             , 1, 1);
    ADataSet.ParamByName('VRETPIS').AsFloat                   := Fvretpis;
    ADataSet.ParamByName('VRETCOFINS').AsFloat                := Fvretcofins;
    ADataSet.ParamByName('VRETCSLL').AsFloat                  := Fvretcsll;
    ADataSet.ParamByName('VBCRETPREV').AsFloat                := Fvbcretprev;
    ADataSet.ParamByName('VRETPREV').AsFloat                  := Fvretprev;
    ADataSet.ParamByName('QBCMONO').AsFloat                   := Fqbcmono;
    ADataSet.ParamByName('VICMSMONO').AsFloat                 := Fvicmsmono;
    ADataSet.ParamByName('QBCMONORETEN').AsFloat              := Fqbcmonoreten;
    ADataSet.ParamByName('VICMSMONORETEN').AsFloat            := Fvicmsmonoreten;
    ADataSet.ParamByName('QBCMONORET').AsFloat                := Fqbcmonoret;
    ADataSet.ParamByName('VICMSMONORET').AsFloat              := Fvicmsmonoret;
    ADataSet.ParamByName('RET_FED').AsInteger                 := Fret_fed;
    ADataSet.ParamByName('COD_CLI_PED').AsInteger             := Fcod_cli_ped;
    ADataSet.ParamByName('OP_INTERNA_ID').AsString            := Copy(Fop_interna_id           , 1, 36);
    ADataSet.ParamByName('CMUNFG').AsInteger                  := Fcmunfg;
    ADataSet.ParamByName('CMUNFGIBS').AsInteger               := Fcmunfgibs;
    ADataSet.ParamByName('DPREVENTREGA').AsDateTime           := Fdpreventrega;
    ADataSet.ParamByName('VNFTOT').AsFloat                    := Fvnftot;
    ADataSet.ParamByName('VBCIBSCBS').AsFloat                 := Fvbcibscbs;
    ADataSet.ParamByName('IBSUF_VDIF').AsFloat                := Fibsuf_vdif;
    ADataSet.ParamByName('IBSUF_VDEVTRIB').AsFloat            := Fibsuf_vdevtrib;
    ADataSet.ParamByName('VIBSUF').AsFloat                    := Fvibsuf;
    ADataSet.ParamByName('IBSMUN_VDIF').AsFloat               := Fibsmun_vdif;
    ADataSet.ParamByName('IBSMUN_VDEVTRIB').AsFloat           := Fibsmun_vdevtrib;
    ADataSet.ParamByName('VIBSMUN').AsFloat                   := Fvibsmun;
    ADataSet.ParamByName('VIBS').AsFloat                      := Fvibs;
    ADataSet.ParamByName('IBS_VCREDPRES').AsFloat             := Fibs_vcredpres;
    ADataSet.ParamByName('IBS_VCREDPRESCONDSUS').AsFloat      := Fibs_vcredprescondsus;
    ADataSet.ParamByName('CBS_VDIF').AsFloat                  := Fcbs_vdif;
    ADataSet.ParamByName('CBS_VDEVTRIB').AsFloat              := Fcbs_vdevtrib;
    ADataSet.ParamByName('VCBS').AsFloat                      := Fvcbs;
    ADataSet.ParamByName('CBS_VCREDPRES').AsFloat             := Fcbs_vcredpres;
    ADataSet.ParamByName('CBS_VCREDPRESCONDSUS').AsFloat      := Fcbs_vcredprescondsus;
    ADataSet.ParamByName('VIBSMONO').AsFloat                  := Fvibsmono;
    ADataSet.ParamByName('VCBSMONO').AsFloat                  := Fvcbsmono;
    ADataSet.ParamByName('VIBSMONORETEN').AsFloat             := Fvibsmonoreten;
    ADataSet.ParamByName('VCBSMONORETEN').AsFloat             := Fvcbsmonoreten;
    ADataSet.ParamByName('VIBSMONORET').AsFloat               := Fvibsmonoret;
    ADataSet.ParamByName('VCBSMONORET').AsFloat               := Fvcbsmonoret;
    ADataSet.ParamByName('VIBSESTCRED').AsFloat               := Fvibsestcred;
    ADataSet.ParamByName('VCBSESTCRED').AsFloat               := Fvcbsestcred;
    ADataSet.ParamByName('VIS').AsFloat                       := Fvis;
    ADataSet.ParamByName('CINDOP').AsString                   := Copy(Fcindop, 1, 6);

    if VarIsNull(Ftpregimeibscbs) then
      ADataSet.ParamByName('TPREGIMEIBSCBS').Value := Null
    else
      ADataSet.ParamByName('TPREGIMEIBSCBS').AsInteger := Ftpregimeibscbs;

    if VarIsNull(Ftpnfcredito) then
      ADataSet.ParamByName('TPNFCREDITO').Value := Null
    else
      ADataSet.ParamByName('TPNFCREDITO').AsInteger := Ftpnfcredito;

    if VarIsNull(Ftpnfdebito) then
      ADataSet.ParamByName('TPNFDEBITO').Value := Null
    else
      ADataSet.ParamByName('TPNFDEBITO').AsInteger := Ftpnfdebito;

    if VarIsNull(Fvibssn) then
      ADataSet.ParamByName('VIBSSN').Value := Null
    else
      ADataSet.ParamByName('VIBSSN').AsFloat := Fvibssn;

    if VarIsNull(Fvcbssn) then
      ADataSet.ParamByName('VCBSSN').Value := Null
    else
      ADataSet.ParamByName('VCBSSN').AsFloat := Fvcbssn;

    if VarIsNull(Fpc_corte_sit) then
      ADataSet.ParamByName('PC_CORTE_SIT').Value := Null
    else
      ADataSet.ParamByName('PC_CORTE_SIT').AsInteger := Fpc_corte_sit;
  end
  else
  begin
    if Assigned(ADataSet.Params.FindParam('COD_NF'                  )) then   ADataSet.ParamByName('COD_NF').AsInteger                  := Fcod_nf;
    if Assigned(ADataSet.Params.FindParam('COD_EMPRESA'             )) then   ADataSet.ParamByName('COD_EMPRESA').AsInteger             := Fcod_empresa;
    if Assigned(ADataSet.Params.FindParam('NATUREZA_NF'             )) then   ADataSet.ParamByName('NATUREZA_NF').AsString              := Copy(Fnatureza_nf             , 1, 1);
    if Assigned(ADataSet.Params.FindParam('TIPO_NF'                 )) then   ADataSet.ParamByName('TIPO_NF').AsString                  := Copy(Ftipo_nf                 , 1, 1);
    if Assigned(ADataSet.Params.FindParam('NUM_NF'                  )) then   ADataSet.ParamByName('NUM_NF').AsInteger                  := Fnum_nf;
    if Assigned(ADataSet.Params.FindParam('SERIE'                   )) then   ADataSet.ParamByName('SERIE').AsString                    := Copy(Fserie                   , 1, 5);
    if Assigned(ADataSet.Params.FindParam('CODIGO_NOP'              )) then   ADataSet.ParamByName('CODIGO_NOP').AsFloat                := Fcodigo_nop;
    if Assigned(ADataSet.Params.FindParam('DESC_NATOP'              )) then   ADataSet.ParamByName('DESC_NATOP').AsString               := Copy(Fdesc_natop              , 1, 128);
    if Assigned(ADataSet.Params.FindParam('CODIGO_TR'               )) then   ADataSet.ParamByName('CODIGO_TR').AsInteger               := Fcodigo_tr;
    if Assigned(ADataSet.Params.FindParam('COD_CLIENTE'             )) then   ADataSet.ParamByName('COD_CLIENTE').AsInteger             := Fcod_cliente;
    if Assigned(ADataSet.Params.FindParam('COD_COND_PAG'            )) then   ADataSet.ParamByName('COD_COND_PAG').AsInteger            := Fcod_cond_pag;
    if Assigned(ADataSet.Params.FindParam('COD_VENDEDOR'            )) then   ADataSet.ParamByName('COD_VENDEDOR').AsInteger            := Fcod_vendedor;
    if Assigned(ADataSet.Params.FindParam('NUM_NFEM'                )) then   ADataSet.ParamByName('NUM_NFEM').AsInteger                := Fnum_nfem;
    if Assigned(ADataSet.Params.FindParam('DATA_CONTABIL'           )) then   ADataSet.ParamByName('DATA_CONTABIL').AsDateTime          := Fdata_contabil;
    if Assigned(ADataSet.Params.FindParam('DATA_LANC'               )) then   ADataSet.ParamByName('DATA_LANC').AsDateTime              := Fdata_lanc;
    if Assigned(ADataSet.Params.FindParam('DATA_ENT_SAIDA'          )) then   ADataSet.ParamByName('DATA_ENT_SAIDA').AsDateTime         := Fdata_ent_saida;
    if Assigned(ADataSet.Params.FindParam('HORA_ENT_SAIDA'          )) then   ADataSet.ParamByName('HORA_ENT_SAIDA').AsDateTime         := Fhora_ent_saida;
    if Assigned(ADataSet.Params.FindParam('VALOR_TOTAL'             )) then   ADataSet.ParamByName('VALOR_TOTAL').AsFloat               := Fvalor_total;
    if Assigned(ADataSet.Params.FindParam('VALOR_PROD'              )) then   ADataSet.ParamByName('VALOR_PROD').AsFloat                := Fvalor_prod;
    if Assigned(ADataSet.Params.FindParam('VALOR_SERV'              )) then   ADataSet.ParamByName('VALOR_SERV').AsFloat                := Fvalor_serv;
    if Assigned(ADataSet.Params.FindParam('ALIQ_ICM'                )) then   ADataSet.ParamByName('ALIQ_ICM').AsFloat                  := Faliq_icm;
    if Assigned(ADataSet.Params.FindParam('BASE_ICM'                )) then   ADataSet.ParamByName('BASE_ICM').AsFloat                  := Fbase_icm;
    if Assigned(ADataSet.Params.FindParam('VALOR_ICM'               )) then   ADataSet.ParamByName('VALOR_ICM').AsFloat                 := Fvalor_icm;
    if Assigned(ADataSet.Params.FindParam('VALOR_DESC'              )) then   ADataSet.ParamByName('VALOR_DESC').AsFloat                := Fvalor_desc;
    if Assigned(ADataSet.Params.FindParam('VALOR_DESC_P'            )) then   ADataSet.ParamByName('VALOR_DESC_P').AsFloat              := Fvalor_desc_p;
    if Assigned(ADataSet.Params.FindParam('VALOR_DESC_S'            )) then   ADataSet.ParamByName('VALOR_DESC_S').AsFloat              := Fvalor_desc_s;
    if Assigned(ADataSet.Params.FindParam('ALIQ_IRRF'               )) then   ADataSet.ParamByName('ALIQ_IRRF').AsFloat                 := Faliq_irrf;
    if Assigned(ADataSet.Params.FindParam('ALIQ_ISS'                )) then   ADataSet.ParamByName('ALIQ_ISS').AsFloat                  := Faliq_iss;
    if Assigned(ADataSet.Params.FindParam('BASE_ISS'                )) then   ADataSet.ParamByName('BASE_ISS').AsFloat                  := Fbase_iss;
    if Assigned(ADataSet.Params.FindParam('VALOR_ISS'               )) then   ADataSet.ParamByName('VALOR_ISS').AsFloat                 := Fvalor_iss;
    if Assigned(ADataSet.Params.FindParam('BASE_ICMSUB'             )) then   ADataSet.ParamByName('BASE_ICMSUB').AsFloat               := Fbase_icmsub;
    if Assigned(ADataSet.Params.FindParam('VALOR_ICMSUB'            )) then   ADataSet.ParamByName('VALOR_ICMSUB').AsFloat              := Fvalor_icmsub;
    if Assigned(ADataSet.Params.FindParam('BASE_IPI'                )) then   ADataSet.ParamByName('BASE_IPI').AsFloat                  := Fbase_ipi;
    if Assigned(ADataSet.Params.FindParam('VALOR_IPI'               )) then   ADataSet.ParamByName('VALOR_IPI').AsFloat                 := Fvalor_ipi;
    if Assigned(ADataSet.Params.FindParam('VALOR_FRETE'             )) then   ADataSet.ParamByName('VALOR_FRETE').AsFloat               := Fvalor_frete;
    if Assigned(ADataSet.Params.FindParam('VALOR_SEGURO'            )) then   ADataSet.ParamByName('VALOR_SEGURO').AsFloat              := Fvalor_seguro;
    if Assigned(ADataSet.Params.FindParam('VALOR_OUT_DESP'          )) then   ADataSet.ParamByName('VALOR_OUT_DESP').AsFloat            := Fvalor_out_desp;
    if Assigned(ADataSet.Params.FindParam('VALOR_DESP_PF'           )) then   ADataSet.ParamByName('VALOR_DESP_PF').AsFloat             := Fvalor_desp_pf;
    if Assigned(ADataSet.Params.FindParam('VALOR_ACRES_FIN'         )) then   ADataSet.ParamByName('VALOR_ACRES_FIN').AsFloat           := Fvalor_acres_fin;
    if Assigned(ADataSet.Params.FindParam('VALOR_PIS'               )) then   ADataSet.ParamByName('VALOR_PIS').AsFloat                 := Fvalor_pis;
    if Assigned(ADataSet.Params.FindParam('VALOR_PIS_ST'            )) then   ADataSet.ParamByName('VALOR_PIS_ST').AsFloat              := Fvalor_pis_st;
    if Assigned(ADataSet.Params.FindParam('VALOR_COFINS'            )) then   ADataSet.ParamByName('VALOR_COFINS').AsFloat              := Fvalor_cofins;
    if Assigned(ADataSet.Params.FindParam('VALOR_COFINS_ST'         )) then   ADataSet.ParamByName('VALOR_COFINS_ST').AsFloat           := Fvalor_cofins_st;
    if Assigned(ADataSet.Params.FindParam('BASE_IRRF'               )) then   ADataSet.ParamByName('BASE_IRRF').AsFloat                 := Fbase_irrf;
    if Assigned(ADataSet.Params.FindParam('VALOR_IRRF'              )) then   ADataSet.ParamByName('VALOR_IRRF').AsFloat                := Fvalor_irrf;
    if Assigned(ADataSet.Params.FindParam('STATUS'                  )) then   ADataSet.ParamByName('STATUS').AsString                   := Copy(Fstatus                  , 1, 10);
    if Assigned(ADataSet.Params.FindParam('OBS'                     )) then   ADataSet.ParamByName('OBS').AsString                      := Fobs.Text;
    if Assigned(ADataSet.Params.FindParam('FRETE_BASE_IPI'          )) then   ADataSet.ParamByName('FRETE_BASE_IPI').AsString           := Copy(Ffrete_base_ipi          , 1, 1);
    if Assigned(ADataSet.Params.FindParam('FRETE_F_NFE'             )) then   ADataSet.ParamByName('FRETE_F_NFE').AsString              := Copy(Ffrete_f_nfe             , 1, 1);
    if Assigned(ADataSet.Params.FindParam('FRETE_BASE_ICM'          )) then   ADataSet.ParamByName('FRETE_BASE_ICM').AsString           := Copy(Ffrete_base_icm          , 1, 1);
    if Assigned(ADataSet.Params.FindParam('FRETECONTA_TR'           )) then   ADataSet.ParamByName('FRETECONTA_TR').AsString            := Copy(Ffreteconta_tr           , 1, 1);
    if Assigned(ADataSet.Params.FindParam('PLACA_TR'                )) then   ADataSet.ParamByName('PLACA_TR').AsString                 := Copy(Fplaca_tr                , 1, 7);
    if Assigned(ADataSet.Params.FindParam('UF_PLACA_TR'             )) then   ADataSet.ParamByName('UF_PLACA_TR').AsString              := Copy(Fuf_placa_tr             , 1, 2);
    if Assigned(ADataSet.Params.FindParam('QTDE_VOLUMES_TR'         )) then   ADataSet.ParamByName('QTDE_VOLUMES_TR').AsInteger         := Fqtde_volumes_tr;
    if Assigned(ADataSet.Params.FindParam('ESPECIE_TR'              )) then   ADataSet.ParamByName('ESPECIE_TR').AsString               := Copy(Fespecie_tr              , 1, 15);
    if Assigned(ADataSet.Params.FindParam('MARCA_TR'                )) then   ADataSet.ParamByName('MARCA_TR').AsString                 := Copy(Fmarca_tr                , 1, 15);
    if Assigned(ADataSet.Params.FindParam('NUMERO_TR'               )) then   ADataSet.ParamByName('NUMERO_TR').AsString                := Copy(Fnumero_tr               , 1, 15);
    if Assigned(ADataSet.Params.FindParam('CRT'                     )) then   ADataSet.ParamByName('CRT').AsString                      := Copy(Fcrt                     , 1, 1);
    if Assigned(ADataSet.Params.FindParam('RESULTADO_ENVIO'         )) then   ADataSet.ParamByName('RESULTADO_ENVIO').AsString          := Copy(Fresultado_envio         , 1, 30);
    if Assigned(ADataSet.Params.FindParam('DATA_AUTORIZACAO'        )) then   ADataSet.ParamByName('DATA_AUTORIZACAO').AsDateTime       := Fdata_autorizacao;
    if Assigned(ADataSet.Params.FindParam('SITUACAO_NFE'            )) then   ADataSet.ParamByName('SITUACAO_NFE').AsString             := Copy(Fsituacao_nfe            , 1, 40);
    if Assigned(ADataSet.Params.FindParam('DIGEST'                  )) then   ADataSet.ParamByName('DIGEST').AsString                   := Copy(Fdigest                  , 1, 40);
    if Assigned(ADataSet.Params.FindParam('PROTOCOLO'               )) then   ADataSet.ParamByName('PROTOCOLO').AsString                := Copy(Fprotocolo               , 1, 40);
    if Assigned(ADataSet.Params.FindParam('CODIGOERRO'              )) then   ADataSet.ParamByName('CODIGOERRO').AsString               := Copy(Fcodigoerro              , 1, 10);
    if Assigned(ADataSet.Params.FindParam('DESCRICAOERRO'           )) then   ADataSet.ParamByName('DESCRICAOERRO').AsString            := Copy(Fdescricaoerro           , 1, 50);
    if Assigned(ADataSet.Params.FindParam('TEMPORESPOSTA'           )) then   ADataSet.ParamByName('TEMPORESPOSTA').AsInteger           := Ftemporesposta;
    if Assigned(ADataSet.Params.FindParam('HORA_ENVIO'              )) then   ADataSet.ParamByName('HORA_ENVIO').AsString               := Copy(Fhora_envio              , 1, 8);
    if Assigned(ADataSet.Params.FindParam('TIPONFE'                 )) then   ADataSet.ParamByName('TIPONFE').AsString                  := Copy(Ftiponfe                 , 1, 40);
    if Assigned(ADataSet.Params.FindParam('DANFEIMPRESSO'           )) then   ADataSet.ParamByName('DANFEIMPRESSO').AsString            := Copy(Fdanfeimpresso           , 1, 5);
    if Assigned(ADataSet.Params.FindParam('DATAHORA_ENVIO'          )) then   ADataSet.ParamByName('DATAHORA_ENVIO').AsDateTime         := Fdatahora_envio;
    if Assigned(ADataSet.Params.FindParam('CHAVE_NFE'               )) then   ADataSet.ParamByName('CHAVE_NFE').AsString                := Copy(Fchave_nfe               , 1, 60);
    if Assigned(ADataSet.Params.FindParam('SEL_NFE'                 )) then   ADataSet.ParamByName('SEL_NFE').AsInteger                 := Fsel_nfe;
    if Assigned(ADataSet.Params.FindParam('N_FORM_SEGURANCA'        )) then   ADataSet.ParamByName('N_FORM_SEGURANCA').AsInteger        := Fn_form_seguranca;
    if Assigned(ADataSet.Params.FindParam('NUM_NF_VNDANT'           )) then   ADataSet.ParamByName('NUM_NF_VNDANT').AsInteger           := Fnum_nf_vndant;
    if Assigned(ADataSet.Params.FindParam('SUB_SERIEANT'            )) then   ADataSet.ParamByName('SUB_SERIEANT').AsInteger            := Fsub_serieant;
    if Assigned(ADataSet.Params.FindParam('JUST_CANCELAMENTO'       )) then   ADataSet.ParamByName('JUST_CANCELAMENTO').AsString        := Copy(Fjust_cancelamento       , 1, 61);
    if Assigned(ADataSet.Params.FindParam('MODELO_NF'               )) then   ADataSet.ParamByName('MODELO_NF').AsString                := Copy(Fmodelo_nf               , 1, 3);
    if Assigned(ADataSet.Params.FindParam('SUBSERIE'                )) then   ADataSet.ParamByName('SUBSERIE').AsString                 := Copy(Fsubserie                , 1, 5);
    if Assigned(ADataSet.Params.FindParam('COM_PROD'                )) then   ADataSet.ParamByName('COM_PROD').AsString                 := Copy(Fcom_prod                , 1, 1);
    if Assigned(ADataSet.Params.FindParam('COM_SERV'                )) then   ADataSet.ParamByName('COM_SERV').AsString                 := Copy(Fcom_serv                , 1, 1);
    if Assigned(ADataSet.Params.FindParam('INUTILNFANT'             )) then   ADataSet.ParamByName('INUTILNFANT').AsString              := Copy(Finutilnfant             , 1, 1);
    if Assigned(ADataSet.Params.FindParam('EMISSAO_PROPRIA'         )) then   ADataSet.ParamByName('EMISSAO_PROPRIA').AsString          := Copy(Femissao_propria         , 1, 1);
    if Assigned(ADataSet.Params.FindParam('NUM_PED'                 )) then   ADataSet.ParamByName('NUM_PED').AsInteger                 := Fnum_ped;
    if Assigned(ADataSet.Params.FindParam('ANTEC_TRIB'              )) then   ADataSet.ParamByName('ANTEC_TRIB').AsString               := Copy(Fantec_trib              , 1, 1);
    if Assigned(ADataSet.Params.FindParam('DEVOLUCAO'               )) then   ADataSet.ParamByName('DEVOLUCAO').AsString                := Copy(Fdevolucao               , 1, 3);
    if Assigned(ADataSet.Params.FindParam('BENEF_FISCAL'            )) then   ADataSet.ParamByName('BENEF_FISCAL').AsString             := Copy(Fbenef_fiscal            , 1, 1);
    if Assigned(ADataSet.Params.FindParam('CONF_ENT'                )) then   ADataSet.ParamByName('CONF_ENT').AsString                 := Copy(Fconf_ent                , 1, 1);
    if Assigned(ADataSet.Params.FindParam('TP_NF'                   )) then   ADataSet.ParamByName('TP_NF').AsString                    := Copy(Ftp_nf                   , 1, 1);
    if Assigned(ADataSet.Params.FindParam('DA'                      )) then   ADataSet.ParamByName('DA').AsString                       := Copy(Fda                      , 1, 1);
    if Assigned(ADataSet.Params.FindParam('MNF'                     )) then   ADataSet.ParamByName('MNF').AsString                      := Copy(Fmnf                     , 1, 1);
    if Assigned(ADataSet.Params.FindParam('COD_USUARIO'             )) then   ADataSet.ParamByName('COD_USUARIO').AsInteger             := Fcod_usuario;
    if Assigned(ADataSet.Params.FindParam('EXTEMPORANEO'            )) then   ADataSet.ParamByName('EXTEMPORANEO').AsString             := Copy(Fextemporaneo            , 1, 1);
    if Assigned(ADataSet.Params.FindParam('TIPO_EMISSAO'            )) then   ADataSet.ParamByName('TIPO_EMISSAO').AsString             := Copy(Ftipo_emissao            , 1, 1);
    if Assigned(ADataSet.Params.FindParam('NUM_NF_EMT'              )) then   ADataSet.ParamByName('NUM_NF_EMT').AsInteger              := Fnum_nf_emt;
    if Assigned(ADataSet.Params.FindParam('SERIE_EMT'               )) then   ADataSet.ParamByName('SERIE_EMT').AsString                := Copy(Fserie_emt               , 1, 5);
    if Assigned(ADataSet.Params.FindParam('COD_NF_REF'              )) then   ADataSet.ParamByName('COD_NF_REF').AsInteger              := Fcod_nf_ref;
    if Assigned(ADataSet.Params.FindParam('NUM_NF_COMPL'            )) then   ADataSet.ParamByName('NUM_NF_COMPL').AsInteger            := Fnum_nf_compl;
    if Assigned(ADataSet.Params.FindParam('SERIE_COMPL'             )) then   ADataSet.ParamByName('SERIE_COMPL').AsString              := Copy(Fserie_compl             , 1, 5);
    if Assigned(ADataSet.Params.FindParam('TIPO_DESCONTO'           )) then   ADataSet.ParamByName('TIPO_DESCONTO').AsString            := Copy(Ftipo_desconto           , 1, 1);
    if Assigned(ADataSet.Params.FindParam('PESO_B'                  )) then   ADataSet.ParamByName('PESO_B').AsFloat                    := Fpeso_b;
    if Assigned(ADataSet.Params.FindParam('PESO_L'                  )) then   ADataSet.ParamByName('PESO_L').AsFloat                    := Fpeso_l;
    if Assigned(ADataSet.Params.FindParam('N_COMANDO'               )) then   ADataSet.ParamByName('N_COMANDO').AsInteger               := Fn_comando;
    if Assigned(ADataSet.Params.FindParam('ATIVO'                   )) then   ADataSet.ParamByName('ATIVO').AsInteger                   := Fativo;
    if Assigned(ADataSet.Params.FindParam('COD_CONS'                )) then   ADataSet.ParamByName('COD_CONS').AsString                 := Copy(Fcod_cons                , 1, 2);
    if Assigned(ADataSet.Params.FindParam('VL_FORN'                 )) then   ADataSet.ParamByName('VL_FORN').AsFloat                   := Fvl_forn;
    if Assigned(ADataSet.Params.FindParam('VL_TERC'                 )) then   ADataSet.ParamByName('VL_TERC').AsFloat                   := Fvl_terc;
    if Assigned(ADataSet.Params.FindParam('TP_LIGACAO'              )) then   ADataSet.ParamByName('TP_LIGACAO').AsInteger              := Ftp_ligacao;
    if Assigned(ADataSet.Params.FindParam('COD_GRUPO_TENSAO'        )) then   ADataSet.ParamByName('COD_GRUPO_TENSAO').AsString         := Copy(Fcod_grupo_tensao        , 1, 2);
    if Assigned(ADataSet.Params.FindParam('CST_DESPESA'             )) then   ADataSet.ParamByName('CST_DESPESA').AsString              := Copy(Fcst_despesa             , 1, 3);
    if Assigned(ADataSet.Params.FindParam('VL_SERV'                 )) then   ADataSet.ParamByName('VL_SERV').AsFloat                   := Fvl_serv;
    if Assigned(ADataSet.Params.FindParam('VL_SERV_NT'              )) then   ADataSet.ParamByName('VL_SERV_NT').AsFloat                := Fvl_serv_nt;
    if Assigned(ADataSet.Params.FindParam('TP_ASSINANTE'            )) then   ADataSet.ParamByName('TP_ASSINANTE').AsString             := Copy(Ftp_assinante            , 1, 1);
    if Assigned(ADataSet.Params.FindParam('DADOS_INTERESSE_FISCO'   )) then   ADataSet.ParamByName('DADOS_INTERESSE_FISCO').AsString    := Fdados_interesse_fisco.Text;
    if Assigned(ADataSet.Params.FindParam('DADOS_LANCAMENTO_FISCAL' )) then   ADataSet.ParamByName('DADOS_LANCAMENTO_FISCAL').AsString  := Fdados_lancamento_fiscal.Text;
    if Assigned(ADataSet.Params.FindParam('NFE_CMSG'                )) then   ADataSet.ParamByName('NFE_CMSG').AsInteger                := Fnfe_cmsg;
    if Assigned(ADataSet.Params.FindParam('NFE_XMSG'                )) then   ADataSet.ParamByName('NFE_XMSG').AsString                 := Copy(Fnfe_xmsg                , 1, 200);
    if Assigned(ADataSet.Params.FindParam('NFE_DHCONT'              )) then   ADataSet.ParamByName('NFE_DHCONT').AsDateTime             := Fnfe_dhcont;
    if Assigned(ADataSet.Params.FindParam('NFE_XJUST'               )) then   ADataSet.ParamByName('NFE_XJUST').AsString                := Copy(Fnfe_xjust               , 1, 256);
    if Assigned(ADataSet.Params.FindParam('NFE_DPEC_CSTAT'          )) then   ADataSet.ParamByName('NFE_DPEC_CSTAT').AsInteger          := Fnfe_dpec_cstat;
    if Assigned(ADataSet.Params.FindParam('NFE_DPEC_XMOTIVO'        )) then   ADataSet.ParamByName('NFE_DPEC_XMOTIVO').AsString         := Copy(Fnfe_dpec_xmotivo        , 1, 256);
    if Assigned(ADataSet.Params.FindParam('NFE_DPEC_NREGDPEC'       )) then   ADataSet.ParamByName('NFE_DPEC_NREGDPEC').AsString        := Copy(Fnfe_dpec_nregdpec       , 1, 17);
    if Assigned(ADataSet.Params.FindParam('ALIQ_ICM_SIMPLES'        )) then   ADataSet.ParamByName('ALIQ_ICM_SIMPLES').AsFloat          := Faliq_icm_simples;
    if Assigned(ADataSet.Params.FindParam('BASE_ICM_SIMPLES'        )) then   ADataSet.ParamByName('BASE_ICM_SIMPLES').AsFloat          := Fbase_icm_simples;
    if Assigned(ADataSet.Params.FindParam('VALOR_ICM_SIMPLES'       )) then   ADataSet.ParamByName('VALOR_ICM_SIMPLES').AsFloat         := Fvalor_icm_simples;
    if Assigned(ADataSet.Params.FindParam('INSCRICAO_SUBSTITUTO'    )) then   ADataSet.ParamByName('INSCRICAO_SUBSTITUTO').AsString     := Copy(Finscricao_substituto    , 1, 18);
    if Assigned(ADataSet.Params.FindParam('CNAE_FISCAL'             )) then   ADataSet.ParamByName('CNAE_FISCAL').AsString              := Copy(Fcnae_fiscal             , 1, 7);
    if Assigned(ADataSet.Params.FindParam('IM_EMP'                  )) then   ADataSet.ParamByName('IM_EMP').AsString                   := Copy(Fim_emp                  , 1, 18);
    if Assigned(ADataSet.Params.FindParam('NUM_GERADO'              )) then   ADataSet.ParamByName('NUM_GERADO').AsString               := Copy(Fnum_gerado              , 1, 1);
    if Assigned(ADataSet.Params.FindParam('N_CAIXA'                 )) then   ADataSet.ParamByName('N_CAIXA').AsInteger                 := Fn_caixa;
    if Assigned(ADataSet.Params.FindParam('INF_CORPO_V'             )) then   ADataSet.ParamByName('INF_CORPO_V').AsString              := Finf_corpo_v.Text;
    if Assigned(ADataSet.Params.FindParam('NPED'                    )) then   ADataSet.ParamByName('NPED').AsInteger                    := Fnped;
    if Assigned(ADataSet.Params.FindParam('TIPO_PED'                )) then   ADataSet.ParamByName('TIPO_PED').AsString                 := Copy(Ftipo_ped                , 1, 3);
    if Assigned(ADataSet.Params.FindParam('LOTE_NFE'                )) then   ADataSet.ParamByName('LOTE_NFE').AsInteger                := Flote_nfe;
    if Assigned(ADataSet.Params.FindParam('IPI_BASE_ICM'            )) then   ADataSet.ParamByName('IPI_BASE_ICM').AsString             := Copy(Fipi_base_icm            , 1, 1);
    if Assigned(ADataSet.Params.FindParam('CONF_PISCOFINS'          )) then   ADataSet.ParamByName('CONF_PISCOFINS').AsString           := Copy(Fconf_piscofins          , 1, 1);
    if Assigned(ADataSet.Params.FindParam('COMPLEMENTAR_ENT'        )) then   ADataSet.ParamByName('COMPLEMENTAR_ENT').AsString         := Copy(Fcomplementar_ent        , 1, 1);
    if Assigned(ADataSet.Params.FindParam('TEM_PISCOFINS_ST'        )) then   ADataSet.ParamByName('TEM_PISCOFINS_ST').AsString         := Copy(Ftem_piscofins_st        , 1, 1);
    if Assigned(ADataSet.Params.FindParam('ADD_PISCOFINS_ST_TOTALNF')) then   ADataSet.ParamByName('ADD_PISCOFINS_ST_TOTALNF').AsString := Copy(Fadd_piscofins_st_totalnf, 1, 1);
    if Assigned(ADataSet.Params.FindParam('VALOR_II'                )) then   ADataSet.ParamByName('VALOR_II').AsFloat                  := Fvalor_ii;
    if Assigned(ADataSet.Params.FindParam('PATH_XML_IMPORT'         )) then   ADataSet.ParamByName('PATH_XML_IMPORT').AsString          := Copy(Fpath_xml_import         , 1, 256);
    if Assigned(ADataSet.Params.FindParam('COD_CARGA'               )) then   ADataSet.ParamByName('COD_CARGA').AsInteger               := Fcod_carga;
    if Assigned(ADataSet.Params.FindParam('COD_DEVOLUCAO'           )) then   ADataSet.ParamByName('COD_DEVOLUCAO').AsInteger           := Fcod_devolucao;
    if Assigned(ADataSet.Params.FindParam('COD_NF_REM_VFE'          )) then   ADataSet.ParamByName('COD_NF_REM_VFE').AsInteger          := Fcod_nf_rem_vfe;
    if Assigned(ADataSet.Params.FindParam('NFE_RECIBO'              )) then   ADataSet.ParamByName('NFE_RECIBO').AsString               := Copy(Fnfe_recibo              , 1, 20);
    if Assigned(ADataSet.Params.FindParam('STAT_NFERECIBO'          )) then   ADataSet.ParamByName('STAT_NFERECIBO').AsString           := Copy(Fstat_nferecibo          , 1, 20);
    if Assigned(ADataSet.Params.FindParam('UFEMBARQ'                )) then   ADataSet.ParamByName('UFEMBARQ').AsString                 := Copy(Fufembarq                , 1, 2);
    if Assigned(ADataSet.Params.FindParam('XLOCEMBARQ'              )) then   ADataSet.ParamByName('XLOCEMBARQ').AsString               := Copy(Fxlocembarq              , 1, 60);
    if Assigned(ADataSet.Params.FindParam('SEM_SERIE'               )) then   ADataSet.ParamByName('SEM_SERIE').AsString                := Copy(Fsem_serie               , 1, 1);
    if Assigned(ADataSet.Params.FindParam('CONSUMIDOR_FINAL'        )) then   ADataSet.ParamByName('CONSUMIDOR_FINAL').AsString         := Copy(Fconsumidor_final        , 1, 1);
    if Assigned(ADataSet.Params.FindParam('VERIFICAR_MUD_CFOP'      )) then   ADataSet.ParamByName('VERIFICAR_MUD_CFOP').AsString       := Copy(Fverificar_mud_cfop      , 1, 1);
    if Assigned(ADataSet.Params.FindParam('VTOTTRIB'                )) then   ADataSet.ParamByName('VTOTTRIB').AsFloat                  := Fvtottrib;
    if Assigned(ADataSet.Params.FindParam('COD_NF_TRANSF'           )) then   ADataSet.ParamByName('COD_NF_TRANSF').AsInteger           := Fcod_nf_transf;
    if Assigned(ADataSet.Params.FindParam('COD_EMP_TRANSF'          )) then   ADataSet.ParamByName('COD_EMP_TRANSF').AsInteger          := Fcod_emp_transf;
    if Assigned(ADataSet.Params.FindParam('DUP_XML_ENTRADA'         )) then   ADataSet.ParamByName('DUP_XML_ENTRADA').AsString          := Fdup_xml_entrada.Text;
    if Assigned(ADataSet.Params.FindParam('COD_PRODUCAO_MP'         )) then   ADataSet.ParamByName('COD_PRODUCAO_MP').AsInteger         := Fcod_producao_mp;
    if Assigned(ADataSet.Params.FindParam('SOMENSERV'               )) then   ADataSet.ParamByName('SOMENSERV').AsString                := Copy(Fsomenserv               , 1, 1);
    if Assigned(ADataSet.Params.FindParam('MOD_DES_BH'              )) then   ADataSet.ParamByName('MOD_DES_BH').AsString               := Copy(Fmod_des_bh              , 1, 2);
    if Assigned(ADataSet.Params.FindParam('CHAVE_NFSE'              )) then   ADataSet.ParamByName('CHAVE_NFSE').AsString               := Copy(Fchave_nfse              , 1, 60);
    if Assigned(ADataSet.Params.FindParam('MOTIVO_NAO_RETENCAO'     )) then   ADataSet.ParamByName('MOTIVO_NAO_RETENCAO').AsString      := Copy(Fmotivo_nao_retencao     , 1, 2);
    if Assigned(ADataSet.Params.FindParam('TIPO_REC_ISSQN'          )) then   ADataSet.ParamByName('TIPO_REC_ISSQN').AsString           := Copy(Ftipo_rec_issqn          , 1, 1);
    if Assigned(ADataSet.Params.FindParam('LOCAL_INCIDENCIA'        )) then   ADataSet.ParamByName('LOCAL_INCIDENCIA').AsInteger        := Flocal_incidencia;
    if Assigned(ADataSet.Params.FindParam('ID_MODELO21'             )) then   ADataSet.ParamByName('ID_MODELO21').AsString              := Copy(Fid_modelo21             , 1, 6);
    if Assigned(ADataSet.Params.FindParam('LOTE_CONFERENCIA'        )) then   ADataSet.ParamByName('LOTE_CONFERENCIA').AsInteger        := Flote_conferencia;
    if Assigned(ADataSet.Params.FindParam('HORA_EMISSAO'            )) then   ADataSet.ParamByName('HORA_EMISSAO').AsString             := Copy(Fhora_emissao            , 1, 8);
    if Assigned(ADataSet.Params.FindParam('NFE_INDPRES'             )) then   ADataSet.ParamByName('NFE_INDPRES').AsString              := Copy(Fnfe_indpres             , 1, 1);
    if Assigned(ADataSet.Params.FindParam('NFE_IDDEST'              )) then   ADataSet.ParamByName('NFE_IDDEST').AsString               := Copy(Fnfe_iddest              , 1, 1);
    if Assigned(ADataSet.Params.FindParam('XLOCDESPACHO'            )) then   ADataSet.ParamByName('XLOCDESPACHO').AsString             := Copy(Fxlocdespacho            , 1, 60);
    if Assigned(ADataSet.Params.FindParam('DATA_ESTOQUE'            )) then   ADataSet.ParamByName('DATA_ESTOQUE').AsDateTime           := Fdata_estoque;
    if Assigned(ADataSet.Params.FindParam('VFCPUFDEST'              )) then   ADataSet.ParamByName('VFCPUFDEST').AsFloat                := Fvfcpufdest;
    if Assigned(ADataSet.Params.FindParam('VICMSUFDEST'             )) then   ADataSet.ParamByName('VICMSUFDEST').AsFloat               := Fvicmsufdest;
    if Assigned(ADataSet.Params.FindParam('VICMSUFREMET'            )) then   ADataSet.ParamByName('VICMSUFREMET').AsFloat              := Fvicmsufremet;
    if Assigned(ADataSet.Params.FindParam('NFE_INDIEDEST'           )) then   ADataSet.ParamByName('NFE_INDIEDEST').AsInteger           := Fnfe_indiedest;
    if Assigned(ADataSet.Params.FindParam('TPIMP'                   )) then   ADataSet.ParamByName('TPIMP').AsInteger                   := Ftpimp;
    if Assigned(ADataSet.Params.FindParam('XML_NFE'                 )) then   ADataSet.ParamByName('XML_NFE').AsString                  := Fxml_nfe.Text;
    if Assigned(ADataSet.Params.FindParam('CNFE'                    )) then   ADataSet.ParamByName('CNFE').AsInteger                    := Fcnfe;
    if Assigned(ADataSet.Params.FindParam('FCP_VFCP'                )) then   ADataSet.ParamByName('FCP_VFCP').AsFloat                  := Ffcp_vfcp;
    if Assigned(ADataSet.Params.FindParam('FCP_VFCPST'              )) then   ADataSet.ParamByName('FCP_VFCPST').AsFloat                := Ffcp_vfcpst;
    if Assigned(ADataSet.Params.FindParam('FCP_VFCPSTRET'           )) then   ADataSet.ParamByName('FCP_VFCPSTRET').AsFloat             := Ffcp_vfcpstret;
    if Assigned(ADataSet.Params.FindParam('IPI_VIPIDEVOL'           )) then   ADataSet.ParamByName('IPI_VIPIDEVOL').AsFloat             := Fipi_vipidevol;
    if Assigned(ADataSet.Params.FindParam('NOME_CLIENTE'            )) then   ADataSet.ParamByName('NOME_CLIENTE').AsString             := Copy(Fnome_cliente            , 1, 60);
    if Assigned(ADataSet.Params.FindParam('RAZAO'                   )) then   ADataSet.ParamByName('RAZAO').AsString                    := Copy(Frazao                   , 1, 60);
    if Assigned(ADataSet.Params.FindParam('CPFCGC'                  )) then   ADataSet.ParamByName('CPFCGC').AsString                   := Copy(Fcpfcgc                  , 1, 14);
    if Assigned(ADataSet.Params.FindParam('DEST_IDESTRANGEIRO'      )) then   ADataSet.ParamByName('DEST_IDESTRANGEIRO').AsString       := Copy(Fdest_idestrangeiro      , 1, 20);
    if Assigned(ADataSet.Params.FindParam('DEST_ISUF'               )) then   ADataSet.ParamByName('DEST_ISUF').AsString                := Copy(Fdest_isuf               , 1, 9);
    if Assigned(ADataSet.Params.FindParam('DEST_IM'                 )) then   ADataSet.ParamByName('DEST_IM').AsString                  := Copy(Fdest_im                 , 1, 15);
    if Assigned(ADataSet.Params.FindParam('DEST_EMAIL'              )) then   ADataSet.ParamByName('DEST_EMAIL').AsString               := Copy(Fdest_email              , 1, 60);
    if Assigned(ADataSet.Params.FindParam('DEST_XLGR'               )) then   ADataSet.ParamByName('DEST_XLGR').AsString                := Copy(Fdest_xlgr               , 1, 60);
    if Assigned(ADataSet.Params.FindParam('DEST_NRO'                )) then   ADataSet.ParamByName('DEST_NRO').AsString                 := Copy(Fdest_nro                , 1, 60);
    if Assigned(ADataSet.Params.FindParam('DEST_XCPL'               )) then   ADataSet.ParamByName('DEST_XCPL').AsString                := Copy(Fdest_xcpl               , 1, 60);
    if Assigned(ADataSet.Params.FindParam('DEST_XBAIRRO'            )) then   ADataSet.ParamByName('DEST_XBAIRRO').AsString             := Copy(Fdest_xbairro            , 1, 60);
    if Assigned(ADataSet.Params.FindParam('DEST_CMUN'               )) then   ADataSet.ParamByName('DEST_CMUN').AsInteger               := Fdest_cmun;
    if Assigned(ADataSet.Params.FindParam('DEST_XMUN'               )) then   ADataSet.ParamByName('DEST_XMUN').AsString                := Copy(Fdest_xmun               , 1, 60);
    if Assigned(ADataSet.Params.FindParam('DEST_UF'                 )) then   ADataSet.ParamByName('DEST_UF').AsString                  := Copy(Fdest_uf                 , 1, 2);
    if Assigned(ADataSet.Params.FindParam('DEST_CEP'                )) then   ADataSet.ParamByName('DEST_CEP').AsString                 := Copy(Fdest_cep                , 1, 8);
    if Assigned(ADataSet.Params.FindParam('DEST_CPAIS'              )) then   ADataSet.ParamByName('DEST_CPAIS').AsInteger              := Fdest_cpais;
    if Assigned(ADataSet.Params.FindParam('DEST_XPAIS'              )) then   ADataSet.ParamByName('DEST_XPAIS').AsString               := Copy(Fdest_xpais              , 1, 60);
    if Assigned(ADataSet.Params.FindParam('DEST_FONE'               )) then   ADataSet.ParamByName('DEST_FONE').AsString                := Copy(Fdest_fone               , 1, 14);
    if Assigned(ADataSet.Params.FindParam('INSC_EST'                )) then   ADataSet.ParamByName('INSC_EST').AsString                 := Copy(Finsc_est                , 1, 14);
    if Assigned(ADataSet.Params.FindParam('DEST_SEQID'              )) then   ADataSet.ParamByName('DEST_SEQID').AsInteger              := Fdest_seqid;
    if Assigned(ADataSet.Params.FindParam('PAG_VTROCO'              )) then   ADataSet.ParamByName('PAG_VTROCO').AsFloat                := Fpag_vtroco;
    if Assigned(ADataSet.Params.FindParam('FAT_NFAT'                )) then   ADataSet.ParamByName('FAT_NFAT').AsString                 := Copy(Ffat_nfat                , 1, 60);
    if Assigned(ADataSet.Params.FindParam('FAT_VORIG'               )) then   ADataSet.ParamByName('FAT_VORIG').AsFloat                 := Ffat_vorig;
    if Assigned(ADataSet.Params.FindParam('FAT_VDESC'               )) then   ADataSet.ParamByName('FAT_VDESC').AsFloat                 := Ffat_vdesc;
    if Assigned(ADataSet.Params.FindParam('FAT_VLIQ'                )) then   ADataSet.ParamByName('FAT_VLIQ').AsFloat                  := Ffat_vliq;
    if Assigned(ADataSet.Params.FindParam('NFE_VERSAO'              )) then   ADataSet.ParamByName('NFE_VERSAO').AsString               := Copy(Fnfe_versao              , 1, 8);
    if Assigned(ADataSet.Params.FindParam('NFE_TPEMIS'              )) then   ADataSet.ParamByName('NFE_TPEMIS').AsString               := Copy(Fnfe_tpemis              , 1, 1);
    if Assigned(ADataSet.Params.FindParam('NFE_TPAMB'               )) then   ADataSet.ParamByName('NFE_TPAMB').AsString                := Copy(Fnfe_tpamb               , 1, 1);
    if Assigned(ADataSet.Params.FindParam('TR_RNTC'                 )) then   ADataSet.ParamByName('TR_RNTC').AsString                  := Copy(Ftr_rntc                 , 1, 20);
    if Assigned(ADataSet.Params.FindParam('NFE_CSTAT'               )) then   ADataSet.ParamByName('NFE_CSTAT').AsInteger               := Fnfe_cstat;
    if Assigned(ADataSet.Params.FindParam('OBS_BOL1'                )) then   ADataSet.ParamByName('OBS_BOL1').AsString                 := Copy(Fobs_bol1                , 1, 45);
    if Assigned(ADataSet.Params.FindParam('CL_CLULTIMACOMPRA'       )) then   ADataSet.ParamByName('CL_CLULTIMACOMPRA').AsString        := Copy(Fcl_clultimacompra       , 1, 2);
    if Assigned(ADataSet.Params.FindParam('CL_STATUS_F'             )) then   ADataSet.ParamByName('CL_STATUS_F').AsString              := Copy(Fcl_status_f             , 1, 10);
    if Assigned(ADataSet.Params.FindParam('LOTE_FAT'                )) then   ADataSet.ParamByName('LOTE_FAT').AsInteger                := Flote_fat;
    if Assigned(ADataSet.Params.FindParam('ID_AJUSTE'               )) then   ADataSet.ParamByName('ID_AJUSTE').AsInteger               := Fid_ajuste;
    if Assigned(ADataSet.Params.FindParam('VICMDESON'               )) then   ADataSet.ParamByName('VICMDESON').AsFloat                 := Fvicmdeson;
    if Assigned(ADataSet.Params.FindParam('FINALIDADEID'            )) then   ADataSet.ParamByName('FINALIDADEID').AsInteger            := Ffinalidadeid;
    if Assigned(ADataSet.Params.FindParam('TIPO_SEGURO'             )) then   ADataSet.ParamByName('TIPO_SEGURO').AsString              := Copy(Ftipo_seguro             , 1, 1);
    if Assigned(ADataSet.Params.FindParam('TIPO_OUTDESP'            )) then   ADataSet.ParamByName('TIPO_OUTDESP').AsString             := Copy(Ftipo_outdesp            , 1, 1);
    if Assigned(ADataSet.Params.FindParam('TIPO_FRETE'              )) then   ADataSet.ParamByName('TIPO_FRETE').AsString               := Copy(Ftipo_frete              , 1, 1);
    if Assigned(ADataSet.Params.FindParam('CL_GERAR_PONTOS'         )) then   ADataSet.ParamByName('CL_GERAR_PONTOS').AsString          := Copy(Fcl_gerar_pontos         , 1, 1);
    if Assigned(ADataSet.Params.FindParam('TOTAIS_COM_DESON'        )) then   ADataSet.ParamByName('TOTAIS_COM_DESON').AsString         := Copy(Ftotais_com_deson        , 1, 1);
    if Assigned(ADataSet.Params.FindParam('IMPORT_XML'              )) then   ADataSet.ParamByName('IMPORT_XML').AsString               := Copy(Fimport_xml              , 1, 16);
    if Assigned(ADataSet.Params.FindParam('EFDRESTCOMPLICMS_ID'     )) then   ADataSet.ParamByName('EFDRESTCOMPLICMS_ID').AsInteger     := Fefdrestcomplicms_id;
    if Assigned(ADataSet.Params.FindParam('INDINTERMED'             )) then   ADataSet.ParamByName('INDINTERMED').AsString              := Copy(Findintermed             , 1, 1);
    if Assigned(ADataSet.Params.FindParam('INFINTERMED_CNPJ'        )) then   ADataSet.ParamByName('INFINTERMED_CNPJ').AsString         := Copy(Finfintermed_cnpj        , 1, 14);
    if Assigned(ADataSet.Params.FindParam('INFINTERMED_IDCADINTTRAN')) then   ADataSet.ParamByName('INFINTERMED_IDCADINTTRAN').AsString := Copy(Finfintermed_idcadinttran, 1, 60);
    if Assigned(ADataSet.Params.FindParam('CONF_BC'                 )) then   ADataSet.ParamByName('CONF_BC').AsString                  := Fconf_bc.Text;
    if Assigned(ADataSet.Params.FindParam('VPISDESON'               )) then   ADataSet.ParamByName('VPISDESON').AsFloat                 := Fvpisdeson;
    if Assigned(ADataSet.Params.FindParam('VCOFINSDESON'            )) then   ADataSet.ParamByName('VCOFINSDESON').AsFloat              := Fvcofinsdeson;
    if Assigned(ADataSet.Params.FindParam('CONF_ISUF'               )) then   ADataSet.ParamByName('CONF_ISUF').AsString                := Copy(Fconf_isuf               , 1, 1);
    if Assigned(ADataSet.Params.FindParam('COMPRA_XNEMP'            )) then   ADataSet.ParamByName('COMPRA_XNEMP').AsString             := Copy(Fcompra_xnemp            , 1, 22);
    if Assigned(ADataSet.Params.FindParam('COMPRA_XPED'             )) then   ADataSet.ParamByName('COMPRA_XPED').AsString              := Copy(Fcompra_xped             , 1, 60);
    if Assigned(ADataSet.Params.FindParam('COMPRA_XCONT'            )) then   ADataSet.ParamByName('COMPRA_XCONT').AsString             := Copy(Fcompra_xcont            , 1, 60);
    if Assigned(ADataSet.Params.FindParam('TIPO_DESPPF'             )) then   ADataSet.ParamByName('TIPO_DESPPF').AsString              := Copy(Ftipo_desppf             , 1, 1);
    if Assigned(ADataSet.Params.FindParam('VRETPIS'                 )) then   ADataSet.ParamByName('VRETPIS').AsFloat                   := Fvretpis;
    if Assigned(ADataSet.Params.FindParam('VRETCOFINS'              )) then   ADataSet.ParamByName('VRETCOFINS').AsFloat                := Fvretcofins;
    if Assigned(ADataSet.Params.FindParam('VRETCSLL'                )) then   ADataSet.ParamByName('VRETCSLL').AsFloat                  := Fvretcsll;
    if Assigned(ADataSet.Params.FindParam('VBCRETPREV'              )) then   ADataSet.ParamByName('VBCRETPREV').AsFloat                := Fvbcretprev;
    if Assigned(ADataSet.Params.FindParam('VRETPREV'                )) then   ADataSet.ParamByName('VRETPREV').AsFloat                  := Fvretprev;
    if Assigned(ADataSet.Params.FindParam('QBCMONO'                 )) then   ADataSet.ParamByName('QBCMONO').AsFloat                   := Fqbcmono;
    if Assigned(ADataSet.Params.FindParam('VICMSMONO'               )) then   ADataSet.ParamByName('VICMSMONO').AsFloat                 := Fvicmsmono;
    if Assigned(ADataSet.Params.FindParam('QBCMONORETEN'            )) then   ADataSet.ParamByName('QBCMONORETEN').AsFloat              := Fqbcmonoreten;
    if Assigned(ADataSet.Params.FindParam('VICMSMONORETEN'          )) then   ADataSet.ParamByName('VICMSMONORETEN').AsFloat            := Fvicmsmonoreten;
    if Assigned(ADataSet.Params.FindParam('QBCMONORET'              )) then   ADataSet.ParamByName('QBCMONORET').AsFloat                := Fqbcmonoret;
    if Assigned(ADataSet.Params.FindParam('VICMSMONORET'            )) then   ADataSet.ParamByName('VICMSMONORET').AsFloat              := Fvicmsmonoret;
    if Assigned(ADataSet.Params.FindParam('RET_FED'                 )) then   ADataSet.ParamByName('RET_FED').AsInteger                 := Fret_fed;
    if Assigned(ADataSet.Params.FindParam('COD_CLI_PED'             )) then   ADataSet.ParamByName('COD_CLI_PED').AsInteger             := Fcod_cli_ped;
    if Assigned(ADataSet.Params.FindParam('OP_INTERNA_ID'           )) then   ADataSet.ParamByName('OP_INTERNA_ID').AsString            := Copy(Fop_interna_id           , 1, 36);
    if Assigned(ADataSet.Params.FindParam('CMUNFG'                  )) then   ADataSet.ParamByName('CMUNFG').AsInteger                  := Fcmunfg;
    if Assigned(ADataSet.Params.FindParam('CMUNFGIBS'               )) then   ADataSet.ParamByName('CMUNFGIBS').AsInteger               := Fcmunfgibs;
    if Assigned(ADataSet.Params.FindParam('DPREVENTREGA'            )) then   ADataSet.ParamByName('DPREVENTREGA').AsDateTime           := Fdpreventrega;
    if Assigned(ADataSet.Params.FindParam('VNFTOT'                  )) then   ADataSet.ParamByName('VNFTOT').AsFloat                    := Fvnftot;
    if Assigned(ADataSet.Params.FindParam('VBCIBSCBS'               )) then   ADataSet.ParamByName('VBCIBSCBS').AsFloat                 := Fvbcibscbs;
    if Assigned(ADataSet.Params.FindParam('IBSUF_VDIF'              )) then   ADataSet.ParamByName('IBSUF_VDIF').AsFloat                := Fibsuf_vdif;
    if Assigned(ADataSet.Params.FindParam('IBSUF_VDEVTRIB'          )) then   ADataSet.ParamByName('IBSUF_VDEVTRIB').AsFloat            := Fibsuf_vdevtrib;
    if Assigned(ADataSet.Params.FindParam('VIBSUF'                  )) then   ADataSet.ParamByName('VIBSUF').AsFloat                    := Fvibsuf;
    if Assigned(ADataSet.Params.FindParam('IBSMUN_VDIF'             )) then   ADataSet.ParamByName('IBSMUN_VDIF').AsFloat               := Fibsmun_vdif;
    if Assigned(ADataSet.Params.FindParam('IBSMUN_VDEVTRIB'         )) then   ADataSet.ParamByName('IBSMUN_VDEVTRIB').AsFloat           := Fibsmun_vdevtrib;
    if Assigned(ADataSet.Params.FindParam('VIBSMUN'                 )) then   ADataSet.ParamByName('VIBSMUN').AsFloat                   := Fvibsmun;
    if Assigned(ADataSet.Params.FindParam('VIBS'                    )) then   ADataSet.ParamByName('VIBS').AsFloat                      := Fvibs;
    if Assigned(ADataSet.Params.FindParam('IBS_VCREDPRES'           )) then   ADataSet.ParamByName('IBS_VCREDPRES').AsFloat             := Fibs_vcredpres;
    if Assigned(ADataSet.Params.FindParam('IBS_VCREDPRESCONDSUS'    )) then   ADataSet.ParamByName('IBS_VCREDPRESCONDSUS').AsFloat      := Fibs_vcredprescondsus;
    if Assigned(ADataSet.Params.FindParam('CBS_VDIF'                )) then   ADataSet.ParamByName('CBS_VDIF').AsFloat                  := Fcbs_vdif;
    if Assigned(ADataSet.Params.FindParam('CBS_VDEVTRIB'            )) then   ADataSet.ParamByName('CBS_VDEVTRIB').AsFloat              := Fcbs_vdevtrib;
    if Assigned(ADataSet.Params.FindParam('VCBS'                    )) then   ADataSet.ParamByName('VCBS').AsFloat                      := Fvcbs;
    if Assigned(ADataSet.Params.FindParam('CBS_VCREDPRES'           )) then   ADataSet.ParamByName('CBS_VCREDPRES').AsFloat             := Fcbs_vcredpres;
    if Assigned(ADataSet.Params.FindParam('CBS_VCREDPRESCONDSUS'    )) then   ADataSet.ParamByName('CBS_VCREDPRESCONDSUS').AsFloat      := Fcbs_vcredprescondsus;
    if Assigned(ADataSet.Params.FindParam('VIBSMONO'                )) then   ADataSet.ParamByName('VIBSMONO').AsFloat                  := Fvibsmono;
    if Assigned(ADataSet.Params.FindParam('VCBSMONO'                )) then   ADataSet.ParamByName('VCBSMONO').AsFloat                  := Fvcbsmono;
    if Assigned(ADataSet.Params.FindParam('VIBSMONORETEN'           )) then   ADataSet.ParamByName('VIBSMONORETEN').AsFloat             := Fvibsmonoreten;
    if Assigned(ADataSet.Params.FindParam('VCBSMONORETEN'           )) then   ADataSet.ParamByName('VCBSMONORETEN').AsFloat             := Fvcbsmonoreten;
    if Assigned(ADataSet.Params.FindParam('VIBSMONORET'             )) then   ADataSet.ParamByName('VIBSMONORET').AsFloat               := Fvibsmonoret;
    if Assigned(ADataSet.Params.FindParam('VCBSMONORET'             )) then   ADataSet.ParamByName('VCBSMONORET').AsFloat               := Fvcbsmonoret;
    if Assigned(ADataSet.Params.FindParam('VIBSESTCRED'             )) then   ADataSet.ParamByName('VIBSESTCRED').AsFloat               := Fvibsestcred;
    if Assigned(ADataSet.Params.FindParam('VCBSESTCRED'             )) then   ADataSet.ParamByName('VCBSESTCRED').AsFloat               := Fvcbsestcred;
    if Assigned(ADataSet.Params.FindParam('VIS'                     )) then   ADataSet.ParamByName('VIS').AsFloat                       := Fvis;
    if Assigned(ADataSet.Params.FindParam('CINDOP'                  )) then   ADataSet.ParamByName('CINDOP').AsString                   := Copy(Fcindop, 1, 6);

    if Assigned(ADataSet.Params.FindParam('TPREGIMEIBSCBS')) then
    begin
      if VarIsNull(Ftpregimeibscbs) then
        ADataSet.ParamByName('TPREGIMEIBSCBS').Value := Null
      else
        ADataSet.ParamByName('TPREGIMEIBSCBS').AsInteger := Ftpregimeibscbs;
    end;

    if Assigned(ADataSet.Params.FindParam('TPNFCREDITO')) then
    begin
      if VarIsNull(Ftpnfcredito) then
        ADataSet.ParamByName('TPNFCREDITO').Value := Null
      else
        ADataSet.ParamByName('TPNFCREDITO').AsInteger := Ftpnfcredito;
    end;

    if Assigned(ADataSet.Params.FindParam('TPNFDEBITO')) then
    begin
      if VarIsNull(Ftpnfdebito) then
        ADataSet.ParamByName('TPNFDEBITO').Value := Null
      else
        ADataSet.ParamByName('TPNFDEBITO').AsInteger := Ftpnfdebito;
    end;

    if Assigned(ADataSet.Params.FindParam('VIBSSN')) then
    begin
      if VarIsNull(Fvibssn) then
        ADataSet.ParamByName('VIBSSN').Value := Null
      else
        ADataSet.ParamByName('VIBSSN').AsFloat := Fvibssn;
    end;

    if Assigned(ADataSet.Params.FindParam('VCBSSN')) then
    begin
      if VarIsNull(Fvcbssn) then
        ADataSet.ParamByName('VCBSSN').Value := Null
      else
        ADataSet.ParamByName('VCBSSN').AsFloat := Fvcbssn;
    end;

    if Assigned(ADataSet.Params.FindParam('PC_CORTE_SIT')) then
    begin
      if VarIsNull(Fpc_corte_sit) then
        ADataSet.ParamByName('PC_CORTE_SIT').Value := Null
      else
        ADataSet.ParamByName('PC_CORTE_SIT').AsInteger := Fpc_corte_sit;
    end;
  end;
end;

{ TNotafiscal_classList }

function TNotafiscal_classList.GetItem(Index: Integer): TNotafiscal_class;
begin
  Result := TNotafiscal_class(inherited Items[Index]);
end;

function TNotafiscal_classList.New: TNotafiscal_class;
begin
  Result := TNotafiscal_class.Create;
  Add(Result);
end;

procedure TNotafiscal_classList.SetItem(Index: Integer; const Value: TNotafiscal_class);
begin
  Put(Index, Value);
end;

procedure TNotafiscal_classList.SetValuesFrom(ADataSet: TDataSet; AcheckFields: Boolean);
begin
  ADataSet.First;
  while not ADataSet.Eof do
  begin
    Self.New.SetValuesFrom(ADataSet, AcheckFields);
    ADataSet.Next;
  end;
end;

end.

