unit PluginFilterSerifDrawSettingsTheme;

interface

uses
  System.Classes,
  System.Types,
  Vcl.Controls,
  Vcl.Graphics,
  Vcl.StdCtrls,
  Winapi.Messages,
  FormattingToolbarButtons;

const
  SERIF_DRAW_BACKGROUND_COLOR = TColor($00202020);
  SERIF_DRAW_PANEL_COLOR = TColor($00262626);
  SERIF_DRAW_CONTROL_COLOR = TColor($00303030);
  SERIF_DRAW_TEXT_COLOR = TColor($00E6E6E6);
  SERIF_DRAW_ICON_GLYPH_COLOR = TColor($00F0F0F0);
  SERIF_DRAW_FRAME_HANDLE_GLYPH_COLOR = TColor($00F0F0F0);
  SERIF_DRAW_FRAME_SHADOW_GLYPH_COLOR = TColor($00888888);
  SERIF_DRAW_FRAME_SHADOW_GLYPH_BORDER_COLOR = TColor($00C0C0C0);
  SERIF_DRAW_ICON_HOVER_COLOR = TColor($00604428);
  SERIF_DRAW_ICON_MIXED_COLOR = TColor($00785030);
  SERIF_DRAW_ICON_SELECTED_COLOR = TColor($00906028);
  SERIF_DRAW_ICON_PRESSED_COLOR = TColor($00B87830);
  SERIF_DRAW_ICON_STATE_BORDER_COLOR = TColor($00E0A060);
  SERIF_DRAW_ICON_SELECTED_GLYPH_COLOR = TColor($00FFD8A0);

type
  // ネイティブの選択操作と項目描画を使い、閉じたコンボの枠と矢印も暗色にする。
  TSerifDrawDarkComboBox = class(TComboBox)
  private
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure DrawItem(Index: Integer; Rect: TRect; State: TOwnerDrawState); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

procedure ApplySerifDrawToolbarTheme(
  const Toolbar: TFormattingToolbarButtons);

implementation

uses
  Winapi.UxTheme,
  Winapi.Windows;

const
  COMBO_BORDER_COLOR = TColor($00606060);
  COMBO_DISABLED_TEXT_COLOR = TColor($00888888);

constructor TSerifDrawDarkComboBox.Create(AOwner: TComponent);
begin
  inherited;
  Style := csOwnerDrawFixed;
  StyleElements := [];
  Color := SERIF_DRAW_CONTROL_COLOR;
  Font.Color := SERIF_DRAW_TEXT_COLOR;
end;

procedure TSerifDrawDarkComboBox.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.Style := Params.Style and not WS_BORDER;
  Params.ExStyle := Params.ExStyle and not WS_EX_CLIENTEDGE;
end;

procedure TSerifDrawDarkComboBox.CreateWnd;
var
  Info: TComboBoxInfo;
begin
  inherited;
  SetWindowTheme(Handle, 'DarkMode_CFD', nil);
  Info.cbSize := SizeOf(Info);
  if GetComboBoxInfo(Handle, Info) and (Info.hwndList <> 0) then
    SetWindowTheme(Info.hwndList, 'DarkMode_Explorer', nil);
end;

