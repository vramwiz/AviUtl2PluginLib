unit RubyFontPickerForm;

// Copyright (c) 2026 VRAMの魔術師
// SPDX-License-Identifier: GPL-3.0-only
// SYNC_Typewriter のフォント設定フォームを元にした独立 VCL ユニット。

interface

type
  TPickerFontStyle = record
    Name: string;
    Size, LetterSpacing: Double;
    Bold, Italic: Boolean;
  end;

  TRubyFontPickerSettings = record
    Body, Ruby: TPickerFontStyle;
    BodyLineSpacing: Double;
  end;

function DefaultRubyFontPickerSettings: TRubyFontPickerSettings;
function EditRubyFonts(var Settings: TRubyFontPickerSettings;
  const DialogCaption: string = 'フォント設定';
  const BodySample: string = '漢字';
  const RubySample: string = 'かんじ';
  const SecondLineSample: string = 'Aa 123 日本語'): Boolean;

implementation

uses
  Winapi.Windows, System.SysUtils, System.Math, System.Types, System.UITypes, System.Classes,
  Vcl.Forms, Vcl.StdCtrls, Vcl.Controls, Vcl.ExtCtrls, Vcl.Graphics,
  Vcl.ComCtrls, Vcl.Dialogs;

type
  TFontCheckBox = class(TCheckBox)
  protected
    function GetCurrentPPI: Integer; override;
  end;
  TFontPreview = class(TCustomControl)
  protected
    procedure Paint; override;
  public
    Settings: TRubyFontPickerSettings;
    BodySample, RubySample, SecondLineSample: string;
  end;
  TFontForm = class(TForm)
  private
    FName: array[0..1] of TComboBox;
    FSliders: array[0..1,0..2] of TTrackBar;
    FNumbers: array[0..1,0..2] of Double;
    FReadouts: array[0..1,0..2] of TLabel;
    FBold,FItalic: array[0..1] of TCheckBox;
    FPreview: TFontPreview;
    FScroll: TScrollBox;
    FFooter: TPanel;
    FValue: TRubyFontPickerSettings;
    procedure Changed(Sender: TObject);
    procedure SliderChanged(Sender: TObject);
    procedure Accept(Sender: TObject);
    function ReadControls(Strict: Boolean): Boolean;
    procedure FontGroup(Index,X: Integer; const Caption: string; const Value: TPickerFontStyle);
    procedure FitToWorkArea;
    procedure FormShown(Sender: TObject);
    procedure MonitorDpiChanged(Sender: TObject; OldDPI,NewDPI: Integer);
  public
    constructor CreateFontForm(const Value: TRubyFontPickerSettings;
    const DialogCaption, BodySample, RubySample, SecondLineSample: string);
  end;

function TFontCheckBox.GetCurrentPPI: Integer;
begin Result:=PixelsPerInch end;

function DefaultRubyFontPickerSettings: TRubyFontPickerSettings;
begin
  Result:=Default(TRubyFontPickerSettings);
  Result.Body.Name:='Yu Gothic UI'; Result.Body.Size:=32;
  Result.Ruby.Name:=Result.Body.Name; Result.Ruby.Size:=16;
  Result.BodyLineSpacing:=4;
end;

