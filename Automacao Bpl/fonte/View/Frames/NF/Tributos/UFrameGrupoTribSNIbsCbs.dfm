object FrameGrupoTribSNIbsCbs: TFrameGrupoTribSNIbsCbs
  Left = 0
  Top = 0
  Width = 743
  Height = 54
  TabOrder = 0
  TabStop = True
  object pn1: TPanel
    Left = 0
    Top = 0
    Width = 743
    Height = 27
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object ckGIbsSN: TCheckBox
      AlignWithMargins = True
      Left = 3
      Top = 3
      Width = 125
      Height = 21
      Align = alLeft
      Caption = 'IBS do Simples'
      TabOrder = 0
      OnClick = ckGIbsSNClick
    end
    object pnIbsSN: TPanel
      Left = 131
      Top = 0
      Width = 612
      Height = 27
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      object lbPIbsSN: TLabel
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 87
        Height = 21
        Align = alLeft
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Al'#237'quota IBS SN'
        Layout = tlCenter
      end
      object lbVIbsSN: TLabel
        AlignWithMargins = True
        Left = 174
        Top = 3
        Width = 90
        Height = 21
        Align = alLeft
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Valor IBS SN'
        Layout = tlCenter
      end
      object edPIbsSN: TEditHw
        AlignWithMargins = True
        Left = 93
        Top = 3
        Width = 75
        Height = 21
        Align = alLeft
        TabOrder = 0
        Text = '           0,0000'
        Formato = fNumber
        FormatSize = '0.4'
      end
      object edVIbsSN: TEditHw
        AlignWithMargins = True
        Left = 267
        Top = 3
        Width = 75
        Height = 21
        Align = alLeft
        TabOrder = 1
        Text = '               0,00'
        Formato = fNumber
        FormatSize = '0.2'
      end
    end
  end
  object pn2: TPanel
    Left = 0
    Top = 27
    Width = 743
    Height = 27
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object lbPCbsSN: TLabel
      AlignWithMargins = True
      Left = 3
      Top = 3
      Width = 218
      Height = 21
      Align = alLeft
      Alignment = taRightJustify
      AutoSize = False
      Caption = 'Al'#237'quota CBS SN'
      Layout = tlCenter
    end
    object lbVCbsSN: TLabel
      AlignWithMargins = True
      Left = 305
      Top = 3
      Width = 90
      Height = 21
      Align = alLeft
      Alignment = taRightJustify
      AutoSize = False
      Caption = 'Valor CBS SN'
      Layout = tlCenter
    end
    object edPCbsSN: TEditHw
      AlignWithMargins = True
      Left = 224
      Top = 3
      Width = 75
      Height = 21
      Align = alLeft
      TabOrder = 0
      Text = '           0,0000'
      Formato = fNumber
      FormatSize = '0.4'
    end
    object edVCbsSN: TEditHw
      AlignWithMargins = True
      Left = 398
      Top = 3
      Width = 75
      Height = 21
      Align = alLeft
      TabOrder = 1
      Text = '               0,00'
      Formato = fNumber
      FormatSize = '0.2'
    end
  end
end
