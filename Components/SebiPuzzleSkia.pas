unit SebiPuzzleSkia;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  System.Types, System.UITypes, System.Math, Vcl.Graphics, Vcl.Controls,
  Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.Skia, System.Skia, mmSystem;

const
  MAX_SIZE = 9;

type
  TGameState = (gsReady, gsPlaying, gsOver);
  TFitStyle = (fsGaro, fsSero);
  TPaintEvent = procedure(Sender: TObject; var DefPaint: Boolean) of object;
  TBlockMoveEvent = procedure(Sender: TObject) of object;
  TRandomizeBlockEvent = procedure(Sender: TObject) of object;
  TSuccessEvent = procedure(Sender: TObject) of object;

  TSebiPuzzleSkia = class(TSkCustomWinControl)
  private
    FAnimation: Boolean;
    FColor: TColor;
    FNum: Integer;
    FPicture: TPicture;
    FSound: Boolean;
    FStartTime: string;
    FRandomized: Boolean;
    FOnBlockMove: TBlockMoveEvent;
    FOnRandomizeBlock: TRandomizeBlockEvent;
    FOnSuccess: TSuccessEvent;
    FOnPaint: TPaintEvent;
    FSourceImage: ISkImage;
    FZoomImage: ISkImage;
    FTileImages: TArray<ISkImage>;
    FMapInfo: array[0..MAX_SIZE, 0..MAX_SIZE] of Integer;
    FRectInfo: array[0..99] of TRect;
    FFromBlock: TPoint;
    FToBlock: TPoint;
    FShowNumber: Boolean;
    FImageNum: Integer;
    FBlockWidth: Integer;
    FBlockHeight: Integer;
    FSourceWidth: Integer;
    FSourceHeight: Integer;
    FOrgCursor: TCursor;
    FFixSize: Integer;
    FGameState: TGameState;
    FAnimationTimer: TTimer;
    FAnimating: Boolean;
    FZoomAnimating: Boolean;
    FAnimationFrom: TPoint;
    FAnimationTo: TPoint;
    FAnimationOffset: TPointF;
    FAnimationFrame: Integer;
    FAnimationFrameCount: Integer;
    procedure FreeObject;
    procedure PictureChanged(Sender: TObject);
    procedure SetSize;
    function CanMoveBlock(Block: TPoint): Integer;
    function CanMoveUp(Block: TPoint): Boolean;
    function CanMoveDown(Block: TPoint): Boolean;
    function CanMoveLeft(Block: TPoint): Boolean;
    function CanMoveRight(Block: TPoint): Boolean;
    function CheckBlock(X, Y: Integer): Integer;
    procedure MoveBlock(Key: Word);
    procedure DrawOrgImage(const ACanvas: ISkCanvas);
    procedure DrawScaledImageSize;
    procedure DevideImage;
    procedure DrawRectLine(const ACanvas: ISkCanvas; const ARect: TRectF);
    procedure ExchangeBlockInfo(Block: TPoint);
    procedure RedrawImage;
    procedure GetMapNumber(BlockNum: Integer; var X, Y: Integer);
    procedure PlaySound(ASound: Integer);
    procedure CheckSuccess;
    procedure DrawAnimation(FromBlock, ToBlock: TPoint);
    procedure AnimationTimer(Sender: TObject);
    procedure CompleteAnimation;
    procedure InvalidateAnimationArea;
    procedure DrawTile(const ACanvas: ISkCanvas; const ADest: TRectF; Num: Integer);
    procedure DrawNumberRect(const ACanvas: ISkCanvas; Num: Integer);
    procedure DrawBoard(const ACanvas: ISkCanvas);
    procedure SetNum(Value: Integer);
    procedure SetPicture(Value: TPicture);
    procedure SetShowNumber(const Value: Boolean);
    procedure DrawNewPicture;
    procedure SetSound(Value: Boolean);
    procedure Move(X, Y: Integer);
    procedure SetPuzzleCursor(X, Y: Integer);
    function GetStartTime: string;
    procedure SetColor(const Value: TColor);
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMGetDlgCode(var Message: TWMGetDlgCode); message WM_GETDLGCODE;
    procedure DrawZoomAnimation;
    procedure SetFixSize(Value: Integer);
  strict protected
    procedure Draw(const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single); override;
  protected
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure RandomizeBlock;
    property StartTime: string read GetStartTime;
    property Canvas;
  published
    property PopupMenu;
    property Animation: Boolean read FAnimation write FAnimation default True;
    property Color: TColor read FColor write SetColor default clWindow;
    property FixSize: Integer read FFixSize write SetFixSize;
    property Num: Integer read FNum write SetNum default 5;
    property Picture: TPicture read FPicture write SetPicture;
    property ShowNumber: Boolean read FShowNumber write SetShowNumber default False;
    property Sound: Boolean read FSound write SetSound default True;
    property OnPaint: TPaintEvent read FOnPaint write FOnPaint;
    property OnKeyDown;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnBlockMove: TBlockMoveEvent read FOnBlockMove write FOnBlockMove;
    property OnRandomizeBlock: TRandomizeBlockEvent read FOnRandomizeBlock write FOnRandomizeBlock;
    property OnSuccess: TSuccessEvent read FOnSuccess write FOnSuccess;
  end;

  TSebiPuzzle = class(TSebiPuzzleSkia);

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('Sebi Games', [TSebiPuzzleSkia]);
end;

