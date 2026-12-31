inherited frmOperacaoInternaCadastroFrame: TfrmOperacaoInternaCadastroFrame
  inherited sbCampos: TScrollBox
    inherited pnCampos: TPanel
      Height = 300
      ExplicitHeight = 300
      object pcSecoes: TPageControl
        Left = 0
        Top = 0
        Width = 736
        Height = 300
        ActivePage = tsCadastro
        Align = alTop
        TabOrder = 0
        object tsCadastro: TTabSheet
          Caption = 'Cadastro'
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
            Width = 696
            Height = 24
            Anchors = [akLeft, akTop, akRight]
            CharCase = ecUpperCase
            MaxLength = 128
            TabOrder = 1
          end
          inline fraEmpresas: TfrmEmpresaChecklistFrame
            Left = 16
            Top = 134
            Width = 696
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
            ExplicitWidth = 696
            ExplicitHeight = 120
            inherited clbEmpresas: TCheckListBox
              Width = 696
              Height = 120
              ExplicitWidth = 696
              ExplicitHeight = 120
            end
          end
        end
        object tsConfiguracoes: TTabSheet
          Caption = 'Configura'#231#245'es'
          object lblSentido: TLabel
            Left = 16
            Top = 16
            Width = 44
            Height = 16
            Caption = 'Sentido'
          end
          object cbSentido: TComboBox
            Left = 16
            Top = 36
            Width = 240
            Height = 24
            Style = csDropDownList
            TabOrder = 0
            OnChange = cbSentidoChange
          end
          object gbCreditoCusto: TGroupBox
            Left = 16
            Top = 76
            Width = 696
            Height = 136
            Anchors = [akLeft, akTop, akRight]
            Caption = 'Cr'#233'dito de IBS e CBS no custo'
            TabOrder = 1
            Visible = False
            object lblCreditoRegular: TLabel
              Left = 16
              Top = 28
              Width = 148
              Height = 16
              Caption = 'Cr'#233'dito no regime regular'
            end
            object lblCreditoMonofasico: TLabel
              Left = 16
              Top = 82
              Width = 126
              Height = 16
              Caption = 'Cr'#233'dito na monofasia'
            end
            object cbCreditoRegular: TComboBox
              Left = 16
              Top = 48
              Width = 260
              Height = 24
              Style = csDropDownList
              TabOrder = 0
            end
            object cbCreditoMonofasico: TComboBox
              Left = 16
              Top = 102
              Width = 260
              Height = 24
              Style = csDropDownList
              TabOrder = 1
            end
          end
        end
      end
    end
    inherited fraValidacao: TfrmValidationPanelFrame
      Top = 300
      ExplicitTop = 300
    end
  end
end
