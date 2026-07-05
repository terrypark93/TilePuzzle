{***************************************************************************}
{  Date: 11.01.2001                                          Time: 17:30:40 }
{  Copyright (c) 2001                                                       }
{  � by Hongsebi                                            TSebiPuzzle 1.0 }
{                                                                           }
{                                              for DELPHI 5, Win98,Win2K    }
{  feel free to contact me:                                                 }
{  hspark@inprise.co.kr                                                     }
{  http://myhome.netsgo.com/parkhs98                                        }
{                                                                           }
{  All Rights Reserved.                                                     }
{  이 컴포넌트는 자유롭게 사용하실 수 있으나, 상업용 목적으로 사용을 금합니다.}
{                                                                           }
{                                                                           }
{                                                                           }
{***************************************************************************}

unit SebiPuzzle;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, mmSystem;

const
  MAX_SIZE = 9;

type
  TGameState = ( gsReady, gsPlaying, gsOver );
  TFitStyle = ( fsGaro, fsSero );
  TPaintEvent = procedure( Sender: TObject; var DefPaint: Boolean ) of Object;
  TBlockMoveEvent = procedure( Sender : TObject ) of Object;
  TRandomizeBlockEvent = procedure( Sender : TObject ) of Object;
  TSuccessEvent = procedure( Sender: TObject ) of Object;

  TSebiPuzzle = class(TCustomControl)
  private
    FImageList : TList;
    FNumberedList : TList;

    FAnimation : Boolean;
    FColor : TColor;
    FNum : Integer;
    FPicture : TPicture;
    FSound : Boolean;
    FStartTime : String;
    FRandomized : Boolean;
    FOnBlockMove : TBlockMoveEvent;
    FOnRandomizeBlock : TRandomizeBlockEvent;
    FOnSuccess : TSuccessEvent;
    FOnPaint: TPaintEvent;
    FSourceBitmap : TBitmap;
    FBufBitmap  : TBitmap;
    FAnimateBitmap : TBitmap;
    FMapInfo : array[ 0..MAX_SIZE, 0..MAX_SIZE ] of Integer;
    FRectInfo: array[ 0..99 ] of TRect;
    FFromBlock, FToBlock : TPoint;
    FShowNumber : Boolean;
    FImageNum : Integer;
    FBlockWidth, FBlockHeight : Integer;
    FOrgCursor : TCursor;
    FFixSize: Integer;
    FGameState : TGameState;
    procedure FreeObject;
    procedure PictureChanged(Sender: TObject);
    procedure SetSize;
    function CanMoveBlock( Blcok : TPoint ) : Integer;
    function CanMoveUp( Blcok : TPoint ) : Boolean;
    function CanMoveDown( Blcok : TPoint ) : Boolean;
    function CanMoveLeft( Blcok : TPoint ) : Boolean;
    function CanMoveRight( Blcok : TPoint ) : Boolean;
    function CheckBlock( X, Y : Integer ): Integer;
    procedure MoveBlock( Key: Word );
    procedure Draw_OrgImage;
    procedure DrawScaledImageSize;
    procedure DevideImage;
    procedure DrawDevidedImage;
    procedure Draw_RectLine( ACanvas: TCanvas; ARect : TRect );
    procedure ExchangeBlockInfo( Block : TPoint );
    procedure RedrawImage;
    procedure GetMapNumber( BlockNum: Integer; var X, Y : Integer );
    procedure Play_Sound( Asound : Integer );
    procedure Check_Success;
    procedure DrawAnimation( FromBlock, ToBlock : TPoint );
    procedure DrawNumberRect( ACanvas : TCanvas; Num :Integer );
    procedure SetNum(Value: Integer);
    procedure SetPicture(Value: TPicture);
    procedure SetShowNumber(const Value: Boolean);
    procedure DrawNewPicture;
    procedure SetSound(Value: Boolean);
    procedure Move( X, Y : Integer );
    procedure SetCursor( X, Y : Integer );
    function GetStartTime: String;
    procedure SetColor(const Value: TColor);
    procedure WMPaint( var Message: TWMPaint ); message WM_PAINT;
    procedure CMMouseLeave( var Message : TMessage ); message CM_MOUSELEAVE;
    procedure WMGetDlgCode(var Message: TWMGetDlgCode); message WM_GETDLGCODE;

    procedure Draw_ZoomAnimation;
    procedure SetFixSize(Value: Integer);
  protected
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create( AOwner : TComponent ); override;
    destructor Destroy; override;
    procedure RandomizeBlock;
    property StartTime : String read GetStartTime;
    property Canvas;
  published
    property PopupMenu;
    property Animation : Boolean read FAnimation write FAnimation default True;
    property Color : TColor read FColor write SetColor default clWindow;
    property FixSize : Integer read FFixSize write SetFixSize;
    property Num : Integer read FNum write SetNum default 5;
    property Picture : TPicture read FPicture write SetPicture;
    property ShowNumber : Boolean read FShowNumber write SetShowNumber default False;
    property Sound : Boolean read FSound write SetSound default True;
    property OnPaint: TPaintEvent read FOnPaint write FOnPaint;
    property OnKeyDown;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnBlockMove : TBlockMoveEvent read FOnBlockMove write FOnBlockMove;
    property OnRandomizeBlock : TRandomizeBlockEvent read FOnRandomizeBlock write FOnRandomizeBlock;
    property OnSuccess: TSuccessEvent read FOnSuccess write FOnSuccess;
  end;

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('Sebi Games', [TSebiPuzzle]);
end;

{$R sebipuzzle.res}

constructor TSebiPuzzle.Create( AOwner: TComponent );
begin
  inherited Create( AOwner );
  Height := 105;
  Width := 105;

  FAnimation := True;
  FColor := clWindow;
  FFixSize := 300;
  FShowNumber := False;
  FNum := 5;
  FImageNum := 25;
  FShowNumber := False;
  FRandomized := False;
  FSound := True;
  FGameState := gsReady;
  FOrgCursor := Screen.Cursor;
  FPicture := TPicture.Create;
  FPicture.OnChange := PictureChanged;

  FImageList := TList.Create;
  FNumberedList := TList.Create;
  FSourceBitmap := TBitmap.Create;
  FBufBitmap := TBitmap.Create;
  FBufBitmap.Height := 105;
  FBufBitmap.Width := 105;
  FAnimateBitmap := TBitmap.Create;
end;

destructor TSebiPuzzle.Destroy;
begin
  inherited;
  FreeObject;
  FSourceBitmap.Free;
  FBufBitmap.Free;
  FAnimateBitmap.Free;
  FPicture.Free;
end;

procedure TSebiPuzzle.FreeObject;
var
  ACount, i : Integer;
begin
  ACount := FImageList.Count;
  if ACount > 0 then
  begin
    for i := ACount - 1 downto 0 do
      TBitmap( FImageList.Items[ i ] ).Free;
    FImageList.Clear;
  end;
  ACount := FNumberedList.Count;
  if ACount > 0 then
  begin
    for i := ACount - 1 downto 0 do
      TBitmap( FNumberedList.Items[ i ] ).Free;
    FNumberedList.Clear;
  end;
end;

function TSebiPuzzle.CanMoveDown(Blcok: TPoint): Boolean;
var
  t : Integer;
begin
  t := Round( Sqrt( FImageNum ) ) - 1;
  if ( Blcok.y = t ) or ( FMapInfo[ Blcok.x, Blcok.y + 1 ] >= 0 ) then Result := False
  else Result := True;
end;

function TSebiPuzzle.CanMoveLeft(Blcok: TPoint): Boolean;
begin
  if ( Blcok.x = 0 ) or ( FMapInfo[ Blcok.x -1 , Blcok.y ] >= 0 ) then Result := False
  else Result := True;
end;

function TSebiPuzzle.CanMoveRight(Blcok: TPoint): Boolean;
var
  t : Integer;
begin
  t := Round( Sqrt( FImageNum ) ) - 1;
  if ( Blcok.x = t ) or ( FMapInfo[ Blcok.x + 1, Blcok.y ] >= 0 ) then Result := False
  else Result := True;
end;

function TSebiPuzzle.CanMoveUp(Blcok: TPoint): Boolean;
begin
  if ( Blcok.y = 0 ) or ( FMapInfo[ Blcok.x , Blcok.y - 1 ] >= 0 ) then Result := False
  else Result := True;
end;

function TSebiPuzzle.CheckBlock(X, Y: Integer): Integer;
var
  i : Integer;
begin
  Result := -1;
  for i := 0 to 99 do
    if PtInRect( FRectInfo[ i ], Point( X, Y) ) then
    begin
      Result := i;
      Break;
    end;
end;

procedure TSebiPuzzle.DevideImage;
var
  i : Integer;
  Bmp, NBmp : TBitmap;
  R, SR : TRect;
  ALeft, ATop, Line : Integer;
begin
  Line := 0;
  for i := 0 to FImageNum - 1 do
  begin
    Bmp := TBitmap.Create;
    Bmp.Transparent := False;
    Bmp.Width := FSourceBitmap.Width div FNum;
    Bmp.Height := FSourceBitmap.Height div FNum;
    NBmp := TBitmap.Create;
    NBmp.Transparent := False;
    NBmp.Width := Bmp.Width;
    NBmp.Height := Bmp.Height;

    FBlockWidth := Bmp.Width;
    FBlockHeight := Bmp.Height;

    ATop := Line * FBlockHeight;
    ALeft := ( i mod FNum ) * FBlockWidth;
    if i = ( FImageNum -1 ) then
      FMapInfo[ i  mod FNum, Line ] := -1
    else
      FMapInfo[ i  mod FNum, Line ] := i;
    if ( ( i + 1 ) mod FNum = 0 ) then Inc( Line );

    R := Rect( ALeft, ATop, ALeft + FBlockWidth, ATop + FBlockHeight );
    FRectInfo[ i ] := R;
    SR := Rect( 0, 0, FBlockWidth, FBlockHeight );
    Bmp.Canvas.CopyRect( SR, FSourceBitmap.Canvas, R );
    Bmp.Canvas.Brush.Style := bsClear;
    Bmp.Canvas.Pen.Width := 1;
    Bmp.Canvas.Rectangle( SR );
    FImageList.Add( Bmp );
    NBmp.Assign( Bmp );
    DrawNumberRect( NBmp.Canvas, i );
    FNumberedList.Add( NBmp );
  end;
end;

procedure TSebiPuzzle.DrawDevidedImage;
var
  i : Integer;
  ALeft, ATop : Integer;
  AWidth, AHeight : Integer;
begin
  FBufBitmap.Canvas.Brush.Style := bsSolid;
  FBufBitmap.Canvas.Brush.Color := FColor;
  FBufBitmap.Canvas.Rectangle( 0, 0, FBufBitmap.Width, FBufBitmap.Height );
  for i := 0 to FImageNum - 2 do
  begin
    ALeft := FRectInfo[ i ].Left;
    ATop  := FRectInfo[ i ].Top;
    if FShowNumber then
      FBufBitmap.Canvas.Draw( ALeft, ATop, FNumberedList[ i ] )
    else
      FBufBitmap.Canvas.Draw( ALeft, ATop, FImageList[ i ] );
  end;
  AWidth := FNum * FBlockWidth;
  AHeight := FNum * FBlockHeight;
  Draw_RectLine( FBufBitmap.Canvas, Rect( 0, 0, AWidth - 1, AHeight - 1 ) );
  Canvas.Draw( 0, 0, FBufBitmap );
end;

procedure TSebiPuzzle.Draw_RectLine(ACanvas: TCanvas; ARect: TRect);
begin
  with ACanvas do
  begin
    Pen.Style := psSolid;
    Pen.Width := 1;
    MoveTo( ARect.Left, ARect.Top );
    LineTo( ARect.Right, ARect.Top );
    LineTo( ARect.Right, ARect.Bottom );
    LineTo( ARect.Left, ARect.Bottom );
    LineTo( ARect.Left, ARect.Top );
  end;
end;

procedure TSebiPuzzle.GetMapNumber(BlockNum: Integer; var X, Y: Integer);
var
  v : Integer;
begin
  v := Round( Sqrt( FImageNum ) );
  X := BlockNum mod v;
  Y := BlockNum div v;
end;

function TSebiPuzzle.CanMoveBlock(Blcok: TPoint): Integer;
begin
  if CanMoveUp( Blcok ) then
  begin
    FToBlock.x := FFromBlock.x;
    FToBlock.y := FFromBlock.y -1;
    Result := 1;
  end
  else if CanMoveDown( Blcok ) then
  begin
    FToBlock.x := FFromBlock.x;
    FToBlock.y := FFromBlock.y +1;
    Result := 2;
  end
  else if CanMoveLeft( Blcok ) then
  begin
    FToBlock.x := FFromBlock.x -1;
    FToBlock.y := FFromBlock.y;
    Result := 3;
  end
  else if CanMoveRight( Blcok ) then
  begin
    FToBlock.x := FFromBlock.x +1;
    FToBlock.y := FFromBlock.y;
    Result := 4;
  end
  else
    Result := -1;
end;

procedure TSebiPuzzle.ExchangeBlockInfo(Block: TPoint);
var
  tmp : Integer;
begin
  case CanMoveBlock( Block ) of
  1 : begin
        tmp := FMapInfo[ Block.x, Block.y - 1 ];
        FMapInfo[ Block.x, Block.y - 1 ] := FMapInfo[ Block.x, Block.y ];
        FMapInfo[ Block.x, Block.y ] := tmp;
      end;
  2 : begin
        tmp := FMapInfo[ Block.x, Block.y + 1 ];
        FMapInfo[ Block.x, Block.y + 1 ] := FMapInfo[ Block.x, Block.y ];
        FMapInfo[ Block.x, Block.y ] := tmp;
      end;
  3 : begin
        tmp := FMapInfo[ Block.x - 1, Block.y ];
        FMapInfo[ Block.x - 1, Block.y ] := FMapInfo[ Block.x, Block.y ];
        FMapInfo[ Block.x, Block.y ] := tmp;
      end;
  4 : begin
        tmp := FMapInfo[ Block.x + 1, Block.y ];
        FMapInfo[ Block.x + 1, Block.y ] := FMapInfo[ Block.x, Block.y ];
        FMapInfo[ Block.x, Block.y ] := tmp;
      end;
  end;
end;

procedure TSebiPuzzle.RedrawImage;
var
  i, j, k,  tmp : Integer;
begin
  FBufBitmap.Canvas.Brush.Style := bsSolid;
  FBufBitmap.Canvas.Brush.Color := FColor;
  FBufBitmap.Canvas.Rectangle( 0, 0, FBufBitmap.Width, FBufBitmap.Height );
  if ( FPicture.Graphic <> nil ) then
  begin
    tmp := Round( Sqrt( FImageNum ) );
    for i := 0 to tmp - 1 do
      for j := 0 to tmp -1 do
      begin
        k := FMapInfo[ i, j ];
        if k < 0 then continue;
        if FShowNumber then
          FBufBitmap.Canvas.Draw( FRectInfo[ i + j*tmp ].Left, FRectInfo[ i + j*tmp ].Top, FNumberedList[ k ] )
        else
          FBufBitmap.Canvas.Draw( FRectInfo[ i + j*tmp ].Left, FRectInfo[ i + j*tmp ].Top, FImageList[ k ] );
      end;
  end;
  Canvas.Draw( 0, 0, FBufBitmap );
end;

procedure TSebiPuzzle.DrawAnimation( FromBlock, ToBlock : TPoint );
procedure DrawBlock( X, Y, Index : Integer );
  begin
    if ( FromBlock.y = ToBlock.y ) then
    begin
      FAnimateBitmap.Width := FBlockWidth * 2;
      FAnimateBitmap.Height := FBlockHeight;
      FAnimateBitmap.Canvas.Brush.Style := bsSolid;
      FAnimateBitmap.Canvas.Brush.Color := FColor;
      FAnimateBitmap.Canvas.Rectangle( Rect( 0, 0, FAnimateBitmap.Width, FAnimateBitmap.Height ) );

      if ( FromBlock.x < ToBlock.x ) then
      begin
        if FShowNumber then
          FAnimateBitmap.Canvas.Draw( X, Y, FNumberedList[ Index ] )
        else
          FAnimateBitmap.Canvas.Draw( X, Y, FImageList[ Index ] );
        Canvas.Draw( FromBlock.x * FBlockWidth, ToBlock.y * FBlockHeight, FAnimateBitmap );
      end
      else
      begin
        if FShowNumber then
          FAnimateBitmap.Canvas.Draw( X + FBlockWidth, Y, FNumberedList[ Index ] )
        else
          FAnimateBitmap.Canvas.Draw( X + FBlockWidth, Y, FImageList[ Index ] );
        Canvas.Draw( ToBlock.x * FBlockWidth, ToBlock.y * FBlockHeight, FAnimateBitmap );
      end;
    end
    else
    begin
      FAnimateBitmap.Width := FBlockWidth;
      FAnimateBitmap.Height := FBlockHeight * 2;
      FAnimateBitmap.Canvas.Brush.Style := bsSolid;
      FAnimateBitmap.Canvas.Brush.Color := FColor;
      FAnimateBitmap.Canvas.Rectangle( Rect( 0, 0, FAnimateBitmap.Width, FAnimateBitmap.Height ) );

      if ( FromBlock.y < ToBlock.y ) then
      begin
        if FShowNumber then
          FAnimateBitmap.Canvas.Draw( X, Y, FNumberedList[ Index ] )
        else
          FAnimateBitmap.Canvas.Draw( X, Y, FImageList[ Index ] );
        Canvas.Draw( FromBlock.X * FBlockWidth, FromBlock.y * FBlockHeight, FAnimateBitmap );
      end
      else
      begin
        if FShowNumber then
          FAnimateBitmap.Canvas.Draw( X, Y + FBlockHeight, FNumberedList[ Index ] )
        else
          FAnimateBitmap.Canvas.Draw( X, Y + FBlockHeight, FImageList[ Index ] );
        Canvas.Draw( ToBlock.X * FBlockWidth, ToBlock.y * FBlockHeight, FAnimateBitmap );
      end;
    end;
  end;
var
  i, v : Integer;
begin
  v := FMapInfo[ FromBlock.x, FromBlock.y ];
  if ( FromBlock.y = ToBlock.y ) and ( FromBlock.x < ToBlock.x ) then
    for i := 1 to FBlockWidth do
      DrawBlock( i , 0, v )
  else if ( FromBlock.y = ToBlock.y ) and ( FromBlock.x > ToBlock.x ) then
    for i := 1 to FBlockWidth do
      DrawBlock( - i, 0, v )
  else if ( FromBlock.x = ToBlock.x ) and ( FromBlock.y < ToBlock.y ) then
    for i := 1 to FBlockHeight do
      DrawBlock( 0, i , v )
  else if ( FromBlock.x = ToBlock.x ) and ( FromBlock.y > ToBlock.y ) then
    for i := 1 to FBlockHeight do
      DrawBlock( 0, -i , v );
  Play_Sound( 0 );
  if Assigned( FOnBlockMove ) then FOnBlockMove( Self );
end;

procedure TSebiPuzzle.Move(X, Y: Integer);
var
  i : Integer;
begin
  i := CheckBlock( x, y );
  GetMapNumber( i, FFromBlock.x , FFromBlock.y );
  if ( FMapInfo[ FFromBlock.x, FFromBlock.y ] = -1 ) then Exit;

  if CanMoveBlock( FFromBlock ) > 0 then
  begin
    if FAnimation then
    begin
      DrawAnimation( FFromBlock, FToBlock );
      ExchangeBlockInfo( FFromBlock );
    end
    else
    begin
      ExchangeBlockInfo( FFromBlock );
      RedrawImage;
    end;
    Check_Success;
  end;
end;

procedure TSebiPuzzle.SetCursor(X, Y: Integer);
var
  i : Integer;
  CurBlock : TPoint;
begin
  i := CheckBlock( X, Y );
  GetMapNumber( i, CurBlock.x , CurBlock.y );
  if CanMoveBlock( CurBlock ) > 0 then
    Screen.Cursor := crHandPoint
  else
    Screen.Cursor := FOrgCursor;
end;

procedure TSebiPuzzle.Play_Sound(Asound: Integer);
begin
  if FSound then
  case ASound of
  0 : sndPlaySound( 'move', SND_RESOURCE or SND_ASYNC );
  1 : sndPlaySound( 'move2', SND_RESOURCE or SND_ASYNC );
  2 : sndPlaySound( 'random', SND_RESOURCE or SND_ASYNC );
  3 : sndPlaySound( 'success', SND_RESOURCE or SND_ASYNC );
  4 : sndPlaySound( 'yawn', SND_RESOURCE or SND_ASYNC );
  5 : sndPlaySound( 'ending', SND_RESOURCE or SND_ASYNC );
  end;
end;

procedure TSebiPuzzle.Check_Success;
var
  i, j, k,  tmp : Integer;
begin
  if not FRandomized then Exit;
  tmp := Round( Sqrt( FImageNum ) );
  for i := 0 to tmp - 1 do
    for j := 0 to tmp -1 do
    begin
      k := FMapInfo[ i, j ];
      if ( i + j * tmp ) = FImageNum - 1 then Break;
      if k = ( i + j*tmp ) then continue
      else
      begin
        Exit;
      end;
    end;
   FRandomized := False;
   Play_Sound( 3 );
   Draw_ZoomAnimation;
   if Assigned( FOnSuccess ) then FOnSuccess( Self );
end;

procedure TSebiPuzzle.RandomizeBlock;
var
  OldCursor : TCursor;
  Move, MoveDir : Integer;
  i, j : Integer;
  nSound : Boolean;
begin
  OldCursor := Screen.Cursor;
  Screen.Cursor := crHourGlass;
  Play_Sound( 2 );
  nSound := FSound;
  FSound := False;
  Randomize;
  for j := 0 to Sqr( FImageNum ) do
    for i := 0 to FImageNum -1 do
    begin
      GetMapNumber( i, FFromBlock.x , FFromBlock.y );
      MoveDir := CanMoveBlock( FFromBlock );
      if MoveDir > 0 then
      begin
        Move := Random( 4 );
        if Move > 2 then
        begin
//         섞을 때 애니매이션 효과(루프를 사용하여 시스템에 따라 속도가 다름)
//          DrawAnimation( FFromBlock, FToBlock );
          ExchangeBlockInfo( FFromBlock );
          Break;
        end;
      end;
    end;
  RedrawImage;
  FSound := nSound;
  Screen.Cursor := OldCursor;
  FStartTime := TimeToStr( Now );
  FRandomized := True;
  FGameState := gsPlaying;
  if Assigned( FOnRandomizeBlock ) then FOnRandomizeBlock( Self );
end;

procedure TSebiPuzzle.DrawNumberRect(ACanvas: TCanvas; Num: Integer);
var
  R : TRect;
begin
  R := Rect( 0, 0, 15, 15 );
  with ACanvas do
  begin
    Brush.Style := bsClear;
    Brush.Color := clInfoBk;
    Pen.Style := psSolid;
    Pen.Color := clBlack;
    Rectangle( R );
    TextOut( 1, 1, IntToStr( Num + 1 ) );
  end;
end;

procedure TSebiPuzzle.MoveBlock( Key : Word );
var
  i, MoveBlock : Integer;
  CurBlock : TPoint;
begin
  MoveBlock := -1;
  case Key of
    VK_UP    : begin
                 for i := 0 to FImageNum -1 do
                 begin
                   GetMapNumber( i, CurBlock.x , CurBlock.y );
                   if CanMoveUp( CurBlock ) then
                      MoveBlock := i;
                 end;
               end;
    VK_DOWN  : begin
                 for i := 0 to FImageNum -1 do
                 begin
                   GetMapNumber( i, CurBlock.x , CurBlock.y );
                   if CanMoveDown( CurBlock ) then
                      MoveBlock := i;
                 end;
               end;
    VK_LEFT  : begin
                 for i := 0 to FImageNum -1 do
                 begin
                   GetMapNumber( i, CurBlock.x , CurBlock.y );
                   if CanMoveLeft( CurBlock ) then
                      MoveBlock := i;
                 end;
               end;
    VK_RIGHT : begin
                 for i := 0 to FImageNum -1 do
                 begin
                   GetMapNumber( i, CurBlock.x , CurBlock.y );
                   if CanMoveRight( CurBlock ) then
                      MoveBlock := i;
                 end;
               end;
    else MoveBlock := -1;
  end;

  if MoveBlock >= 0 then
  begin
    GetMapNumber( MoveBlock, FFromBlock.x , FFromBlock.y );
    if FAnimation then
    begin
      CanMoveBlock( FFromBlock );
      DrawAnimation( FFromBlock, FToBlock );
      ExchangeBlockInfo( FFromBlock );
    end
    else
    begin
      CanMoveBlock( FFromBlock );
      ExchangeBlockInfo( FFromBlock );
      RedrawImage;
    end;
  end;
  Check_Success;
end;

procedure TSebiPuzzle.KeyDown(var Key: Word; Shift: TShiftState);
begin
  if FGameState = gsPlaying then
    case Key of
    VK_UP : MoveBlock( VK_UP );
    VK_DOWN : MoveBlock( VK_DOWN );
    VK_LEFT : MoveBlock( VK_LEFT );
    VK_RIGHT : MoveBlock( VK_RIGHT );
    end;
  inherited;
end;

procedure TSebiPuzzle.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  SetFocus;
  if ( Button = mbLeft ) and ( FGameState = gsPlaying ) then
    Move( X, Y );
  inherited;
end;

procedure TSebiPuzzle.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  if ( FGameState = gsPlaying ) then SetCursor( X, Y );
  inherited;
end;

procedure TSebiPuzzle.SetNum(Value: Integer);
begin
  if ( FNum <> Value ) then
  begin
    if ( Value < 2 ) then FNum := 2
    else if ( Value > 10 ) then FNum := 10
    else FNum := Value;
    FImageNum := Sqr( FNum );
    DrawNewPicture;
  end;
end;

procedure TSebiPuzzle.SetPicture(Value: TPicture);
begin
  FPicture.Assign(Value);
  FRandomized := False;
end;

procedure TSebiPuzzle.PictureChanged(Sender: TObject);
begin
  if ( FPicture.Graphic <> nil ) then
  begin
    FGameState := gsReady;
    DrawScaledImageSize;
    FBufBitmap.Width     := FSourceBitmap.Width;
    FBufBitmap.Height    := FSourceBitmap.Height;
    SetSize;

    DrawNewPicture;
  end;
end;

procedure TSebiPuzzle.SetShowNumber(const Value: Boolean);
begin
  if ( FShowNumber <> Value ) then
  begin
    FShowNumber := Value;
    RedrawImage;
  end;
end;

procedure TSebiPuzzle.DrawNewPicture;
begin
  FreeObject;
  DevideImage;
  DrawDevidedImage;
end;

procedure TSebiPuzzle.WMPaint(var Message: TWMPaint);
var
  APaint : Boolean;
begin
  inherited;
  APaint := True;
  if Assigned( FOnPaint ) then FOnPaint( Self, APaint );
  case FGameState of
  gsReady, gsPlaying : RedrawImage;
  gsOver : Draw_OrgImage;
  end;
end;

procedure TSebiPuzzle.SetSound(Value: Boolean);
begin
  if ( FSound <> Value ) then
    FSound := Value;
end;

function TSebiPuzzle.GetStartTime: String;
begin
  Result := FStartTime;
end;

procedure TSebiPuzzle.SetColor(const Value: TColor);
begin
  if ( FColor <> Value ) then
  begin
    FColor := Value;
    RedrawImage;
  end;
end;

procedure TSebiPuzzle.SetSize;
var
  BlockWidth, BlockHeight : Integer;
begin
  BlockWidth := FSourceBitmap.Width div FNum;
  BlockHeight := FSourceBitmap.Height div FNum;
  Width := BlockWidth * FNum;
  Height := BlockHeight * FNum;
end;

procedure TSebiPuzzle.CMMouseLeave(var Message: TMessage);
begin
  Screen.Cursor := FOrgCursor;
end;

procedure TSebiPuzzle.WMGetDlgCode(var Message: TWMGetDlgCode);
begin
  Message.Result := DLGC_WANTARROWS;
end;

procedure TSebiPuzzle.Draw_ZoomAnimation;
var
  i : Integer;
  Bmp, SrcBmp : TBitmap;
  R : TRect;
begin
  Bmp := TBitmap.Create;
  SrcBmp := TBitmap.Create;
  try
    Bmp.Width := FSourceBitmap.Width;
    Bmp.Height := FSourceBitmap.Height;
    SrcBmp.Width := Bmp.Width;
    SrcBmp.Height := Bmp.Height;
    SrcBmp.Canvas.StretchDraw( Rect( 0, 0, SrcBmp.Width, SrcBmp.Height ), FPicture.Graphic );

    for i := ( Bmp.Width div 2 ) downto 0 do
    begin
      R := Rect( i, i, Bmp.Width-i, Bmp.Height-i );
      Bmp.Canvas.FillRect( Bmp.Canvas.ClipRect );
      Bmp.Canvas.CopyRect( R, SrcBmp.Canvas, R );
      Draw_RectLine( Bmp.Canvas, Rect( 0, 0, Width-1, Height-1 ) );
      Canvas.Draw( 0, 0, Bmp );
    end;
    FGameState := gsOver;
    Screen.Cursor := crDefault;
  finally
    Bmp.Free;
    SrcBmp.Free;
  end;
end;

procedure TSebiPuzzle.DrawScaledImageSize;
begin
  if FPicture.Graphic = nil then Exit;

  if FPicture.Graphic.Width > FPicture.Graphic.Height then
  begin
    FSourceBitmap.Width := FFixSize;
    FSourceBitmap.Height := Round( FPicture.Graphic.Height * ( FFixSize / FPicture.Graphic.Width ) );
  end
  else
  begin
    FSourceBitmap.Width := Round( FPicture.Graphic.Width * ( FFixSize / FPicture.Graphic.Height ) );
    FSourceBitmap.Height := FFixSize;
  end;

  FSourceBitmap.Canvas.StretchDraw( Rect( 0, 0, FSourceBitmap.Width, FSourceBitmap.Height ),
                                    FPicture.Graphic );
end;

procedure TSebiPuzzle.SetFixSize(Value: Integer);
begin
  FFixSize := Value;
  PictureChanged( Self );
end;

procedure TSebiPuzzle.Draw_OrgImage;
var
  Bmp : TBitmap;
  R : TRect;
begin
  Bmp := TBitmap.Create;
  try
    Bmp.Width := Width;
    Bmp.Height := Height;
    with Bmp.Canvas do
    begin
      R := Rect( 0, 0, Width-1, Height-1 );
      StretchDraw( R, FSourceBitmap );
    end;
    Draw_RectLine( Bmp.Canvas, R );
    Canvas.Draw( 0, 0, Bmp );
  finally
    Bmp.Free;
  end;
end;


end.
