# スマホ描画

`SmartphoneRenderer.pas` は縦・横のスマホ筐体と角丸画面を Windows GDI+ で描画する Delphi ユニットです。AviUtl2 SDK、VCL、画像素材は不要です。

## 組み込み

このフォルダのソースとライセンスを利用プロジェクト内へコピーし、`.dpr` に相対パスで登録するか、ユニット検索パスへ追加します。呼び出すユニットの `uses` に `SmartphoneRenderer` を追加します。

```pascal
Renderer := TSmartphoneRenderer.Create;
try
  Bounds := SmartphoneBounds(1920, 1080, SmartphonePortrait, 0, 0, 1.0);
  // Graphics と ScreenImage は呼び出し側が所有。画像なしは nil。
  Renderer.Draw(Graphics, Bounds, SmartphonePortrait,
    $FF303840, $FFFFFFFF, ScreenImage);
finally
  Renderer.Free;
end;
```

- `SmartphoneSize` の既定外形は縦420×820、横820×420。向きは `SmartphonePortrait` (0) または `SmartphoneLandscape` (1)。`SmartphoneBounds` は映像の中心を基準に位置をずらし、倍率1で原寸になります。
- `Draw` は呼び出し側の描画先へ合成し、変換とクリップを元に戻します。画面画像は標準では全面に伸縮し、`ImageRect` を指定すると端末内の原寸座標で領域を指定できます。`RaisedCase := True` 相当の末尾引数で立体ケースを描けます。
- `RenderSurface` は `Clipped` の位置・寸法に対応する透明な 32-bit PARGB 面を返します。通常は配置矩形と映像矩形の交差部分を渡します。返る画像は描画器の所有物なので解放しないでください。次の呼び出しで内容が変わるか再確保されます。自身の描画面を画面画像には渡せません。
- 同じ描画器を複数のスレッドから同時に使わないでください。描画器が開始した GDI+ に依存するオブジェクトは、描画器の破棄前に破棄します。映像との合成は利用側で行います。

## 由来

`SYNC_Mine` の筐体描画を抽出した `SYNC_PhotoShot/Source/Lib/Smartphone/SYNC_SmartphoneRenderer.pas` がコピー元です。共通版ではユニット名と向き定数を整理し、`RenderSurface` でも画像領域・立体ケースを選べるようにしています。描画形状と従来の既定動作は維持しています。

Copyright (c) 2026 VRAMの魔術師。ライセンス: [GPL-3.0](LICENSE.SYNC_Mine.txt)。ソースをコピーするときはライセンスと出典を残してください。