{$R sebipuzzle.res}

function ColorToSkiaColor(AColor: TColor): TAlphaColor;
var
  LRGB: Cardinal;
begin
  LRGB := Cardinal(ColorToRGB(AColor));
  Result := TAlphaColor(Cardinal($FF000000) or ((LRGB and $0000FF) shl 16) or
    (LRGB and $00FF00) or ((LRGB and $FF0000) shr 16));
end;

function PictureToSkImage(APicture: TPicture): ISkImage;
var
  LStream: TMemoryStream;
  LBitmap: TBitmap;
begin
  Result := nil;
  if (APicture = nil) or (APicture.Graphic = nil) or APicture.Graphic.Empty then
    Exit;

  LStream := TMemoryStream.Create;
  try
    APicture.Graphic.SaveToStream(LStream);
    LStream.Position := 0;
    Result := TSkImage.MakeFromEncodedStream(LStream);
  finally
    LStream.Free;
  end;

  if Result <> nil then
    Exit;

  LBitmap := TBitmap.Create;
  try
    LBitmap.PixelFormat := pf32bit;
    LBitmap.Width := APicture.Graphic.Width;
    LBitmap.Height := APicture.Graphic.Height;
    LBitmap.Canvas.Brush.Color := clWhite;
    LBitmap.Canvas.FillRect(Rect(0, 0, LBitmap.Width, LBitmap.Height));
    LBitmap.Canvas.Draw(0, 0, APicture.Graphic);
    Result := LBitmap.ToSkImage;
  finally
    LBitmap.Free;
  end;
end;

constructor TSebiPuzzleSkia.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Height := 105;
  Width := 105;
  TabStop := True;

  FAnimation := True;
  FColor := clWindow;
  FFixSize := 300;
  FShowNumber := False;
  FNum := 5;
  FImageNum := 25;
  FRandomized := False;
  FSound := True;
  FGameState := gsReady;
  FOrgCursor := Screen.Cursor;
  FPicture := TPicture.Create;
  FPicture.OnChange := PictureChanged;
  DoubleBuffered := True;
  AllowDrawParentInBackground := False;
  DrawCacheKind := TSkDrawCacheKind.Never;
  BackgroundColor := ColorToSkiaColor(FColor);

  FAnimationTimer := TTimer.Create(Self);
  FAnimationTimer.Enabled := False;
  FAnimationTimer.Interval := 15;
  FAnimationTimer.OnTimer := AnimationTimer;
end;