procedure TFontPreview.Paint;
var Zoom: Double;
    WB,WR,W2,HB,HR,H2,Gap,TotalW,TotalH,LeftEdge,TopEdge,Padding: Integer;
    DC: HDC;
    SavedDC: Integer;
    NeutralFont: HGDIOBJ;

  procedure UseFont(const Value: TPickerFontStyle);
  var Style: TFontStyles;
  begin
    SelectObject(DC,NeutralFont);
    Style:=[];
    if Value.Bold then Include(Style,fsBold);
    if Value.Italic then Include(Style,fsItalic);
    Canvas.Font.Name:=Value.Name;
    Canvas.Font.Height:=-Max(1,Round(EnsureRange(Value.Size,4.0,256.0)*Zoom));
    Canvas.Font.Style:=Style;
    SelectObject(DC,Canvas.Font.Handle);
    SetTextCharacterExtra(DC,Round(EnsureRange(Value.LetterSpacing,-32.0,256.0)*Zoom));
  end;

  procedure Measure(const Value: string; out W,H: Integer);
  var Extent: TSize;
  begin
    W:=0; H:=0;
    if (Value<>'') and GetTextExtentPoint32W(DC,PChar(Value),Length(Value),Extent) then
    begin W:=Max(0,Extent.cx); H:=Extent.cy end;
  end;

  procedure MeasureSamples;
  begin
    UseFont(Settings.Ruby); Measure(RubySample,WR,HR);
    UseFont(Settings.Body); Measure(BodySample,WB,HB); Measure(SecondLineSample,W2,H2);
    Gap:=0;
    if SecondLineSample<>'' then Gap:=Round(EnsureRange(Settings.BodyLineSpacing,0.0,512.0)*Zoom);
    TotalW:=Max(WR,Max(WB,W2)); TotalH:=HR+HB+Gap+H2;
  end;

  procedure DrawSample(X,Y: Integer; const Value: string);
  begin
    if Value<>'' then TextOutW(DC,X,Y,PChar(Value),Length(Value));
  end;

begin
  Canvas.Brush.Color:=$00282828; Canvas.FillRect(ClientRect);
  Padding:=Max(4,MulDiv(8,CurrentPPI,96));
  if (Width<=2*Padding) or (Height<=2*Padding) then Exit;
  DC:=Canvas.Handle; SavedDC:=SaveDC(DC);
  if SavedDC=0 then Exit;
  NeutralFont:=GetStockObject(DEFAULT_GUI_FONT);
  try
    IntersectClipRect(DC,Padding,Padding,Width-Padding,Height-Padding);
    SetTextAlign(DC,TA_LEFT or TA_TOP or TA_NOUPDATECP);
    SetTextColor(DC,RGB(255,255,255)); SetBkMode(DC,TRANSPARENT);
    Zoom:=CurrentPPI/96;
    MeasureSamples;
    Zoom:=Zoom*Min(1.0,Min((Width-2*Padding)/Max(1,TotalW),
      (Height-2*Padding)/Max(1,TotalH)));
    MeasureSamples;
    LeftEdge:=Max(Padding,(Width-TotalW) div 2);
    TopEdge:=Max(Padding,(Height-TotalH) div 2);
    UseFont(Settings.Ruby);
    DrawSample(LeftEdge+Max(0,(WB-WR) div 2),TopEdge,RubySample);
    UseFont(Settings.Body);
    DrawSample(LeftEdge+Max(0,(WR-WB) div 2),TopEdge+HR,BodySample);
    DrawSample(LeftEdge,TopEdge+HR+HB+Gap,SecondLineSample);
  finally
    RestoreDC(DC,SavedDC);
  end;
end;

procedure TFontForm.FontGroup(Index,X: Integer; const Caption: string; const Value: TPickerFontStyle);
var Group: TGroupBox; L: TLabel; N: Integer;
  procedure SliderRow(Field,Y,Minimum,Maximum: Integer; Number: Double; const Text: string);
  var Slider: TTrackBar;
  begin
    L:=TLabel.Create(Self); L.Parent:=Group; L.Caption:=Text; L.SetBounds(8,Y+4,44,20);
    Slider:=TTrackBar.Create(Self); Slider.Parent:=Group;
    Slider.SetBounds(52,Y,192,24); Slider.Max:=Maximum; Slider.Min:=Minimum;
    Slider.LineSize:=1; Slider.PageSize:=10; Slider.TickStyle:=tsNone;
    Slider.Position:=Round(EnsureRange(Number,Minimum/10,Maximum/10)*10); Slider.Tag:=Index*3+Field;
    Slider.Hint:='ドラッグ・矢印キーで調整（0.1 px）'; Slider.ShowHint:=True;
    Slider.TabOrder:=Field+1; FSliders[Index,Field]:=Slider;
    // スライダーを触るまでは保存済みの小数をそのまま保持する。
    FNumbers[Index,Field]:=Number;
    L:=TLabel.Create(Self); L.Parent:=Group; L.AutoSize:=False;
    L.SetBounds(244,Y+4,52,20); L.Alignment:=taRightJustify;
    L.Caption:=FloatToStr(Number); L.Hint:=L.Caption+' px'; L.ShowHint:=True;
    FReadouts[Index,Field]:=L; Slider.OnChange:=SliderChanged;
  end;
