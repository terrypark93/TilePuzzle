object Setting_Form: TSetting_Form
  Left = 222
  Top = 249
  BorderStyle = bsDialog
  Caption = 'Game Settings'
  ClientHeight = 239
  ClientWidth = 345
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OldCreateOrder = False
  PixelsPerInch = 96
  TextHeight = 12
  object Label1: TLabel
    Left = 0
    Top = 8
    Width = 66
    Height = 12
    Caption = 'Image List'
  end
  object Label2: TLabel
    Left = 208
    Top = 8
    Width = 48
    Height = 12
    Caption = 'Preview'
  end
  object ListBox_Images: TListBox
    Left = 0
    Top = 22
    Width = 201
    Height = 171
    Ctl3D = False
    ImeName = ''
    ItemHeight = 12
    ParentCtl3D = False
    TabOrder = 0
    OnClick = ListBox_ImagesClick
  end
  object Panel1: TPanel
    Left = 207
    Top = 22
    Width = 127
    Height = 105
    BevelOuter = bvNone
    BorderStyle = bsSingle
    Color = clWhite
    Ctl3D = False
    ParentCtl3D = False
    TabOrder = 1
    object Image: TImage
      Left = 0
      Top = 0
      Width = 125
      Height = 103
      Align = alClient
      Center = True
      Proportional = True
      Stretch = True
    end
  end
  object Button_Add: TButton
    Tag = 101
    Left = 208
    Top = 136
    Width = 75
    Height = 23
    Caption = 'Add'
    OnClick = Button_AddClick
  end
  object Button_Delete: TButton
    Tag = 102
    Left = 208
    Top = 168
    Width = 75
    Height = 23
    Caption = 'Delete'
    OnClick = Button_AddClick
  end
  object Button_OK: TButton
    Tag = 103
    Left = 184
    Top = 208
    Width = 75
    Height = 23
    Caption = 'OK'
    ModalResult = 1
    OnClick = Button_AddClick
  end
  object Button_Cancel: TButton
    Tag = 104
    Left = 264
    Top = 208
    Width = 75
    Height = 23
    Caption = 'Cancel'
    ModalResult = 2
    OnClick = Button_AddClick
  end
  object Panel2: TPanel
    Left = 0
    Top = 200
    Width = 345
    Height = 1
    BevelOuter = bvNone
    Caption = 'Panel2'
    Color = clBlack
    Ctl3D = False
    ParentCtl3D = False
    TabOrder = 6
  end
  object OpenPictureDialog: TOpenPictureDialog
    Filter = 
      'All (*.jpg;*.jpeg;*.bmp)|*.jpg;*.jpeg;*.bmp|JPEG Image File (*.j' +
      'pg)|*.jpg|JPEG Image File (*.jpeg)|*.jpeg|Bitmaps (*.bmp)|*.bmp'
    Options = [ofHideReadOnly, ofAllowMultiSelect, ofEnableSizing]
    Title = 'Add Images'
    Left = 216
    Top = 32
  end
end
