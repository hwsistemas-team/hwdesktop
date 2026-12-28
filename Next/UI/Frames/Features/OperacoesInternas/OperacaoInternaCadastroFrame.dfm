inherited frmOperacaoInternaCadastroFrame: TfrmOperacaoInternaCadastroFrame
  inherited pnCampos: TPanel
    Height = 270
    object lblCodigo: TLabel
      Left = 16
      Top = 12
      Width = 40
      Height = 16
      Caption = 'C'#243'digo'
    end
    object lbOpPadrao: TLabel
      Left = 148
      Top = 34
      Width = 3
      Height = 16
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlue
      Font.Height = -13
      Font.Name = 'Tahoma'
      Font.Style = []
      ParentFont = False
      Visible = False
    end
    object lblDescricao: TLabel
      Left = 16
      Top = 64
      Width = 55
      Height = 16
      Caption = 'Descri'#231#227'o'
    end
    object lblEmpresas: TLabel
      Left = 16
      Top = 116
      Width = 56
      Height = 16
      Caption = 'Empresas'
    end
    object edSeqId: TEdit
      Left = 16
      Top = 30
      Width = 121
      Height = 24
      Enabled = False
      TabOrder = 0
    end
    object edDescricao: TEdit
      Left = 16
      Top = 82
      Width = 600
      Height = 24
      Anchors = [akLeft, akTop, akRight]
      CharCase = ecUpperCase
      MaxLength = 128
      TabOrder = 1
    end
    inline fraEmpresas: TfrmEmpresaChecklistFrame
      Left = 16
      Top = 134
      Width = 600
      Height = 120
      Anchors = [akLeft, akTop, akRight]
      Color = clBtnFace
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Tahoma'
      Font.Style = []
      ParentColor = False
      ParentFont = False
      TabOrder = 2
      ExplicitLeft = 16
      ExplicitTop = 134
      ExplicitHeight = 120
    end
  end
end