begin
  Group:=TGroupBox.Create(Self); Group.Parent:=FScroll; Group.Caption:=Caption; Group.SetBounds(X,8,304,132);
  FName[Index]:=TComboBox.Create(Self); FName[Index].Style:=csDropDownList;
  FName[Index].Parent:=Group; FName[Index].ParentFont:=True;
  FName[Index].SetBounds(8,20,184,28); FName[Index].TabOrder:=0;
  FName[Index].Items.Assign(Screen.Fonts); N:=FName[Index].Items.IndexOf(Value.Name);
  if (N<0) and (Trim(Value.Name)<>'') then N:=FName[Index].Items.Add(Value.Name);
  if (N<0) and (FName[Index].Items.Count>0) then N:=0;
  FName[Index].ItemIndex:=N; FName[Index].Hint:=Value.Name; FName[Index].ShowHint:=True;
  FName[Index].OnChange:=Changed;
  SliderRow(0,52,IfThen(Index=0,80,40),2560,Value.Size,'サイズ');
  SliderRow(1,76,-320,2560,Value.LetterSpacing,'字間');
  if Index=0 then SliderRow(2,100,0,5120,FValue.BodyLineSpacing,'行間');
  FBold[Index]:=TFontCheckBox.Create(Self); FBold[Index].Parent:=Group; FBold[Index].Caption:='太字';
  FBold[Index].SetBounds(200,24,48,20); FBold[Index].Checked:=Value.Bold;
  FBold[Index].TabOrder:=4;
  FBold[Index].OnClick:=Changed;
  FItalic[Index]:=TFontCheckBox.Create(Self); FItalic[Index].Parent:=Group; FItalic[Index].Caption:='斜体';
  FItalic[Index].SetBounds(248,24,48,20); FItalic[Index].Checked:=Value.Italic;
  FItalic[Index].TabOrder:=5;
  FItalic[Index].OnClick:=Changed;
end;

constructor TFontForm.CreateFontForm(const Value: TRubyFontPickerSettings;
    const DialogCaption, BodySample, RubySample, SecondLineSample: string);
var L: TLabel; B: TButton;
begin
  inherited CreateNew(nil); Caption:=DialogCaption; Name:='RubyFontPickerDialog';
  // CreateNewはDFMの自動拡大を通らない。96 DPIの座標とフォントで揃えてから拡大する。
  Scaled:=False; AutoScroll:=False; Font.PixelsPerInch:=96;
  BorderStyle:=bsDialog; Position:=poScreenCenter; Font.Size:=9;
  ClientWidth:=632; ClientHeight:=320; FValue:=Value;
  OnShow:=FormShown; OnAfterMonitorDpiChanged:=MonitorDpiChanged;
  FFooter:=TPanel.Create(Self); FFooter.Parent:=Self; FFooter.Name:='FontButtons';
  FFooter.Caption:=''; FFooter.Align:=alBottom; FFooter.Height:=36; FFooter.BevelOuter:=bvNone;
  FScroll:=TScrollBox.Create(Self); FScroll.Parent:=Self; FScroll.Name:='FontSettingsScroll';
  FScroll.Align:=alClient; FScroll.BorderStyle:=bsNone;
  FScroll.HorzScrollBar.Tracking:=True; FScroll.VertScrollBar.Tracking:=True;
  FontGroup(0,8,'メインのフォント',Value.Body); FontGroup(1,320,'ルビのフォント',Value.Ruby);
  L:=TLabel.Create(Self); L.Parent:=FScroll; L.Caption:='プレビュー（単位：px）'; L.SetBounds(8,144,200,16);
  FPreview:=TFontPreview.Create(Self); FPreview.Parent:=FScroll; FPreview.Name:='FontPreview';
  FPreview.SetBounds(8,164,616,112); FPreview.DoubleBuffered:=True;
  FPreview.BodySample:=BodySample; FPreview.RubySample:=RubySample;
  FPreview.SecondLineSample:=SecondLineSample; Changed(nil);
  B:=TButton.Create(Self); B.Parent:=FFooter; B.Name:='AcceptFont'; B.Caption:='OK';
  B.SetBounds(416,4,100,28); B.Anchors:=[akTop,akRight]; B.Default:=True; B.OnClick:=Accept;
  B:=TButton.Create(Self); B.Parent:=FFooter; B.Name:='CancelFont'; B.Caption:='キャンセル';
  B.SetBounds(524,4,100,28); B.Anchors:=[akTop,akRight];
  B.Cancel:=True; B.ModalResult:=mrCancel;
  FScroll.HorzScrollBar.Range:=632; FScroll.VertScrollBar.Range:=284;
  Scaled:=True; ScaleForCurrentDPI;
  ClientWidth:=MulDiv(632,CurrentPPI,96); ClientHeight:=MulDiv(320,CurrentPPI,96);
  FitToWorkArea;