procedure TSerifDrawDarkComboBox.DrawItem(
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
begin
  if Assigned(OnDrawItem) then
  begin
    inherited;
    Exit;
  end;

  Canvas.Brush.Style := bsSolid;
  if odSelected in State then
    Canvas.Brush.Color := SERIF_DRAW_ICON_HOVER_COLOR
  else
    Canvas.Brush.Color := Color;
  Canvas.FillRect(Rect);

  if (Index < 0) or (Index >= Items.Count) then
    Exit;
  Canvas.Font.Color := Font.Color;
  if not Enabled or (odDisabled in State) then
    Canvas.Font.Color := COMBO_DISABLED_TEXT_COLOR;
  Inc(Rect.Left, MulDiv(5, CurrentPPI, 96));
  Canvas.Brush.Style := bsClear;
  try
    Winapi.Windows.DrawText(Canvas.Handle, PChar(Items[Index]), -1, Rect,
      DT_SINGLELINE or DT_VCENTER or DT_END_ELLIPSIS or DT_NOPREFIX);
  finally
    Canvas.Brush.Style := bsSolid;
  end;
end;

procedure TSerifDrawDarkComboBox.WMPaint(var Message: TWMPaint);
var
  ArrowHalfWidth, ArrowHalfHeight: Integer;
  Bounds, TextRect: TRect;
  ButtonLeft, CenterX, CenterY: Integer;
  DC: HDC;
  Info: TComboBoxInfo;
  SavedDC: Integer;
begin
  inherited;
  DC := Message.DC;
  if DC = 0 then
    DC := GetDC(Handle);
  if DC = 0 then
    Exit;
  SavedDC := SaveDC(DC);
  try
    Canvas.Handle := DC;
    Bounds := ClientRect;
    Info.cbSize := SizeOf(Info);
    if GetComboBoxInfo(Handle, Info) then
      ButtonLeft := Info.rcButton.Left
    else
      ButtonLeft := Bounds.Right - MulDiv(18, CurrentPPI, 96);

    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := Color;
    Canvas.FillRect(Bounds);
    Canvas.Font.Assign(Font);
    TextRect := Bounds;
    InflateRect(TextRect, -1, -1);
    TextRect.Right := ButtonLeft;
    if TextRect.Right > TextRect.Left then
      DrawItem(ItemIndex, TextRect, [odComboBoxEdit]);

    Canvas.Pen.Style := psSolid;
    if Enabled then
      Canvas.Pen.Color := Font.Color
    else
      Canvas.Pen.Color := COMBO_DISABLED_TEXT_COLOR;
    CenterX := (ButtonLeft + Bounds.Right) div 2;
    CenterY := Bounds.Height div 2;
    ArrowHalfWidth := MulDiv(4, CurrentPPI, 96);
    ArrowHalfHeight := MulDiv(2, CurrentPPI, 96);
    Canvas.Polyline([Point(CenterX - ArrowHalfWidth, CenterY - ArrowHalfHeight),
      Point(CenterX, CenterY + ArrowHalfHeight),
      Point(CenterX + ArrowHalfWidth, CenterY - ArrowHalfHeight)]);

    Canvas.Brush.Style := bsClear;
    if Focused then
      Canvas.Pen.Color := SERIF_DRAW_ICON_STATE_BORDER_COLOR
    else
      Canvas.Pen.Color := COMBO_BORDER_COLOR;
    Canvas.Rectangle(Bounds);
  finally
    Canvas.Handle := 0;
    if SavedDC <> 0 then
      RestoreDC(DC, SavedDC);
    if Message.DC = 0 then
      ReleaseDC(Handle, DC);
  end;
end;

procedure ApplySerifDrawToolbarTheme(
  const Toolbar: TFormattingToolbarButtons);
begin
  if Toolbar = nil then
    Exit;
  Toolbar.Color := SERIF_DRAW_PANEL_COLOR;
  Toolbar.ParentBackground := False;
  Toolbar.HotColor := SERIF_DRAW_ICON_HOVER_COLOR;
  Toolbar.MixedColor := SERIF_DRAW_ICON_MIXED_COLOR;
  Toolbar.CheckedColor := SERIF_DRAW_ICON_SELECTED_COLOR;
  Toolbar.PressedColor := SERIF_DRAW_ICON_PRESSED_COLOR;
  Toolbar.StateBorderColor := SERIF_DRAW_ICON_STATE_BORDER_COLOR;
end;

initialization
  System.Classes.RegisterClass(TSerifDrawDarkComboBox);

finalization
  System.Classes.UnRegisterClass(TSerifDrawDarkComboBox);

end.
