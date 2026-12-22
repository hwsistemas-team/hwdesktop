object frmFilterFrame: TfrmFilterFrame
  Left = 0
  Top = 0
  Width = 420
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
  object pnFilterBottom: TPanel
    Left = 0
    Top = 33
    Width = 420
    Height = 27
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    OnResize = FilterBottomResize
    object SplitterConteudo: TSplitter
      Left = 207
      Top = 0
      Height = 27
      AutoSnap = False
      MinSize = 140
      Visible = False
      OnMoved = SplitterConteudoMoved
      ExplicitLeft = 200
      ExplicitHeight = 29
    end
    object spliterBtn: TSplitter
      Left = 378
      Top = 0
      Height = 27
      Align = alRight
      ExplicitLeft = 210
    end
    object pnConteudo1: TPanel
      Left = 0
      Top = 0
      Width = 207
      Height = 27
      Align = alLeft
      BevelOuter = bvNone
      TabOrder = 0
      object lbValor1: TLabel
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 55
        Height = 21
        Align = alLeft
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Conte'#250'do'
        Layout = tlCenter
      end
      object btnSelecionar: TSpeedButton
        AlignWithMargins = True
        Left = 180
        Top = 3
        Width = 24
        Height = 21
        Cursor = crHandPoint
        Hint = 'Selecionar mais'
        Align = alRight
        Flat = True
        Glyph.Data = {
          36030000424D3603000000000000360000002800000010000000100000000100
          18000000000000030000120B0000120B00000000000000000000FFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF9E4C6
          F8E1C0FBEEDBFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFEBA442EBA442F2C281FFFFFFF1DFD4CE9068CE
          9168CF9167D09167D09167D09166D19266D29266E3BBA0FFFFFFFFFFFFEBA442
          EBA442F2C281FFFFFFF0DFD4CD9068CE9068CE9168CF9167D09167D09167D091
          66D19266E3BBA0FFFFFFFFFFFFF9E4C6F8E1C0FBEEDBFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF9E4C6
          F8E1C0FBEEDBFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFDF943ACA7327F2C281FFFFFFF1DFD4CE9068CE
          9168CF9167D09167D09167D09166D19266D29266E3BBA0FFFFFFFFFFFFDE943A
          C87228F2C281FFFFFFF0DFD4CD9068CE9068CE9168CF9167D09167D09167D091
          66D19266E3BBA0FFFFFFFFFFFFF9E4C6F8E1C0FBEEDBFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF9E4C6
          F8E1C0FBEEDBFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFDF943ACA7327F2C281FFFFFFF1DFD4CE9068CE
          9168CF9167D09167D09167D09166D19266D29266E3BBA0FFFFFFFFFFFFDE943A
          C87228F2C281FFFFFFF0DFD4CD9068CE9068CE9168CF9167D09167D09167D091
          66D19266E3BBA0FFFFFFFFFFFFF9E4C6F8E1C0FBEEDBFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF}
        Visible = False
        OnClick = SelecionarClick
      end
      object edValor1: TMaskEdit
        AlignWithMargins = True
        Left = 64
        Top = 3
        Width = 110
        Height = 21
        Align = alClient
        TabOrder = 0
        Text = ''
        OnExit = ValorExit
      end
      object cbValor: TComboBox
        AlignWithMargins = True
        Left = 64
        Top = 3
        Width = 110
        Height = 21
        Align = alClient
        Style = csDropDownList
        TabOrder = 1
        Visible = False
        OnExit = ValorExit
      end
      object edSelecao: TEdit
        AlignWithMargins = True
        Left = 64
        Top = 3
        Width = 110
        Height = 21
        Align = alClient
        ParentShowHint = False
        ReadOnly = True
        ShowHint = True
        TabOrder = 2
        Visible = False
        OnKeyDown = SelecaoKeyDown
      end
    end
    object pnConteudo2: TPanel
      Left = 210
      Top = 0
      Width = 168
      Height = 27
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      Visible = False
      object lbValor2: TLabel
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 55
        Height = 21
        Align = alLeft
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Conte'#250'do at'#233
        Layout = tlCenter
        ExplicitLeft = 210
      end
      object edValor2: TMaskEdit
        AlignWithMargins = True
        Left = 64
        Top = 3
        Width = 101
        Height = 21
        Align = alClient
        TabOrder = 0
        Text = ''
        OnExit = ValorExit
      end
    end
    object pnBotoes: TPanel
      Left = 381
      Top = 0
      Width = 39
      Height = 27
      Align = alRight
      AutoSize = True
      BevelOuter = bvNone
      TabOrder = 2
      object btnAdicionar: TSpeedButton
        AlignWithMargins = True
        Left = 12
        Top = 3
        Width = 24
        Height = 21
        Align = alRight
        Flat = True
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clNavy
        Font.Height = -14
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        Glyph.Data = {
          36030000424D3603000000000000360000002800000010000000100000000100
          18000000000000030000120B0000120B00000000000000000000FFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEF9FCF2
          BCDDF2BCDDFEF9FCFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFF2BCDDD42691D42691F2BCDDFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF1B7DAD4
          2691D42691F1B7DAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFF1B7DAD42691D42691F1B7DAFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF1B7DAD4
          2691D42691F1B7DAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAFD
          F9C1E3F9BCE0F8BBDFF8BADFED98CAD454A1D353A0EC96C9F7B7DBF7B6DAF7B5
          D9F7BADBFEF9FCFFFFFFFFFFFFFAC3E5EE3BA9ED3AA7ED38A5EC36A3EC34A1EB
          319EEA2F9CE92D9AE92B97E82995E72793E62491F7BBDCFFFFFFFFFFFFFAC4E6
          EF40ADEF3EABEE3CA9ED3AA7ED38A5EC36A3EC34A1EB329FEA309CE92D9AE92B
          98E82996F8BCDEFFFFFFFFFFFFFFFAFDFBC5E7FAC0E4FABFE4FABFE3F693CFEE
          3AA7ED38A5F490CCF9BBE0F8BBDFF8BADEF8BEE0FEF9FCFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFABFE4EF3EACEE3CAAF9BEE2FFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAC1E5F0
          42B0F041AEFABFE3FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFBC2E7F147B4F145B2FAC0E5FFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFBC8EAF3
          4BB9F249B7FBC6E8FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFAFDFCC8EBFBC8EAFFFAFDFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
          FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF}
        ParentFont = False
        OnClick = AdicionarClick
      end
      object lblContador: TLabel
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 3
        Height = 21
        Cursor = crHandPoint
        Align = alRight
        Alignment = taRightJustify
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clNavy
        Font.Height = -11
        Font.Name = 'Tahoma'
        Font.Style = [fsUnderline]
        ParentFont = False
        Layout = tlCenter
        OnClick = ContadorClick
        ExplicitHeight = 13
      end
    end
  end
  object pnFilterTop: TPanel
    Left = 0
    Top = 0
    Width = 420
    Height = 33
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object SplitterCampo: TSplitter
      Left = 207
      Top = 0
      Height = 33
      ExplicitLeft = 90
    end
    object pnFilterCampo: TPanel
      Left = 0
      Top = 0
      Width = 207
      Height = 33
      Align = alLeft
      BevelOuter = bvNone
      TabOrder = 0
      object lbCampo: TLabel
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 55
        Height = 27
        Align = alLeft
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Campo'
        Layout = tlCenter
        ExplicitLeft = 4
        ExplicitTop = 7
        ExplicitHeight = 13
      end
      object cbCampo: TComboBox
        AlignWithMargins = True
        Left = 64
        Top = 3
        Width = 140
        Height = 21
        Align = alClient
        Style = csDropDownList
        TabOrder = 0
        OnChange = CampoChange
      end
    end
    object pnFilterCondicao: TPanel
      Left = 210
      Top = 0
      Width = 210
      Height = 33
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 1
      object lbCondicao: TLabel
        AlignWithMargins = True
        Left = 3
        Top = 3
        Width = 55
        Height = 27
        Align = alLeft
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Condi'#231#227'o'
        Layout = tlCenter
      end
      object cbCondicao: TComboBox
        AlignWithMargins = True
        Left = 64
        Top = 3
        Width = 143
        Height = 21
        Align = alClient
        Style = csDropDownList
        TabOrder = 0
        OnChange = CondicaoChange
      end
    end
  end
end
