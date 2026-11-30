# HEX／RGB 色コード入力

`ColorPickerColorCode.pas` はテキストを Delphi VCL の `TColor` に変換する独立ユニットです。色選択ダイアログや AviUtl2 SDK は不要です。利用先へこのファイルと `LICENSE.ColorPickerColorCode.txt` をコピーしてください。

~~~pascal
uses Vcl.Graphics, ColorPickerColorCode;

function TryReadPanelColor(const Value: string; out Color: TColor): Boolean;
begin
  Result := TryParseColorCode(Value, Color);
end;
~~~

`#12A0FF`、`12a0ff`、`18, 160, 255`、`rgb(18, 160, 255)` を受理します。HEXは6桁、RGBは3成分（各0～255）で、`rgb` は大文字小文字を区別しません。旧版と同じく各数値の解釈は Delphi の `TryStrToInt` に従います。アルファ、3桁HEX、色名は扱いません。戻り値が `False` の場合は出力値を使わないでください。

出典: `SYNC_DrawMarker/Source/UI/MapRakuColorCode.pas`。`MapRaku/Source/ObjectProperties/Color/MapRakuColorCode.pas` とバイト単位で一致します。ユニット名だけを汎用名に変更し、関数名と処理は維持しています。同梱のライセンスはコピー元の `SYNC_DrawMarker/LICENSE`（GPL v3）です。
