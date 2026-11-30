# フォント選択 UI（FontPicker）

`FontPickerForm.pas` は、Windows のフォント一覧とサンプル文字を表示する Delphi VCL 用のモーダルフォームです。`SYNC_Headline` のフォント選択 UI を元にしていますが、ヘッドライン固有のユニットや AviUtl2 SDK には依存しません。

## 使い方

1. `FontPickerForm.pas` と `LICENSE` を利用するプロジェクト内にコピーします。共通ライブラリのフォルダを直接参照する必要はありません。
2. `.dpr` にユニットを相対パスで登録するか、コピー先を Delphi のユニット検索パスに追加します。呼び出し側の `uses` に `FontPickerForm` を追加します。
3. 設定ボタンのイベントなど、UI スレッドから `SelectFontFamily` を呼び出します。描画・音声処理のコールバックからは呼び出しません。

```pascal
uses FontPickerForm;

function EditFont(var FontName: string): Boolean;
begin
  Result := SelectFontFamily(FontName, 'フォント選択', 'Aa 123 あいう');
end;
```

- 第1引数には現在のフォント名を渡します。空、または一覧にない名前なら、一覧の先頭が初期選択になります。
- 第2引数はウィンドウのタイトル、第3引数はプレビュー文字列です。
- OK か一覧のダブルクリックで `True` を返し、第1引数を更新します。キャンセル時は `False` を返し、第1引数は変わりません。
- フォント名の保存、文字サイズ・色・書体スタイルの指定、実際の文字描画は呼び出し側の担当です。AviUtl2 プラグインでは確定時だけ対象オブジェクトの設定へ保存します。
- 一覧は VCL の `Screen.Fonts` に基づきます。フォントを追加で読み込んだり、AviUtl2 独自のフォントフォルダを走査したりはしません。

このユニットのライセンスは `GPL-3.0-only` です。同梱の `LICENSE` を参照してください。

## 本文とふりがなを別々に設定する場合

`RubyFontPickerForm.pas` は `SYNC_Typewriter/Source/UI/Typewriter_FontForm.pas` を元にした別ユニットです。本文とルビ（ふりがな）それぞれのフォント名、サイズ、字間、太字、斜体と、本文の行間を1つのフォームで編集できます。フォント名だけなら従来の `FontPickerForm.pas` を使ってください。

1. `RubyFontPickerForm.pas` と `LICENSE` を利用先へコピーし、上記と同様に相対パスで登録します。単体版と併用できますが、相互参照はありません。
2. 初回は `DefaultRubyFontPickerSettings` で初期化し、保存済みの値がある場合はその値を設定してから、UI スレッドで `EditRubyFonts` を呼び出します。

```pascal
uses RubyFontPickerForm;

function EditSubtitleFonts(var Settings: TRubyFontPickerSettings): Boolean;
begin
  Result := EditRubyFonts(Settings, '字幕フォント', '山道', 'やまみち', '次の行');
end;
```

- `Settings.Body` と `Settings.Ruby` に各フォントを、`Settings.BodyLineSpacing` に本文の行間を持ちます。サイズ・字間・行間の単位は px で、スライダーの刻みは 0.1 px です。触っていない数値はそのまま返します。
- タイトルとサンプル3つは省略できます。サンプルは1行ずつのプレーンテキストです。1つ目の本文サンプルの上にルビを表示し、2行目のサンプルで行間を確認できます。サンプルを空文字にするとその行は描画しません。
- OK で `True` を返して設定を書き戻します。キャンセルやウィンドウを閉じた場合は `False` を返し、元の設定は変えません。
- 一覧は `Screen.Fonts` を使い、一覧にない保存済みの名前も残します。プレビューは Windows GDI による見本です。実際のルビの解析・配置、未導入フォントの扱い、設定の保存は呼び出し側で行ってください。
- Windows / Delphi VCL 標準ユニットのみを使います。AviUtl2 SDK、タイプライターの描画処理、独自コントロールは不要です。ライセンスは単体版と同じ `GPL-3.0-only` です。
