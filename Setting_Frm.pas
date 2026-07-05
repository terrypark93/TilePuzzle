unit Setting_Frm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtDlgs,
  Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.ComCtrls, Vcl.Imaging.jpeg;

type
  TSetting_Form = class(TForm)
    OpenPictureDialog: TOpenPictureDialog;
    ListBox_Images: TListBox;
    Label1: TLabel;
    Panel1: TPanel;
    Label2: TLabel;
    Image: TImage;
    Button_Add: TButton;
    Button_Delete: TButton;
    Button_OK: TButton;
    Button_Cancel: TButton;
    Panel2: TPanel;
    procedure Button_AddClick(Sender: TObject);
    procedure ListBox_ImagesClick(Sender: TObject);
  private
    procedure Add_Image;
    procedure Delete_Image;
  public
    { Public declarations }
  end;

  procedure ShowSetting_Form( AList : TStrings );

var
  Setting_Form: TSetting_Form;

implementation

{$R *.DFM}

procedure ShowSetting_Form( AList : TStrings );
begin
  with TSetting_Form.Create( nil ) do
  begin
    try
      ListBox_Images.Items.Assign( AList );
      if ShowModal = mrOk then
        AList.Assign( ListBox_Images.Items );
    finally
      Free;
    end;
  end;
end;

{ TSetting_Form }

procedure TSetting_Form.Add_Image;
var
  i : Integer;
begin
  with OpenPictureDialog do
  begin
    if Execute then
    begin
      if Files.Count > 0 then
        for i := 0 to Files.Count - 1 do
          ListBox_Images.Items.Add( Files[ i ] );
    end;
  end;
end;

procedure TSetting_Form.Delete_Image;
var
  Index : Integer;
begin
  Index := ListBox_Images.ItemIndex;
  if Index >= 0 then ListBox_Images.Items.Delete( Index );
end;

procedure TSetting_Form.Button_AddClick(Sender: TObject);
begin
  case TComponent( Sender ).Tag of
  101 : Add_Image;
  102 : Delete_Image;
  103 : ModalResult := mrOk;
  104 : ModalResult := mrCancel;
  end;
end;

procedure TSetting_Form.ListBox_ImagesClick(Sender: TObject);
const
  Message_NotFound = 'Image file not found.' + #13#10 + '(%s)';
var
  FileName : String;
begin
  FileName := ListBox_Images.Items[ ListBox_Images.itemIndex ];
  if FileExists( FileName ) then
    Image.Picture.LoadFromFile( FileName )
  else
  begin
    Image.Picture.Graphic := nil;
    ShowMessage( Format( Message_NotFound, [ FileName ] ) );
  end;
end;

end.
