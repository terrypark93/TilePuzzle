unit Main_Frm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, SebiPuzzleSkia,
  Vcl.ExtDlgs, Vcl.Imaging.jpeg, Vcl.Menus, Vcl.ImgList, Vcl.ExtCtrls,
  BitmapRgn, Vcl.StdCtrls, System.ImageList;

type
  TGameType = ( gtOnePic, gtUserDefine );

  TMain_Form = class(TForm)
    SebiScaleImage: TImage;
    PopupMenu: TPopupMenu;
    Menu_Randomize: TMenuItem;
    N1: TMenuItem;
    Menu_ShowNum: TMenuItem;
    ImageList_Icon: TImageList;
    Image_Back: TImage;
    N2: TMenuItem;
    Menu_About: TMenuItem;
    Label1: TLabel;
    N3: TMenuItem;
    Menu_Close: TMenuItem;
    Menu_SelectSkin: TMenuItem;
    N5: TMenuItem;
    N6: TMenuItem;
    N7: TMenuItem;
    N8: TMenuItem;
    N9: TMenuItem;
    N10: TMenuItem;
    N11: TMenuItem;
    N12: TMenuItem;
    Menu_GameType: TMenuItem;
    Menu_OnePic: TMenuItem;
    Menu_UserDefine: TMenuItem;
    Timer: TTimer;
    Label_Time: TLabel;
    ListBox_About: TListBox;
    Timer_About: TTimer;
    Image_totti: TImage;
    Menu_Diff: TMenuItem;
    Menu_Diff_1: TMenuItem;
    Menu_Diff_2: TMenuItem;
    Menu_Diff_3: TMenuItem;
    ImageList1: TImageList;
    procedure ButtonsClick( Sender : TObject );
    procedure PopupMenuPopup(Sender: TObject);
    procedure FormPaint(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormDestroy(Sender: TObject);
    procedure Menu_RandomizeDrawItem(Sender: TObject; ACanvas: TCanvas;
      ARect: TRect; Selected: Boolean);
    procedure Menu_RandomizeMeasureItem(Sender: TObject; ACanvas: TCanvas;
      var Width, Height: Integer);
    procedure Menu_SelectSkinClick(Sender: TObject);
    procedure SebiPuzzleSuccess(Sender: TObject);
    procedure SebiPuzzleRandomizeBlock(Sender: TObject);
    procedure TimerTimer(Sender: TObject);
    procedure Timer_AboutTimer(Sender: TObject);
    procedure SebiPuzzleMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure Menu_DiffClick(Sender: TObject);
  private
    SebiPuzzle: TSebiPuzzleSkia;
    FAboutLoading : Boolean;
    mBottom : Integer;
    pTime : Integer;
    FCurLevel : Integer;
    FPicList : TStrings;
    FGameType : TGameType;
    Bmp_Char : TBitmap;
    procedure WMEraseBkgnd( var Message: TMessage ); message WM_ERASEBKGND;
    procedure Load_Resource( ResName : String );
    procedure CreatePuzzle;
    function FindDemoFile(const RelativeFileName: string): string;
    procedure LoadPictureFile(const FileName: string);
  public
    procedure Draw_AboutMessage( ACanvas : TCanvas );
    procedure Open_Image;
    procedure Create_SkinBitmap;
    procedure Execute_UserDefineGame;
  end;

const
  Skin_Name : Array [ 201..208 ] of String = (
                'ELF_M', 'ELF_F',
                'KNIGHT_M', 'KNIGHT_F',
                'MAGIC_M', 'MAGIC_F',
                'PRINCE', 'PRINCESS' );
  Diff_Level : Array [ 401..403 ] of Integer = (
                 4, 6, 8 );
var
  Main_Form: TMain_Form;

implementation
uses
  Setting_Frm;
{$R skin.RES}
{$R *.DFM}

procedure TMain_Form.ButtonsClick(Sender: TObject);
begin
  case TComponent( Sender ).Tag of
  101 : SebiPuzzle.RandomizeBlock;
  102 : begin
          TMenuItem( Sender ).Checked := not TMenuItem( Sender ).Checked;
          SebiPuzzle.ShowNumber := TMenuItem( Sender ).Checked;
        end;
  103 : begin
          FAboutLoading := True;
          mBottom := SebiPuzzle.Height - 3;
          Timer_About.Enabled := True;
        end;
  109 : Close;

  201..208 : begin
          TMenuItem( Sender ).Checked := True;
          Load_Resource( Skin_Name[ TComponent( Sender ).Tag ] );
        end;
  301 : begin
          FCurLevel := 0;
          TMenuItem( Sender ).Checked := True;
          FGameType := gtOnePic;
          Open_Image;
        end;
  302 : begin
          FCurLevel := 0;
          TMenuItem( Sender ).Checked := True;
          FGameType := gtUserDefine;
          ShowSetting_Form( FPicList );
          Execute_UserDefineGame;
        end;
  401..403 : begin
          TMenuItem( Sender ).Checked := True;
          SebiPuzzle.Num := Diff_Level[ TComponent( Sender ).Tag ];
        end;
  end;
end;

procedure TMain_Form.PopupMenuPopup(Sender: TObject);
begin
  if Menu_ShowNum.Checked then Menu_ShowNum.ImageIndex := 8
                          else Menu_ShowNum.ImageIndex := 9;
end;

procedure TMain_Form.FormPaint(Sender: TObject);
var
  Bmp : TBitmap;
  CharRgn : HRGN;
begin
  Bmp := TBitmap.Create;
  Bmp.PixelFormat := pf16bit;
  Bmp.Assign( Image_Back.Picture.Bitmap );
  CharRgn := CreateBitmapRgn( Bmp );
  try
    SetWindowRgn( Handle, CharRgn, True );
    Canvas.Draw( 0, 0, Bmp );
  finally
    DeleteObject( CharRgn );
    Bmp.Free;
  end;
end;

procedure TMain_Form.Load_Resource(ResName: String);
begin
  Bmp_Char.PixelFormat := pf16bit;
  Bmp_Char.Transparent := True;
  Bmp_Char.TransparentColor := clBlue;
  BMP_Char.LoadFromResourceName( HInstance, ResName );
  Create_SkinBitmap;  
end;

procedure TMain_Form.FormCreate(Sender: TObject);
var
  FileName: string;
begin
  FAboutLoading := False;
  FGameType := gtOnePic;
  FPicList := TStringList.Create;
  Bmp_Char := TBitmap.Create;
  CreatePuzzle;
  FileName := FindDemoFile('Resources\totti.jpg');
  if FileName <> '' then
    Image_totti.Picture.LoadFromFile(FileName);
  Load_Resource( 'ELF_F' );
end;

procedure TMain_Form.FormMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ReleaseCapture;
  SendMessage( handle, WM_SYSCOMMAND, $F012, 0 );
end;

procedure TMain_Form.WMEraseBkgnd(var Message: TMessage);
begin

end;

function TMain_Form.FindDemoFile(const RelativeFileName: string): string;
begin
  Result := ExpandFileName(RelativeFileName);
  if FileExists(Result) then
    Exit;

  Result := IncludeTrailingPathDelimiter(ExtractFilePath(Application.ExeName)) + RelativeFileName;
  if FileExists(Result) then
    Exit;

  Result := ExpandFileName(IncludeTrailingPathDelimiter(ExtractFilePath(Application.ExeName)) +
    '..\..\' + RelativeFileName);
  if not FileExists(Result) then
    Result := '';
end;

procedure TMain_Form.CreatePuzzle;
const
  DefaultPicture = 'Resources\puppy.jpg';
var
  FileName: string;
begin
  SebiPuzzle := TSebiPuzzleSkia.Create(Self);
  SebiPuzzle.Parent := Self;
  SebiPuzzle.Left := 216;
  SebiPuzzle.Top := 24;
  SebiPuzzle.FixSize := 350;
  SebiPuzzle.Num := 4;
  SebiPuzzle.ShowNumber := True;
  SebiPuzzle.PopupMenu := PopupMenu;
  SebiPuzzle.OnMouseDown := SebiPuzzleMouseDown;
  SebiPuzzle.OnRandomizeBlock := SebiPuzzleRandomizeBlock;
  SebiPuzzle.OnSuccess := SebiPuzzleSuccess;

  FileName := FindDemoFile(DefaultPicture);
  if FileName <> '' then
    LoadPictureFile(FileName);
end;

procedure TMain_Form.LoadPictureFile(const FileName: string);
begin
  SebiScaleImage.Picture.LoadFromFile(FileName);
  SebiPuzzle.Picture.LoadFromFile(FileName);
end;

procedure TMain_Form.Open_Image;
begin
  with TOpenPictureDialog.Create( self ) do
  begin
    Title := 'Open Image';
    Filter := 'Image files (*.bmp;*.jpg;*.jpeg)|*.bmp;*.jpg;*.jpeg';
    if Execute then
    begin
      LoadPictureFile(FileName);
      Create_SkinBitmap;
    end;
  end;
end;


procedure TMain_Form.Create_SkinBitmap;
var
  Bmp : TBitmap;
  Board_Rect : TRect;
  Board_Width, Board_Height : Integer;
begin
  Bmp := TBitmap.Create;
  try
    Bmp.PixelFormat := pf16bit;
    Bmp.Width := 600;
    Bmp.Height := 455;
    Board_Width := SebiScaleImage.Width + SebiPuzzle.Width + 30;
    Board_Height := SebiPuzzle.Height + 30;
    Board_Rect := Rect( 30, 1, 30 + Board_Width, 1 + Board_Height );
    with Bmp.Canvas do
    begin
      Brush.Color := clBlue;
      FillRect( Rect( 0, 0, Bmp.Width, Bmp.Height ) );
      Pen.Width := 3;
      Pen.Color := clBlack;
      Brush.Color := clWhite;
      RoundRect( 60, 10, 60 + Board_Width , 10 + Board_Height, 20, 20 );
      Draw( 3, 150, Bmp_Char );
    end;
    Image_Back.Picture.Bitmap.Assign( Bmp );
    Repaint;
  finally
    Bmp.Free;
  end;
end;

procedure TMain_Form.FormDestroy(Sender: TObject);
begin
  Bmp_Char.Free;
  FPicList.Clear;
  FPicList.Free;
end;

procedure TMain_Form.Menu_RandomizeDrawItem(Sender: TObject;
  ACanvas: TCanvas; ARect: TRect; Selected: Boolean);
var
  SelRect : TRect;
  procedure DrawDivideLine;
  begin
    with ACanvas do
    begin
       MoveTo( 23, ARect.Top + ( ARect.Bottom - ARect.Top ) div 2 );
       LineTo( ARect.Right, ARect.Top + ( ARect.Bottom - ARect.Top ) div 2 );
    end;
  end;
  procedure DrawRectLine;
  begin
    with ACanvas do
    begin
      Pen.Color := clBlack;
      Pen.Width := 1;
      MoveTo( ARect.Left, ARect.Top );
      LineTo( ARect.Right - 2, ARect.Top );
      LineTo( ARect.Right - 2, ARect.Bottom - 1);
      LineTo( ARect.Left, ARect.Bottom - 1);
      LineTo( ARect.Left, ARect.Top );
    end;
  end;
begin
  with ACanvas do
  begin
    Brush.Color := clWhite;
    FillRect( ARect );

    Brush.Color := clBtnFace;
    FillRect( Rect( ARect.Left, ARect.Top, ARect.Left + 22, ARect.Bottom ) );

    SelRect := Rect( ARect.Left + 2, ARect.Top + 2, ARect.Right - 2, ARect.Bottom - 2 );

    Brush.Color := clWhite;
    if TMenuItem( Sender ).Enabled then
      Font.Color := clBlack
    else
      Font.Color := clBtnShadow;

    if Selected then
    begin
      ImageList_Icon.Draw( ACanvas, SelRect.Left +2, SelRect.Top + 2, TMenuItem( Sender ).ImageIndex, True );
      TextOut( 25, SelRect.Top + 2, TMenuItem( Sender ).Caption );
      DrawRectLine;
    end
    else
    begin
      ImageList_Icon.Draw( ACanvas, SelRect.Left + 2, SelRect.Top + 2, TMenuItem( Sender ).ImageIndex, True );
      if TMenuItem( Sender ).Caption = '-' then
        DrawDivideLine
      else
        TextOut( 25, SelRect.Top + 2, TMenuItem( Sender ).Caption );
    end;
    TextOut( ARect.Left + 150, SelRect.Top + 2, ShortCutToText(TMenuItem(Sender).ShortCut));
    MoveTo( 22, 0 );
    LineTo( 22, ARect.Bottom );
  end;
end;

procedure TMain_Form.Menu_RandomizeMeasureItem(Sender: TObject;
  ACanvas: TCanvas; var Width, Height: Integer);
begin
  Width := 120;
  if TMenuItem( Sender ).Caption = '-' then
    Height := 12
  else
    Height := 24;
end;

procedure TMain_Form.Menu_SelectSkinClick(Sender: TObject);
var
  i : Integer;
  Item : TMenuItem;
begin
  for i := 0 to TMenuItem( Sender ).Count - 1 do
  begin
    Item := TMenuItem( Sender ).Items[ i ];
    if Item.Checked and ( Item.GroupIndex > 0 ) then Item.ImageIndex := 8
                                                else Item.ImageIndex := 9;
  end;
end;

procedure TMain_Form.SebiPuzzleSuccess(Sender: TObject);
begin
  Timer.Enabled := False;
  ShowMessage(Format('Completed in %d seconds.', [pTime]));
  case FGameType of
  gtOnePic : ;
  gtUserDefine : Execute_UserDefineGame;
  end;
end;

procedure TMain_Form.Execute_UserDefineGame;
begin
  if FPicList.Count > 0 then
  begin
    if FCurLevel = FPicList.Count then Exit;
    LoadPictureFile(FPicList[FCurLevel]);
    Create_SkinBitmap;
    SebiPuzzle.RandomizeBlock;
    Inc( FCurLevel );
  end
  else ShowMessage('No image list has been configured.');
end;

procedure TMain_Form.SebiPuzzleRandomizeBlock(Sender: TObject);
begin
  pTime := 0;
  Timer.Enabled := True;
end;

procedure TMain_Form.TimerTimer(Sender: TObject);
begin
  Inc( pTime );
  Label_Time.Caption := IntToStr(pTime) + ' sec';
end;

procedure TMain_Form.Draw_AboutMessage(ACanvas: TCanvas);
var
  i : Integer;
  Bmp : TBitmap;
  Pos_Top : Integer;
begin
  Pos_Top := 0;
  Bmp := TBitmap.Create;
  try
    Bmp.Width := SebiPuzzle.Width;
    Bmp.Height := SebiPuzzle.Height;
    with Bmp.Canvas do
    begin
      Brush.Color := clWhite;
      Rectangle( 0, 0, Bmp.Width, Bmp.Height );
      Font.Name := 'Segoe UI';
      Font.Size := 9;
      for i := 0 to ListBox_About.Items.Count - 1 do
      begin
        if i = 0 then Font.Style := Font.Style + [ fsBold ]
                 else Font.Style := Font.Style - [ fsBold ];
        Pos_Top := mBottom + ( i * 13 );
        TextOut( 10, Pos_Top, ListBox_About.Items[ i ] );
      end;

      Draw( 10, Pos_Top + 15, Image_totti.Picture.Graphic );
      TextOut(15 + Image_totti.Width, Pos_Top + Image_totti.Height, 'My dog [Totti]');
      MoveTo( 0, Bmp.Height - 1 );
      LineTo( Bmp.Width, Bmp.Height - 1 );
    end;
    ACanvas.Draw( 0, 0, Bmp );
  finally
    Bmp.Free;
  end;
end;

procedure TMain_Form.Timer_AboutTimer(Sender: TObject);
begin
  if mBottom < 10 then TTimer( Sender ).Enabled := False;
  Dec( mBottom );
  Draw_ABoutMessage( SebiPuzzle.Canvas );
end;

procedure TMain_Form.SebiPuzzleMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Timer_About.Enabled or FAboutLoading then
  begin
    Timer_About.Enabled := False;
    FAboutLoading := False;
    SebiPuzzle.Refresh;
  end;
end;

procedure TMain_Form.Menu_DiffClick(Sender: TObject);
var
  i : Integer;
  Item : TMenuItem;
begin
  for i := 0 to TMenuItem( Sender ).Count - 1 do
  begin
     Item := TMenuItem( Sender ).Items[ i ];
     if Item.Checked then Item.ImageIndex := 8
                     else Item.ImageIndex := 9;
  end;
end;

end.
