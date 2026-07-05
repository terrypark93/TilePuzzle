{ ...CreateBitmapRgn............                                                 }
{                                                                                }
{ Bitmap의 윤곽선을 추출하여 Region으로 만든다.                                  }
{ 첫번째 픽셀(0,0)을 바탕색으로 처리한다.                                        }
{ Bitmap의 PixelFormat이 pf8Bit, pf16Bit, pf24Bit, pf32Bit만 사용할수 있다       }
{ pfDevice도 안된다.                                                             }
{                                                                                }
{ 양병규 bkyang@inprise.co.kr                                                    }

unit BitmapRgn;

interface

uses
  Winapi.Windows, System.Classes, Vcl.Graphics;

function CreateBitmapRgn( Bitmap: TBitmap ): HRGN;

implementation

{ Windows.pas에는                                        }
{ Buffer: array[0..0] of CHAR;로 되어있으나..            }
{ Region Data는 Char가 아닌 TRect를 기본으로 하므로..    }
{ 사용하기 쉽고 이해하기 쉽도록 TRect로 재 선언 했으며   }
{ 이를 사용하는 ExtCreateRegion역시 재 선언되어야만 했다 }
type
  PRgnData = ^TRgnData;
  TRgnData = record
    rdh: TRgnDataHeader;
    Buffer: array[0..999] of TRect;
    Reserved: array[0..2] of Byte;
  end;

  PByteArray = ^TByteArray;
  TByteArray = array[0..0] of Byte;
  PByte2Array = ^TByte2Array;
  TByte2Array = array[0..0] of Word;
  PByte3Array = ^TByte3Array;
  TByte3Array = array[0..0,0..2] of Byte;
  PByte4Array = ^TByte4Array;
  TByte4Array = array[0..0] of DWord;

function ExtCreateRegion( p1: PXForm; p2: DWORD; const p3: TRgnData ): HRGN; stdcall; external 'gdi32.dll' name 'ExtCreateRegion'; overload;

var
  RgnData: TRgnData;
  ByteArray : PByteArray;
  Byte2Array: PByte2Array absolute ByteArray;
  Byte3Array: PByte3Array absolute ByteArray;
  Byte4Array: PByte4Array absolute ByteArray;

function CreateBitmapRgn( Bitmap: TBitmap ): HRGN;
var
  XForm: TXForm;
  Size, Count, ALeft, X, Y: Integer;
  IsInRect: Boolean;
  First: DWord;
  PixelFormat: TPixelFormat;

function Byte3( Index: Integer ): DWord;
  begin
    Result := Byte3Array[ Index, 0 ] * $FFFF  + Byte3Array[ Index, 1 ] * $FF * Byte3Array[ Index, 2 ];
  end;
function SameFirst( X: Integer ): Boolean;
  begin
    case PixelFormat of
    pf8Bit : Result := First = ByteArray[ X ];
    pf16Bit: Result := First = Byte2Array[ X ];
    pf24Bit: Result := First = Byte3( X );
    pf32Bit: Result := First = Byte4Array[ X ];
    else Result := False;
    end;
  end;
begin
  Count := 0;
  First := 0;
  ALeft := 0;
  PixelFormat := Bitmap.PixelFormat;

  for Y := 0 to Bitmap.Height - 1 do
   begin
     ByteArray := Bitmap.ScanLine[ Y ];

     if Y = 0 then
      case PixelFormat of
      pf8Bit:  First := ByteArray[ 0 ];
      pf16Bit: First := Byte2Array[ 0 ];
      pf24Bit: First := Byte3( 0 );
      pf32Bit: First := Byte4Array[ 0 ];
      end;

     IsInRect := False;

     for X := 0 to Bitmap.Width - 1 do
      begin
        if SameFirst( X ) then
         begin
           if IsInRect then
            begin
              IsInRect := False;
              RgnData.Buffer[ Count ] := Rect( ALeft, Y, X - 1, Y + 1 );
              Inc( Count );
            end;
         end
        else
         begin
           if not IsInRect then
            begin
              IsInRect := True;
              ALeft := X;
              if X = Bitmap.Width - 1 then
               begin
                 RgnData.Buffer[ Count ] := Rect( ALeft, Y, X - 1, Y + 1 );
                 Inc( Count );
               end;
            end;
         end;
      end;
   end;

  RgnData.rdh.dwSize := 32;
  RgnData.rdh.iType := 1;
  RgnData.rdh.nCount := Count;
  RgnData.rdh.nRgnSize := Count * SizeOf( TRect );
  RgnData.rdh.rcBound := Rect( 0, 0, 0, 0 );
  RgnData.Reserved[ 0 ] := 32;

  FillChar( XForm, SizeOf( TXForm ), 0 );
  XForm.eM11 := 1;
  XForm.eM22 := 1;
  
  Size := SizeOf( TRgnDataHeader )+ RgnData.rdh.nRgnSize;
  
  Result := ExtCreateRegion( @XForm, Size, RgnData );
end;

end.
 