unit PluginFilterSerifDrawSyncHighlight;

interface

uses
  System.Types, TextRendererTypes;

procedure PrepareSerifSyncHighlight(var ARequest: TTextRenderRequest; AColor: Cardinal);
procedure CompositeTextUnitPixels(const AUnitImage, ADestinationImage: TTextRenderImage;
  const AEffectX, AEffectY, ABandTop, ABandBottom: Integer; const AClipToBand: Boolean);

function CalculateSerifSyncHighlightIndex(const AUnitCount: Integer;
  const AProgress: Double): Integer;
procedure CalculateSerifSyncHighlightPosition(const AUnitCount: Integer;
  const AProgress: Double; out AIndex: Integer; out ALocalProgress: Double);
function CalculateSerifSyncSmoothFillProgress(const ALocalProgress,
  ASizePercent: Double): Double;
procedure CalculateSerifSyncSmoothWindow(const AIndex: Integer;
  const ALocalProgress, ASizePercent: Double; out AStartPosition,
  AEndPosition: Double);
function CalculateSerifSyncHighlightRectAtIndex(
  const ATextUnitBounds: TArray<TRect>;
  const AIndex: Integer): TRect;

implementation

uses
  System.Math, System.UITypes;

procedure PrepareSerifSyncHighlight(var ARequest: TTextRenderRequest; AColor: Cardinal);
begin
  ARequest.FillColor := AColor;
  // フチの幅とぼかしを維持し、本文と同じグリフ座標で描画する。
  ARequest.Outlines := Copy(ARequest.Outlines);
  for var I := 0 to High(ARequest.Outlines) do
    ARequest.Outlines[I].Color := TAlphaColorRec.Null;
  ARequest.Shadows := nil;
  ARequest.CaptureTextUnits := True;
end;

procedure CompositeTextUnitPixels(const AUnitImage, ADestinationImage: TTextRenderImage;
  const AEffectX, AEffectY, ABandTop, ABandBottom: Integer; const AClipToBand: Boolean);
var
  Column, DestinationX, DestinationY, FirstColumn, LastColumn, Row: Integer;
  Destination, Source: PTextRenderPixel;
begin
  if AUnitImage = nil then Exit;
  DestinationX := AEffectX + AUnitImage.Bounds.Left;
  FirstColumn := Max(0, -DestinationX);
  LastColumn := Min(AUnitImage.Width, ADestinationImage.Width - DestinationX);
  if FirstColumn >= LastColumn then Exit;
  for Row := 0 to AUnitImage.Height - 1 do
  begin
    DestinationY := AEffectY + AUnitImage.Bounds.Top + Row;
    if (DestinationY < 0) or (DestinationY >= ADestinationImage.Height) or
      (AClipToBand and ((DestinationY < ABandTop) or (DestinationY >= ABandBottom))) then
      Continue;
    Source := PTextRenderPixel(PByte(AUnitImage.Data) + NativeInt(Row) * AUnitImage.Stride +
      NativeInt(FirstColumn) * SizeOf(TTextRenderPixel));
    Destination := PTextRenderPixel(PByte(ADestinationImage.Data) +
      NativeInt(DestinationY) * ADestinationImage.Stride +
      NativeInt(DestinationX + FirstColumn) * SizeOf(TTextRenderPixel));
    for Column := FirstColumn to LastColumn - 1 do
    begin
      BlendStraightAlpha(Source^, Destination^);
      Inc(Source);
      Inc(Destination);
    end;
  end;
end;

function CalculateSerifSyncHighlightIndex(const AUnitCount: Integer;
  const AProgress: Double): Integer;
var
  LocalProgress: Double;
begin
  CalculateSerifSyncHighlightPosition(AUnitCount, AProgress, Result,
    LocalProgress);
end;

procedure CalculateSerifSyncHighlightPosition(const AUnitCount: Integer;
  const AProgress: Double; out AIndex: Integer; out ALocalProgress: Double);
var
  Position: Double;
  Progress: Double;
begin
  AIndex := -1;
  ALocalProgress := 0.0;
  if AUnitCount <= 0 then
    Exit;
  Progress := EnsureRange(AProgress, 0.0, 1.0);
  if Progress >= 1.0 then
  begin
    AIndex := AUnitCount - 1;
    ALocalProgress := 1.0;
    Exit;
  end;
  Position := Progress * AUnitCount;
  AIndex := Min(AUnitCount - 1, Floor(Position));
  ALocalProgress := Frac(Position);
end;

function CalculateSerifSyncSmoothFillProgress(const ALocalProgress,
  ASizePercent: Double): Double;
begin
  Result := EnsureRange(ALocalProgress * Max(0.0, ASizePercent) / 100.0,
    0.0, 1.0);
end;

procedure CalculateSerifSyncSmoothWindow(const AIndex: Integer;
  const ALocalProgress, ASizePercent: Double; out AStartPosition,
  AEndPosition: Double);
var
  CenterPosition: Double;
  HalfWidth: Double;
begin
  CenterPosition := AIndex + EnsureRange(ALocalProgress, 0.0, 1.0) + 0.5;
  HalfWidth := Max(0.01, ASizePercent) / 200.0;
  AStartPosition := CenterPosition - HalfWidth;
  AEndPosition := CenterPosition + HalfWidth;
end;

function CalculateSerifSyncHighlightRectAtIndex(
  const ATextUnitBounds: TArray<TRect>; const AIndex: Integer): TRect;
begin
  if (AIndex < 0) or (AIndex >= Length(ATextUnitBounds)) then
    Exit(TRect.Empty);
  Result := ATextUnitBounds[AIndex];
end;

end.
