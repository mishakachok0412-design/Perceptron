object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 842
  ClientWidth = 1127
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poDesigned
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object pbDraw: TPaintBox
    Left = 32
    Top = 167
    Width = 280
    Height = 280
    Align = alCustom
    OnMouseDown = pbDrawMouseDown
    OnMouseMove = pbDrawMouseMove
    OnMouseUp = pbDrawMouseUp
    OnPaint = pbDrawPaint
  end
  object lblResult: TLabel
    Left = 24
    Top = 528
    Width = 159
    Height = 45
    Align = alCustom
    Caption = #1056#1077#1079#1091#1083#1100#1090#1072#1090':'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -32
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Panel1: TPanel
    Left = 0
    Top = 0
    Width = 1127
    Height = 110
    Align = alTop
    Caption = #1052#1077#1085#1102
    TabOrder = 0
    object lblTopology: TLabel
      Left = 24
      Top = 16
      Width = 63
      Height = 15
      Align = alCustom
      Caption = #1058#1086#1087#1086#1083#1086#1075#1080#1103':'
    end
    object lblLR: TLabel
      Left = 15
      Top = 42
      Width = 72
      Height = 15
      Align = alCustom
      Caption = 'Learning rate:'
    end
    object lblEpochs: TLabel
      Left = 58
      Top = 74
      Width = 29
      Height = 15
      Align = alCustom
      Caption = #1069#1087#1086#1093':'
      OnClick = lblEpochsClick
    end
    object lblStatus: TLabel
      Left = 304
      Top = 83
      Width = 80
      Height = 15
      Align = alCustom
      Caption = #1057#1090#1072#1090#1091#1089': '#1043#1086#1090#1086#1074#1086
    end
    object edtTopology: TEdit
      Left = 104
      Top = 13
      Width = 121
      Height = 23
      Align = alCustom
      TabOrder = 0
      Text = '784,256,10'
    end
    object edtLR: TEdit
      Left = 104
      Top = 42
      Width = 121
      Height = 23
      Align = alCustom
      TabOrder = 1
      Text = '0.01'
    end
    object edtEpochs: TEdit
      Left = 104
      Top = 71
      Width = 121
      Height = 23
      Align = alCustom
      TabOrder = 2
      Text = '15'
    end
    object btnLoadCSV: TButton
      Left = 304
      Top = 38
      Width = 113
      Height = 25
      Align = alCustom
      Caption = #1047#1072#1075#1088#1091#1079#1080#1090#1100' CSV'
      TabOrder = 3
      OnClick = btnLoadCSVClick
    end
    object btnInit: TButton
      Left = 650
      Top = 12
      Width = 89
      Height = 25
      Align = alCustom
      Caption = #1057#1086#1079#1076#1072#1090#1100' '#1089#1077#1090#1100
      TabOrder = 4
      OnClick = btnInitClick
    end
    object btnTrain: TButton
      Left = 650
      Top = 70
      Width = 89
      Height = 25
      Align = alCustom
      Caption = #1054#1073#1091#1095#1080#1090#1100
      TabOrder = 5
      OnClick = btnTrainClick
    end
    object btnStop: TButton
      Left = 990
      Top = 38
      Width = 75
      Height = 25
      Align = alCustom
      Caption = #1057#1090#1086#1087
      TabOrder = 6
      OnClick = btnStopClick
    end
  end
  object memLog: TMemo
    Left = 0
    Top = 617
    Width = 1127
    Height = 225
    Align = alBottom
    Lines.Strings = (
      'Memo1')
    ReadOnly = True
    TabOrder = 1
  end
  object ChartLoss: TChart
    Left = 336
    Top = 110
    Width = 791
    Height = 507
    Legend.Visible = False
    Title.Text.Strings = (
      'Loss '#1087#1086' '#1101#1087#1086#1093#1072#1084)
    BottomAxis.Title.Caption = 'Epoch'
    LeftAxis.Title.Caption = 'MSE Loss'
    View3D = False
    Align = alRight
    TabOrder = 2
    DefaultCanvas = 'TGDIPlusCanvas'
    ColorPaletteIndex = 13
  end
  object btnClear: TButton
    Left = 32
    Top = 136
    Width = 75
    Height = 25
    Align = alCustom
    Caption = #1054#1095#1080#1089#1090#1080#1090#1100
    TabOrder = 3
    OnClick = btnClearClick
  end
  object btnPredict: TButton
    Left = 237
    Top = 136
    Width = 75
    Height = 25
    Align = alCustom
    Caption = #1056#1072#1089#1087#1086#1079#1085#1072#1090#1100
    TabOrder = 4
    OnClick = btnPredictClick
  end
  object btnSaveWeights: TButton
    Left = 32
    Top = 453
    Width = 97
    Height = 25
    Align = alCustom
    Caption = #1057#1086#1093#1088#1072#1085#1080#1090#1100' '#1074#1077#1089#1072
    TabOrder = 5
    OnClick = btnSaveWeightsClick
  end
  object btnLoadWeights: TButton
    Left = 221
    Top = 453
    Width = 91
    Height = 25
    Align = alCustom
    Caption = #1047#1072#1075#1088#1091#1079#1080#1090#1100' '#1074#1077#1089#1072
    TabOrder = 6
    OnClick = btnLoadWeightsClick
  end
  object edtCorrectDigit: TEdit
    Left = 200
    Top = 499
    Width = 112
    Height = 23
    TabOrder = 7
  end
  object btnSaveCustomDigit: TButton
    Left = 32
    Top = 499
    Width = 145
    Height = 23
    Caption = #1057#1086#1093#1088#1072#1085#1080#1090#1100' '#1074' '#1084#1086#1081' '#1076#1072#1090#1072#1089#1077#1090
    TabOrder = 8
    OnClick = btnSaveCustomDigitClick
  end
  object btnShuffleCSV: TButton
    Left = 32
    Top = 586
    Width = 113
    Height = 25
    Caption = #1055#1077#1088#1077#1084#1077#1096#1072#1090#1100' CSV'
    TabOrder = 9
    OnClick = btnShuffleCSVClick
  end
  object OpenDialog1: TOpenDialog
    Left = 440
    Top = 166
  end
end
