object frmOpInternasTiposVendasModal: TfrmOpInternasTiposVendasModal
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'V'#237'nculos de Opera'#231#245'es Internas com Tipos Vendas'
  ClientHeight = 368
  ClientWidth = 628
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  PixelsPerInch = 96
  TextHeight = 16
  object pnConteudo: TPanel
    Left = 0
    Top = 0
    Width = 628
    Height = 320
    Align = alClient
    BevelOuter = bvNone
    Padding.Left = 24
    Padding.Top = 12
    Padding.Right = 24
    Padding.Bottom = 12
    TabOrder = 0
    object lblOrigem: TLabel
      AlignWithMargins = True
      Left = 24
      Top = 12
      Width = 580
      Height = 16
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 4
      Align = alTop
      Caption = 'Origem'
    end
    object edOrigem: TEdit
      AlignWithMargins = True
      Left = 24
      Top = 32
      Width = 580
      Height = 24
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 10
      Align = alTop
      Color = clBtnFace
      ReadOnly = True
      TabOrder = 0
      TabStop = False
    end
    object lblLista: TLabel
      AlignWithMargins = True
      Left = 24
      Top = 66
      Width = 580
      Height = 16
      Margins.Left = 0
      Margins.Top = 0
      Margins.Right = 0
      Margins.Bottom = 4
      Align = alTop
      Caption = 'Selecione os itens'
    end
    object clbItens: TCheckListBox
      Left = 24
      Top = 86
      Width = 580
      Height = 222
      Align = alClient
      ItemHeight = 20
      TabOrder = 1
    end
  end
  inline fraValidacao: TfrmValidationPanelFrame
    Left = 0
    Top = 240
    Width = 628
    Height = 80
    Align = alBottom
    TabOrder = 1
    Visible = False
    ExplicitTop = 240
    ExplicitWidth = 628
    ExplicitHeight = 80
  end
  object pnRodape: TPanel
    Left = 0
    Top = 320
    Width = 628
    Height = 48
    Align = alBottom
    BevelKind = bkTile
    BevelOuter = bvNone
    TabOrder = 2
    object btnSalvar: TButton
      Left = 220
      Top = 10
      Width = 90
      Height = 28
      Caption = '&Salvar'
      TabOrder = 0
      OnClick = btnSalvarClick
    end
    object btnCancelar: TButton
      Left = 318
      Top = 10
      Width = 90
      Height = 28
      Cancel = True
      Caption = '&Cancelar'
      TabOrder = 1
      OnClick = btnCancelarClick
    end
  end
end
