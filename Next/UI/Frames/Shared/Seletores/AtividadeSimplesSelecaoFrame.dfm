object frmAtividadeSimplesSelecaoFrame: TfrmAtividadeSimplesSelecaoFrame
  Left = 0
  Top = 0
  Width = 500
  Height = 60
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  ParentColor = False
  ParentFont = False
  TabOrder = 0
  object pnTop: TPanel
    Left = 0
    Top = 0
    Width = 500
    Height = 21
    Align = alTop
    BevelOuter = bvNone
    ShowCaption = False
    TabOrder = 0
    object btTodas: TSpeedButton
      Left = 437
      Top = 0
      Width = 63
      Height = 21
      Align = alRight
      AllowAllUp = True
      GroupIndex = 1
      Caption = 'Todas'
      Flat = True
      OnClick = btTodasClick
    end
    object cbAtividade: TComboBox
      Left = 0
      Top = 0
      Width = 431
      Height = 21
      Align = alClient
      Style = csDropDownList
      TabOrder = 0
    end
  end
  object pnInfo: TPanel
    Left = 0
    Top = 21
    Width = 500
    Height = 39
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object lblInfo: TLabel
      Left = 0
      Top = 0
      Width = 500
      Height = 39
      AutoSize = True
      Caption = ''
      WordWrap = True
    end
  end
end
