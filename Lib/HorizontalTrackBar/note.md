# 横型トラックバー

Mine の設定画面で使われている、緑の細いレールと角丸のつまみを Windows VCL で描きます。利用先に `HorizontalTrackBarControl.pas` と `HorizontalTrackBarRenderer.pas` をコピーして、Delphiプロジェクトへ相対パスで登録します。

- `TDarkHorizontalTrackBar` は Mine と同じく `TTrackBar` を継承します。`Min`、`Max`、`Position`、`LineSize`、`PageSize`、`OnChange` で、範囲と操作を設定します。
- ポインターがトラックバーに重なっているときだけホイールで調整する場合は、`UseNativeWheel := False` にし、親フォームで重なりを判定して `Position` を更新します。たとえばミリ秒単位の表示時刻なら、ホイール1刻みで `LineSize = 1` を加減します。
- `THorizontalTrackBarControl` と `DrawHorizontalTrackBar` も同じ形状を使います。従来どおり、個別の配色、目盛り、刻み、クリック位置への移動を指定できます。

元の描画は SYNC_MINE の `Source/Lib/UI/SYNC_MINE_DarkControls.pas` にあります。Mine の [GPL-3.0](../Smartphone/LICENSE.SYNC_Mine.txt) と、元になった RhythmControls の [MIT ライセンス](LICENSE.RhythmControls.txt) を同梱してください。
