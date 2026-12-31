inherited frmAliquotaNominalCadastroFrame: TfrmAliquotaNominalCadastroFrame
  inherited sbCampos: TScrollBox
    inherited pnCampos: TPanel
      Height = 232
      ExplicitHeight = 232
      object lblTipoTributo: TLabel
        Left = 16
        Top = 12
        Width = 37
        Height = 13
        Caption = 'Tributo'
      end
      object lblTipoAliquota: TLabel
        Left = 176
        Top = 12
        Width = 79
        Height = 13
        Caption = 'Tipo de al'#237'quota'
      end
      object lblUf: TLabel
        Left = 16
        Top = 56
        Width = 13
        Height = 13
        Caption = 'UF'
      end
      object lblMunicipio: TLabel
        Left = 232
        Top = 56
        Width = 43
        Height = 13
        Caption = 'Munic'#237'pio'
      end
      object lblAliquota: TLabel
        Left = 16
        Top = 100
        Width = 60
        Height = 13
        Caption = 'Al'#237'quota (%)'
      end
      object lblInicioVigencia: TLabel
        Left = 136
        Top = 100
        Width = 82
        Height = 13
        Caption = 'In'#237'cio da vig'#234'ncia'
      end
      object lblFimVigencia: TLabel
        Left = 240
        Top = 100
        Width = 157
        Height = 13
        Caption = 'Fim da vig'#234'ncia (em branco: aberta)'
      end
      object lblFonteOficial: TLabel
        Left = 16
        Top = 144
        Width = 59
        Height = 13
        Caption = 'Fonte oficial'
      end
      object cbTipoTributo: TComboBox
        Left = 16
        Top = 28
        Width = 144
        Height = 21
        Style = csDropDownList
        TabOrder = 0
        OnChange = cbTipoTributoChange
      end
      object cbTipoAliquota: TComboBox
        Left = 176
        Top = 28
        Width = 144
        Height = 21
        Style = csDropDownList
        TabOrder = 1
        OnChange = cbTipoAliquotaChange
      end
      inline fraUf: TfrmSeletorEntidadeFrame
        Left = 16
        Top = 72
        Width = 200
        Height = 21
        Color = clBtnFace
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'Tahoma'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        TabOrder = 2
        ExplicitLeft = 16
        ExplicitTop = 72
        ExplicitWidth = 200
        inherited cbSelecao: TComboBox
          Width = 200
          ExplicitWidth = 200
        end
      end
      inline fraMunicipio: TfrmSeletorEntidadeFrame
        Left = 232
        Top = 72
        Width = 352
        Height = 21
        Color = clBtnFace
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'Tahoma'
        Font.Style = []
        ParentColor = False
        ParentFont = False
        TabOrder = 3
        ExplicitLeft = 232
        ExplicitTop = 72
        ExplicitWidth = 352
        inherited cbSelecao: TComboBox
          Width = 352
          ExplicitWidth = 352
        end
      end
      object edAliquota: TEdit
        Left = 16
        Top = 116
        Width = 104
        Height = 21
        TabOrder = 4
      end
      object edInicioVigencia: TMaskEdit
        Left = 136
        Top = 116
        Width = 80
        Height = 21
        EditMask = '!99/99/9999;1;_'
        MaxLength = 10
        TabOrder = 5
        Text = '  /  /    '
      end
      object edFimVigencia: TMaskEdit
        Left = 240
        Top = 116
        Width = 80
        Height = 21
        EditMask = '!99/99/9999;1;_'
        MaxLength = 10
        TabOrder = 6
        Text = '  /  /    '
      end
      object mmFonteOficial: TMemo
        Left = 16
        Top = 160
        Width = 568
        Height = 64
        ScrollBars = ssVertical
        TabOrder = 7
      end
    end
    inherited fraValidacao: TfrmValidationPanelFrame
      Top = 232
      ExplicitTop = 232
    end
  end
end
