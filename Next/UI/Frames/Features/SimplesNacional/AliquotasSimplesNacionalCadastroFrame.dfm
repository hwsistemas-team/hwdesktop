inherited frmAliquotasSimplesNacionalCadastroFrame: TfrmAliquotasSimplesNacionalCadastroFrame
  inherited sbCampos: TScrollBox
    inherited pnCampos: TPanel
      Height = 320
      ExplicitHeight = 320
      object lblPeriodo: TLabel
        Left = 16
        Top = 12
        Width = 91
        Height = 13
        Caption = 'Per'#237'odo (AAAAMM)'
      end
      object lblFatorR: TLabel
        Left = 136
        Top = 12
        Width = 158
        Height = 13
        Caption = 'Fator R igual ou superior a 28%?'
      end
      object lblCbs: TLabel
        Left = 274
        Top = 58
        Width = 90
        Height = 13
        Alignment = taCenter
        AutoSize = False
        Caption = 'CBS (%)'
      end
      object lblIbs: TLabel
        Left = 372
        Top = 58
        Width = 90
        Height = 13
        Alignment = taCenter
        AutoSize = False
        Caption = 'IBS (%)'
      end
      object lblAnexo1: TLabel
        Left = 16
        Top = 82
        Width = 250
        Height = 13
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Anexo I'
      end
      object lblAnexo2: TLabel
        Left = 16
        Top = 110
        Width = 250
        Height = 13
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Anexo II'
      end
      object lblAnexo3: TLabel
        Left = 16
        Top = 138
        Width = 250
        Height = 13
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Anexo III'
      end
      object lblAnexo3SemRedistribuicao: TLabel
        Left = 16
        Top = 166
        Width = 250
        Height = 13
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Anexo III sem redistribui'#231#227'o do ISS'
      end
      object lblAnexo4: TLabel
        Left = 16
        Top = 194
        Width = 250
        Height = 13
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Anexo IV'
      end
      object lblAnexo4SemRedistribuicao: TLabel
        Left = 16
        Top = 222
        Width = 250
        Height = 13
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Anexo IV sem redistribui'#231#227'o do ISS'
      end
      object lblAnexo5: TLabel
        Left = 16
        Top = 250
        Width = 250
        Height = 13
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Anexo V'
      end
      object lblAnexo5SemRedistribuicao: TLabel
        Left = 16
        Top = 278
        Width = 250
        Height = 13
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'Anexo V sem redistribui'#231#227'o do ISS'
      end
      object edPeriodo: TMaskEdit
        Left = 16
        Top = 28
        Width = 100
        Height = 21
        EditMask = '!9999-99;0;_'
        MaxLength = 6
        TabOrder = 1
        Text = '      '
      end
      object cbFatorR: TComboBox
        Left = 136
        Top = 28
        Width = 160
        Height = 21
        Style = csDropDownList
        TabOrder = 2
      end
      object edAnexo1Cbs: TEditHw
        Left = 274
        Top = 82
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 3
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo1Ibs: TEditHw
        Left = 372
        Top = 82
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 4
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo2Cbs: TEditHw
        Left = 274
        Top = 110
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 5
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo2Ibs: TEditHw
        Left = 372
        Top = 110
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 6
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo3Cbs: TEditHw
        Left = 274
        Top = 138
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 7
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo3Ibs: TEditHw
        Left = 372
        Top = 138
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 8
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo3SemRedistribuicaoCbs: TEditHw
        Left = 274
        Top = 166
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 9
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo3SemRedistribuicaoIbs: TEditHw
        Left = 372
        Top = 166
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 10
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo4Cbs: TEditHw
        Left = 274
        Top = 194
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 11
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo4Ibs: TEditHw
        Left = 372
        Top = 194
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 12
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo4SemRedistribuicaoCbs: TEditHw
        Left = 274
        Top = 222
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 13
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo4SemRedistribuicaoIbs: TEditHw
        Left = 372
        Top = 222
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 14
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo5Cbs: TEditHw
        Left = 274
        Top = 250
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 15
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo5Ibs: TEditHw
        Left = 372
        Top = 250
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 16
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo5SemRedistribuicaoCbs: TEditHw
        Left = 274
        Top = 278
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 17
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
      object edAnexo5SemRedistribuicaoIbs: TEditHw
        Left = 372
        Top = 278
        Width = 90
        Height = 21
        Hint = 'At'#233' 3 inteiros e 5 casas; use ponto'
        ParentShowHint = False
        ShowHint = True
        TabOrder = 18
        MaxLength = 9
        Formato = fNumber
        FormatSize = '0.5'
        Nullable = True
        ExactValue = True
        StrictDecimals = True
        Alignment = taLeftJustify
      end
    end
    inherited fraValidacao: TfrmValidationPanelFrame
      Top = 320
    end
  end
end