destructor TSebiPuzzleSkia.Destroy;
begin
  FAnimationTimer.Enabled := False;
  FreeObject;
  FPicture.Free;
  inherited;
end;

procedure TSebiPuzzleSkia.FreeObject;
begin
  FTileImages := nil;
  FSourceImage := nil;
  FZoomImage := nil;
end;

function TSebiPuzzleSkia.CanMoveDown(Block: TPoint): Boolean;
var
  T: Integer;
begin
  T := Round(Sqrt(FImageNum)) - 1;
  Result := not ((Block.Y = T) or (FMapInfo[Block.X, Block.Y + 1] >= 0));
end;

function TSebiPuzzleSkia.CanMoveLeft(Block: TPoint): Boolean;
begin
  Result := not ((Block.X = 0) or (FMapInfo[Block.X - 1, Block.Y] >= 0));
end;

function TSebiPuzzleSkia.CanMoveRight(Block: TPoint): Boolean;
var
  T: Integer;
begin
  T := Round(Sqrt(FImageNum)) - 1;
  Result := not ((Block.X = T) or (FMapInfo[Block.X + 1, Block.Y] >= 0));
end;

function TSebiPuzzleSkia.CanMoveUp(Block: TPoint): Boolean;
begin
  Result := not ((Block.Y = 0) or (FMapInfo[Block.X, Block.Y - 1] >= 0));
end;

