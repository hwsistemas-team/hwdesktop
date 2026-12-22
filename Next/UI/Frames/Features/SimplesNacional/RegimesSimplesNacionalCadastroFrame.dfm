inherited frmRegimesSimplesNacionalCadastroFrame: TfrmRegimesSimplesNacionalCadastroFrame
  inherited sbCampos: TScrollBox
    inherited pnCampos: TPanel
      Height = 150
      ExplicitHeight = 150
      object lblInicioVigencia: TLabel
        Left = 16
        Top = 12
        Width = 82
        Height = 13
        Caption = 'In'#237'cio da vig'#234'ncia'
      end
      object lblFimVigencia: TLabel
        Left = 136
        Top = 12
        Width = 73
        Height = 13
        Caption = 'Fim da vig'#234'ncia'
      end
      object lblRegime: TLabel
        Left = 240
        Top = 12
        Width = 35
        Height = 13
        Caption = 'Regime do IBS/CBS'
      end
      object edInicioVigencia: TMaskEdit
        Left = 16
        Top = 28
        Width = 80
        Height = 21
        EditMask = '!99/99/0000;1;_'
        MaxLength = 10
        TabOrder = 0
        Text = '  /  /    '
      end
      object edFimVigencia: TMaskEdit
        Left = 136
        Top = 28
        Width = 80
        Height = 21
        TabStop = False
        Enabled = False
        EditMask = '!99/99/0000;1;_'
        MaxLength = 10
        ReadOnly = True
        TabOrder = 1
        Text = '  /  /    '
      end
      object cbRegime: TComboBox
        Left = 240
        Top = 28
        Width = 280
        Height = 21
        Style = csDropDownList
        TabOrder = 2
      end
      object lblTpRegimeIBSCBS: TLabel
        Left = 16
        Top = 56
        Width = 129
        Height = 13
        Caption = 'Regime Federal, Regime IBS CBS, Pendencia Simples (NFe/NFCe apenas)'
      end
      object cbTpRegimeIBSCBS: TComboBox
        Left = 16
        Top = 72
        Width = 504
        Height = 21
        Style = csDropDownList
        TabOrder = 3
      end
    end
    inherited fraValidacao: TfrmValidationPanelFrame
      Top = 150
      ExplicitTop = 150
    end
  end
end