end;

procedure TFontForm.FitToWorkArea;
var Area: TRect; W,H: Integer;
begin
  if WindowState<>wsNormal then Exit;
  Area:=Monitor.WorkareaRect; W:=Min(Width,Area.Width); H:=Min(Height,Area.Height);
  SetBounds(EnsureRange(Left,Area.Left,Area.Right-W),EnsureRange(Top,Area.Top,Area.Bottom-H),W,H);
end;

procedure TFontForm.FormShown(Sender: TObject);
begin FitToWorkArea end;

procedure TFontForm.MonitorDpiChanged(Sender: TObject; OldDPI,NewDPI: Integer);
begin FitToWorkArea end;

function TFontForm.ReadControls(Strict: Boolean): Boolean;
var I: Integer; Values: array[0..1] of TPickerFontStyle;
begin
  Result:=False; Values[0]:=FValue.Body; Values[1]:=FValue.Ruby;
  for I:=0 to 1 do
  begin
    if Trim(FName[I].Text)='' then
    begin if Strict then MessageDlg('フォントを選択してください。',mtWarning,[mbOK],0); Exit end;
    Values[I].Name:=Trim(FName[I].Text); Values[I].Size:=FNumbers[I,0];
    Values[I].LetterSpacing:=FNumbers[I,1];
    Values[I].Bold:=FBold[I].Checked; Values[I].Italic:=FItalic[I].Checked;
  end;
  FValue.BodyLineSpacing:=FNumbers[0,2]; FValue.Body:=Values[0]; FValue.Ruby:=Values[1]; Result:=True;
end;

procedure TFontForm.SliderChanged(Sender: TObject);
var Slider: TTrackBar; Index,Field: Integer; Text: string;
begin
  Slider:=TTrackBar(Sender); Index:=Slider.Tag div 3; Field:=Slider.Tag mod 3;
  FNumbers[Index,Field]:=Slider.Position/10;
  Text:=FloatToStr(FNumbers[Index,Field]);
  FReadouts[Index,Field].Caption:=Text; FReadouts[Index,Field].Hint:=Text+' px';
  Changed(Sender);
end;

procedure TFontForm.Changed(Sender: TObject);
var I: Integer;
begin
  if FPreview=nil then Exit;
  for I:=0 to 1 do FName[I].Hint:=FName[I].Text;
  if ReadControls(False) then begin FPreview.Settings:=FValue; FPreview.Invalidate end;
end;

procedure TFontForm.Accept(Sender: TObject);
begin if ReadControls(True) then ModalResult:=mrOk end;

function EditRubyFonts(var Settings: TRubyFontPickerSettings;
  const DialogCaption, BodySample, RubySample, SecondLineSample: string): Boolean;
var F: TFontForm;
begin
  F:=TFontForm.CreateFontForm(Settings,DialogCaption,BodySample,RubySample,SecondLineSample);
  try
    Result:=F.ShowModal=mrOk;
    if Result then Settings:=F.FValue;
  finally
    F.Free;
  end;
end;

end.