function TSebiPuzzleSkia.CheckBlock(X, Y: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to FImageNum - 1 do
    if PtInRect(FRectInfo[I], Point(X, Y)) then
      Exit(I);
end;

procedure TSebiPuzzleSkia.DevideImage;
var
  I: Integer;
  R: TRect;
  ALeft: Integer;
  ATop: Integer;
  Line: Integer;
begin
  if FSourceImage = nil then
    Exit;

  SetLength(FTileImages, FImageNum);
  FBlockWidth := FSourceWidth div FNum;
  FBlockHeight := FSourceHeight div FNum;
  Line := 0;

  for I := 0 to FImageNum - 1 do
  begin
    ATop := Line * FBlockHeight;
    ALeft := (I mod FNum) * FBlockWidth;
    if I = FImageNum - 1 then
      FMapInfo[I mod FNum, Line] := -1
    else
      FMapInfo[I mod FNum, Line] := I;
    if ((I + 1) mod FNum = 0) then
      Inc(Line);

    R := Rect(ALeft, ATop, ALeft + FBlockWidth, ATop + FBlockHeight);
    FRectInfo[I] := R;
    FTileImages[I] := FSourceImage.MakeSubset(R);
  end;
end;

procedure TSebiPuzzleSkia.DrawRectLine(const ACanvas: ISkCanvas; const ARect: TRectF);
var
  LPaint: ISkPaint;
begin
  LPaint := TSkPaint.Create(TSkPaintStyle.Stroke);
  LPaint.Color := TAlphaColors.Black;
  LPaint.StrokeWidth := 1;
  LPaint.AntiAlias := False;
  ACanvas.DrawRect(ARect, LPaint);
end;

procedure TSebiPuzzleSkia.DrawTile(const ACanvas: ISkCanvas; const ADest: TRectF; Num: Integer);
begin
  if (Num < 0) or (Num >= Length(FTileImages)) or (FTileImages[Num] = nil) then
    Exit;

  ACanvas.DrawImageRect(FTileImages[Num], ADest, TSkSamplingOptions.Medium);
  DrawRectLine(ACanvas, TRectF.Create(ADest.Left, ADest.Top, ADest.Right - 1, ADest.Bottom - 1));
  if FShowNumber then
  begin
    ACanvas.Save;
    try
      ACanvas.Translate(ADest.Left, ADest.Top);
      DrawNumberRect(ACanvas, Num);
    finally
      ACanvas.Restore;
    end;
  end;
end;

procedure TSebiPuzzleSkia.DrawNumberRect(const ACanvas: ISkCanvas; Num: Integer);
var
  LPaint: ISkPaint;
  LFont: ISkFont;
  LText: string;
begin
  LPaint := TSkPaint.Create;
  LPaint.AntiAlias := False;
  LPaint.Color := ColorToSkiaColor(clInfoBk);
  ACanvas.DrawRect(TRectF.Create(0, 0, 15, 15), LPaint);

  DrawRectLine(ACanvas, TRectF.Create(0, 0, 15, 15));

  LText := IntToStr(Num + 1);
  LFont := TSkFont.Create(TSkTypeface.MakeFromName('Segoe UI', TSkFontStyle.Normal), 11);
  LPaint := TSkPaint.Create;
  LPaint.AntiAlias := True;
  LPaint.Color := TAlphaColors.Black;
  ACanvas.DrawSimpleText(LText, 2, 11, LFont, LPaint);
end;

procedure TSebiPuzzleSkia.DrawBoard(const ACanvas: ISkCanvas);
var
  I: Integer;
  J: Integer;
  K: Integer;
  T: Integer;
  LDest: TRectF;
begin
  ACanvas.Clear(ColorToSkiaColor(FColor));
  if FPicture.Graphic = nil then
    Exit;

  T := Round(Sqrt(FImageNum));
  for I := 0 to T - 1 do
    for J := 0 to T - 1 do
    begin
      if FAnimating and (I = FAnimationFrom.X) and (J = FAnimationFrom.Y) then
        Continue;

      K := FMapInfo[I, J];
      if K < 0 then
        Continue;

      LDest := TRectF.Create(FRectInfo[I + J * T].Left, FRectInfo[I + J * T].Top,
        FRectInfo[I + J * T].Right, FRectInfo[I + J * T].Bottom);
      DrawTile(ACanvas, LDest, K);
    end;

  if FAnimating then
  begin
    K := FMapInfo[FAnimationFrom.X, FAnimationFrom.Y];
    LDest := TRectF.Create(FAnimationFrom.X * FBlockWidth + FAnimationOffset.X,
      FAnimationFrom.Y * FBlockHeight + FAnimationOffset.Y,
      (FAnimationFrom.X + 1) * FBlockWidth + FAnimationOffset.X,
      (FAnimationFrom.Y + 1) * FBlockHeight + FAnimationOffset.Y);
    DrawTile(ACanvas, LDest, K);
  end;

  DrawRectLine(ACanvas, TRectF.Create(0, 0, FNum * FBlockWidth - 1, FNum * FBlockHeight - 1));
end;

procedure TSebiPuzzleSkia.GetMapNumber(BlockNum: Integer; var X, Y: Integer);
var
  V: Integer;
begin
  V := Round(Sqrt(FImageNum));
  X := BlockNum mod V;
  Y := BlockNum div V;
end;

function TSebiPuzzleSkia.CanMoveBlock(Block: TPoint): Integer;
begin
  if CanMoveUp(Block) then
  begin
    FToBlock.X := FFromBlock.X;
    FToBlock.Y := FFromBlock.Y - 1;
    Result := 1;
  end
  else if CanMoveDown(Block) then
  begin
    FToBlock.X := FFromBlock.X;
    FToBlock.Y := FFromBlock.Y + 1;
    Result := 2;
  end
  else if CanMoveLeft(Block) then
  begin
    FToBlock.X := FFromBlock.X - 1;
    FToBlock.Y := FFromBlock.Y;
    Result := 3;
  end
  else if CanMoveRight(Block) then
  begin
    FToBlock.X := FFromBlock.X + 1;
    FToBlock.Y := FFromBlock.Y;
    Result := 4;
  end
  else
    Result := -1;
end;

procedure TSebiPuzzleSkia.ExchangeBlockInfo(Block: TPoint);
var
  Tmp: Integer;
begin
  case CanMoveBlock(Block) of
    1:
      begin
        Tmp := FMapInfo[Block.X, Block.Y - 1];
        FMapInfo[Block.X, Block.Y - 1] := FMapInfo[Block.X, Block.Y];
        FMapInfo[Block.X, Block.Y] := Tmp;
      end;
    2:
      begin
        Tmp := FMapInfo[Block.X, Block.Y + 1];
        FMapInfo[Block.X, Block.Y + 1] := FMapInfo[Block.X, Block.Y];
        FMapInfo[Block.X, Block.Y] := Tmp;
      end;
    3:
      begin
        Tmp := FMapInfo[Block.X - 1, Block.Y];
        FMapInfo[Block.X - 1, Block.Y] := FMapInfo[Block.X, Block.Y];
        FMapInfo[Block.X, Block.Y] := Tmp;
      end;
    4:
      begin
        Tmp := FMapInfo[Block.X + 1, Block.Y];
        FMapInfo[Block.X + 1, Block.Y] := FMapInfo[Block.X, Block.Y];
        FMapInfo[Block.X, Block.Y] := Tmp;
      end;
  end;
end;

procedure TSebiPuzzleSkia.RedrawImage;
begin
  Redraw;
end;

procedure TSebiPuzzleSkia.DrawAnimation(FromBlock, ToBlock: TPoint);
begin
  if FAnimating then
    Exit;

  FAnimating := True;
  FAnimationFrom := FromBlock;
  FAnimationTo := ToBlock;
  FAnimationOffset := PointF(0, 0);
  FAnimationFrame := 0;
  FAnimationFrameCount := Max(8, Min(16, Max(FBlockWidth, FBlockHeight) div 10));
  FAnimationTimer.Enabled := True;
  InvalidateAnimationArea;
end;

procedure TSebiPuzzleSkia.AnimationTimer(Sender: TObject);
var
  LProgress: Single;
begin
  if not FAnimating then
  begin
    FAnimationTimer.Enabled := False;
    Exit;
  end;

  Inc(FAnimationFrame);
  LProgress := FAnimationFrame / FAnimationFrameCount;
  if LProgress >= 1 then
  begin
    CompleteAnimation;
    Exit;
  end;

  FAnimationOffset := PointF((FAnimationTo.X - FAnimationFrom.X) * FBlockWidth * LProgress,
    (FAnimationTo.Y - FAnimationFrom.Y) * FBlockHeight * LProgress);
  InvalidateAnimationArea;
end;

procedure TSebiPuzzleSkia.CompleteAnimation;
begin
  FAnimationTimer.Enabled := False;
  ExchangeBlockInfo(FAnimationFrom);
  FAnimating := False;
  FAnimationOffset := PointF(0, 0);
  InvalidateAnimationArea;
  PlaySound(0);
  if Assigned(FOnBlockMove) then
    FOnBlockMove(Self);
  CheckSuccess;
end;

procedure TSebiPuzzleSkia.InvalidateAnimationArea;
var
  LLeft: Integer;
  LTop: Integer;
  LRight: Integer;
  LBottom: Integer;
  R: TRect;
begin
  if not HandleAllocated then
  begin
    Redraw;
    Exit;
  end;

  LLeft := Min(FAnimationFrom.X, FAnimationTo.X) * FBlockWidth;
  LTop := Min(FAnimationFrom.Y, FAnimationTo.Y) * FBlockHeight;
  LRight := (Max(FAnimationFrom.X, FAnimationTo.X) + 1) * FBlockWidth;
  LBottom := (Max(FAnimationFrom.Y, FAnimationTo.Y) + 1) * FBlockHeight;
  R := Rect(LLeft - 2, LTop - 2, LRight + 2, LBottom + 2);
  InvalidateRect(Handle, @R, False);
  UpdateWindow(Handle);
end;

procedure TSebiPuzzleSkia.Move(X, Y: Integer);
var
  I: Integer;
begin
  if FAnimating then
    Exit;

  I := CheckBlock(X, Y);
  if I < 0 then
    Exit;

  GetMapNumber(I, FFromBlock.X, FFromBlock.Y);
  if FMapInfo[FFromBlock.X, FFromBlock.Y] = -1 then
    Exit;

  if CanMoveBlock(FFromBlock) > 0 then
  begin
    if FAnimation then
    begin
      DrawAnimation(FFromBlock, FToBlock);
    end
    else
    begin
      ExchangeBlockInfo(FFromBlock);
      RedrawImage;
      PlaySound(0);
      if Assigned(FOnBlockMove) then
        FOnBlockMove(Self);
      CheckSuccess;
    end;
  end;
end;

procedure TSebiPuzzleSkia.SetPuzzleCursor(X, Y: Integer);
var
  I: Integer;
  CurBlock: TPoint;
begin
  I := CheckBlock(X, Y);
  if I < 0 then
  begin
    Screen.Cursor := FOrgCursor;
    Exit;
  end;

  GetMapNumber(I, CurBlock.X, CurBlock.Y);
  FFromBlock := CurBlock;
  if CanMoveBlock(CurBlock) > 0 then
    Screen.Cursor := crHandPoint
  else
    Screen.Cursor := FOrgCursor;
end;

procedure TSebiPuzzleSkia.PlaySound(ASound: Integer);
begin
  if FSound then
    case ASound of
      0: sndPlaySound('move', SND_RESOURCE or SND_ASYNC);
      1: sndPlaySound('move2', SND_RESOURCE or SND_ASYNC);
      2: sndPlaySound('random', SND_RESOURCE or SND_ASYNC);
      3: sndPlaySound('success', SND_RESOURCE or SND_ASYNC);
      4: sndPlaySound('yawn', SND_RESOURCE or SND_ASYNC);
      5: sndPlaySound('ending', SND_RESOURCE or SND_ASYNC);
    end;
end;

procedure TSebiPuzzleSkia.CheckSuccess;
var
  I: Integer;
  J: Integer;
  K: Integer;
  T: Integer;
begin
  if not FRandomized then
    Exit;

  T := Round(Sqrt(FImageNum));
  for I := 0 to T - 1 do
    for J := 0 to T - 1 do
    begin
      K := FMapInfo[I, J];
      if (I + J * T) = FImageNum - 1 then
        Break;
      if K <> (I + J * T) then
        Exit;
    end;

  FRandomized := False;
  PlaySound(3);
  DrawZoomAnimation;
  if Assigned(FOnSuccess) then
    FOnSuccess(Self);
end;

procedure TSebiPuzzleSkia.RandomizeBlock;
var
  OldCursor: TCursor;
  Move: Integer;
  MoveDir: Integer;
  I: Integer;
  J: Integer;
  NSound: Boolean;
begin
  if FAnimating then
    Exit;

  OldCursor := Screen.Cursor;
  Screen.Cursor := crHourGlass;
  PlaySound(2);
  NSound := FSound;
  FSound := False;
  Randomize;
  try
    for J := 0 to Sqr(FImageNum) do
      for I := 0 to FImageNum - 1 do
      begin
        GetMapNumber(I, FFromBlock.X, FFromBlock.Y);
        MoveDir := CanMoveBlock(FFromBlock);
        if MoveDir > 0 then
        begin
          Move := Random(4);
          if Move > 2 then
          begin
            ExchangeBlockInfo(FFromBlock);
            Break;
          end;
        end;
      end;
  finally
    FSound := NSound;
    Screen.Cursor := OldCursor;
  end;

  RedrawImage;
  FStartTime := TimeToStr(Now);
  FRandomized := True;
  FGameState := gsPlaying;
  if Assigned(FOnRandomizeBlock) then
    FOnRandomizeBlock(Self);
end;

procedure TSebiPuzzleSkia.MoveBlock(Key: Word);
var
  I: Integer;
  MoveBlock: Integer;
  CurBlock: TPoint;
begin
  if FAnimating then
    Exit;

  MoveBlock := -1;
  case Key of
    VK_UP:
      for I := 0 to FImageNum - 1 do
      begin
        GetMapNumber(I, CurBlock.X, CurBlock.Y);
        if CanMoveUp(CurBlock) then
          MoveBlock := I;
      end;
    VK_DOWN:
      for I := 0 to FImageNum - 1 do
      begin
        GetMapNumber(I, CurBlock.X, CurBlock.Y);
        if CanMoveDown(CurBlock) then
          MoveBlock := I;
      end;
    VK_LEFT:
      for I := 0 to FImageNum - 1 do
      begin
        GetMapNumber(I, CurBlock.X, CurBlock.Y);
        if CanMoveLeft(CurBlock) then
          MoveBlock := I;
      end;
    VK_RIGHT:
      for I := 0 to FImageNum - 1 do
      begin
        GetMapNumber(I, CurBlock.X, CurBlock.Y);
        if CanMoveRight(CurBlock) then
          MoveBlock := I;
      end;
  end;

  if MoveBlock >= 0 then
  begin
    GetMapNumber(MoveBlock, FFromBlock.X, FFromBlock.Y);
    CanMoveBlock(FFromBlock);
    if FAnimation then
    begin
      DrawAnimation(FFromBlock, FToBlock);
    end
    else
    begin
      ExchangeBlockInfo(FFromBlock);
      RedrawImage;
      PlaySound(0);
      if Assigned(FOnBlockMove) then
        FOnBlockMove(Self);
      CheckSuccess;
    end;
  end;
end;

procedure TSebiPuzzleSkia.KeyDown(var Key: Word; Shift: TShiftState);
begin
  if (FGameState = gsPlaying) and (not FAnimating) then
    case Key of
      VK_UP, VK_DOWN, VK_LEFT, VK_RIGHT:
        MoveBlock(Key);
    end;
  inherited;
end;

procedure TSebiPuzzleSkia.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  SetFocus;
  if (Button = mbLeft) and (FGameState = gsPlaying) and (not FAnimating) then
    Move(X, Y);
  inherited;
end;

procedure TSebiPuzzleSkia.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  if (FGameState = gsPlaying) and (not FAnimating) then
    SetPuzzleCursor(X, Y);
  inherited;
end;

procedure TSebiPuzzleSkia.SetNum(Value: Integer);
begin
  if FNum <> Value then
  begin
    if Value < 2 then
      FNum := 2
    else if Value > 10 then
      FNum := 10
    else
      FNum := Value;
    FImageNum := Sqr(FNum);
    DrawNewPicture;
  end;
end;

procedure TSebiPuzzleSkia.SetPicture(Value: TPicture);
begin
  FPicture.Assign(Value);
  FRandomized := False;
end;

procedure TSebiPuzzleSkia.PictureChanged(Sender: TObject);
begin
  if FPicture.Graphic <> nil then
  begin
    FGameState := gsReady;
    DrawScaledImageSize;
    SetSize;
    DrawNewPicture;
  end;
end;

procedure TSebiPuzzleSkia.SetShowNumber(const Value: Boolean);
begin
  if FShowNumber <> Value then
  begin
    FShowNumber := Value;
    RedrawImage;
  end;
end;

procedure TSebiPuzzleSkia.DrawNewPicture;
begin
  FAnimationTimer.Enabled := False;
  FAnimating := False;
  FAnimationOffset := PointF(0, 0);
  FreeObject;
  DrawScaledImageSize;
  DevideImage;
  RedrawImage;
end;

procedure TSebiPuzzleSkia.Draw(const ACanvas: ISkCanvas; const ADest: TRectF; const AOpacity: Single);
var
  APaint: Boolean;
begin
  APaint := True;
  if Assigned(FOnPaint) then
    FOnPaint(Self, APaint);

  if not APaint then
    Exit;

  if FZoomAnimating then
  begin
    DrawOrgImage(ACanvas);
    Exit;
  end;

  case FGameState of
    gsReady, gsPlaying:
      DrawBoard(ACanvas);
    gsOver:
      DrawOrgImage(ACanvas);
  end;
end;

procedure TSebiPuzzleSkia.SetSound(Value: Boolean);
begin
  if FSound <> Value then
    FSound := Value;
end;

function TSebiPuzzleSkia.GetStartTime: string;
begin
  Result := FStartTime;
end;

procedure TSebiPuzzleSkia.SetColor(const Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    BackgroundColor := ColorToSkiaColor(FColor);
    RedrawImage;
  end;
end;

procedure TSebiPuzzleSkia.SetSize;
begin
  FBlockWidth := FSourceWidth div FNum;
  FBlockHeight := FSourceHeight div FNum;
  Width := FBlockWidth * FNum;
  Height := FBlockHeight * FNum;
end;

procedure TSebiPuzzleSkia.CMMouseLeave(var Message: TMessage);
begin
  Screen.Cursor := FOrgCursor;
end;

procedure TSebiPuzzleSkia.WMGetDlgCode(var Message: TWMGetDlgCode);
begin
  Message.Result := DLGC_WANTARROWS;
end;

procedure TSebiPuzzleSkia.DrawZoomAnimation;
var
  I: Integer;
  LSurface: ISkSurface;
  R: TRectF;
begin
  if FSourceImage = nil then
    Exit;

  FZoomAnimating := True;
  for I := (Width div 2) downto 0 do
  begin
    LSurface := TSkSurface.MakeRaster(Width, Height);
    LSurface.Canvas.Clear(ColorToSkiaColor(FColor));
    R := TRectF.Create(I, I, Width - I, Height - I);
    LSurface.Canvas.DrawImageRect(FSourceImage, R, TSkSamplingOptions.Medium);
    DrawRectLine(LSurface.Canvas, TRectF.Create(0, 0, Width - 1, Height - 1));
    FZoomImage := LSurface.MakeImageSnapshot;
    Redraw;
  end;

  FZoomAnimating := False;
  FZoomImage := nil;
  FGameState := gsOver;
  Screen.Cursor := crDefault;
  Redraw;
end;

procedure TSebiPuzzleSkia.DrawScaledImageSize;
var
  LRawImage: ISkImage;
  LSurface: ISkSurface;
begin
  if FPicture.Graphic = nil then
    Exit;

  LRawImage := PictureToSkImage(FPicture);
  if LRawImage = nil then
    Exit;

  if FPicture.Graphic.Width > FPicture.Graphic.Height then
  begin
    FSourceWidth := FFixSize;
    FSourceHeight := Round(FPicture.Graphic.Height * (FFixSize / FPicture.Graphic.Width));
  end
  else
  begin
    FSourceWidth := Round(FPicture.Graphic.Width * (FFixSize / FPicture.Graphic.Height));
    FSourceHeight := FFixSize;
  end;

  LSurface := TSkSurface.MakeRaster(FSourceWidth, FSourceHeight);
  LSurface.Canvas.Clear(TAlphaColors.Null);
  LSurface.Canvas.DrawImageRect(LRawImage, TRectF.Create(0, 0, FSourceWidth, FSourceHeight),
    TSkSamplingOptions.High);
  FSourceImage := LSurface.MakeImageSnapshot;
end;

procedure TSebiPuzzleSkia.SetFixSize(Value: Integer);
begin
  if Value < 1 then
    Value := 1;
  FFixSize := Value;
  PictureChanged(Self);
end;

procedure TSebiPuzzleSkia.DrawOrgImage(const ACanvas: ISkCanvas);
begin
  ACanvas.Clear(ColorToSkiaColor(FColor));
  if FZoomAnimating and (FZoomImage <> nil) then
    ACanvas.DrawImageRect(FZoomImage, TRectF.Create(0, 0, Width, Height), TSkSamplingOptions.Medium)
  else if FSourceImage <> nil then
    ACanvas.DrawImageRect(FSourceImage, TRectF.Create(0, 0, Width, Height), TSkSamplingOptions.Medium);
  DrawRectLine(ACanvas, TRectF.Create(0, 0, Width - 1, Height - 1));
end;

end.
