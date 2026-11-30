# Windows IME の一時退避

マウス操作やショートカット入力などの短い編集操作の間だけ、対象ウィンドウに関連付く IME を閉じ、終了時に閉じる前の開閉状態へ戻します。入力内容や文字変換モードは保存しません。Windows 標準の IMM API だけを使い、VCL や AviUtl2 SDK には依存しません。

`WindowsImeController.pas` を利用先へコピーし、対象ウィンドウの UI スレッドから同じ HWND と同じ状態変数を使って呼び出します。

~~~pascal
uses Winapi.Windows, WindowsImeController;

procedure EditWithoutIme(WindowHandle: HWND);
var
  State: TWindowsImeState;
begin
  State := Default(TWindowsImeState);
  SuspendWindowsIme(WindowHandle, State);
  try
    // IME を閉じて行う短い編集操作
  finally
    RestoreWindowsIme(WindowHandle, State);
  end;
end;
~~~

同じ状態変数で、復元する前に再度退避しないでください。対象が無効、または IMM コンテキストがない場合は操作しません。`Valid` は取得した状態の記録で、IME の開閉成功を保証するものではありません。対象ウィンドウを破棄する前に復元してください。

出典: `MapRaku/Lib/InputMethod/WindowsImeController.pas`。`SYNC_ScreenLayout/Lib/InputMethod/WindowsImeController.pas` とバイト単位で一致し、共通版も原本をそのまま収録しています。元ファイルと参照元2プロジェクトのルートにライセンス表記は確認できなかったため、共通化にあたり新しいライセンス表記は付けていません。
