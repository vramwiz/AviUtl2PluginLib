# MP3 デコーダー

MPEG-1 / 2 / 2.5 Layer III を PCM16 に復号する、Windows / Delphi 向けの独立ユニットです。AviUtl2 SDK、各プラグインの設定・素材、外部 DLL／FFmpeg に依存しません。フォルダごとプロジェクト内にコピーし、`MP3Decoder.pas` と `Core` 内の6ユニットを相対パスで参照してください。名前空間スコープには `System;Winapi` が必要です。

## 使い方

```pascal
uses
  System.Classes, System.SysUtils, MP3Decoder;

var
  Source: TMemoryStream;
  Audio: TDecodedAudio;
  StereoPCM: TBytes;
begin
  Source := TMemoryStream.Create;
  try
    Source.LoadFromFile('example.mp3');
    Audio := DecodeMP3Stream(Source);
  finally
    Source.Free;
  end;

  // Audio.PCM は元のサンプルレートとチャンネル数の PCM16。
  // 再生系が 44.1 kHz・ステレオ固定の場合だけ変換する。
  StereoPCM := ToStereo44100(Audio);
end;
```

- ファイルを直接読む場合は `DecodeMP3(FileName)`。メモリや埋め込みリソースは `DecodeMP3Stream(Input)` にシーク可能な `TStream` を渡します。一時ファイルは不要です。先頭から読み取り、位置は復元しません。ストリームは呼び出し側が所有します。
- `TDecodedAudio.PCM` は signed PCM16 little-endian・チャンネル交互配置です。サンプルレートとチャンネル数は `SampleRate`、`Channels`、フレーム数は `FrameCount`。有効な情報があればエンコーダーの遅延・パディングを取り除きます。
- `ToStereo44100` は 44.1 kHz・ステレオの PCM16 を返します。モノラルは各チャンネルへ −3.01 dB で割り当てます。`SaveAudioWAV` は新規ファイル専用で、既存ファイルを上書きしません。
- 対応する処理には省略可能なキャンセル関数を渡せます。関数が `True` を返すと `EAbort`。不正なデータ等では `EMP3DecodeError`、ファイルやストリームの読み書きエラーでは標準の例外が発生する場合があります。
- ファイル内でサンプルレートまたはチャンネル数が変わる入力と free-format は非対応です。CRC 値自体の検証は行いません。入力と PCM にはそれぞれ 512 MiB の上限があります。

## コピー元とライセンス

`SYNC_Typewriter/Source/Lib/MP3Decoder` のファイル／ストリーム両対応版を採用しました。7ユニットのソースはコピー元と SHA-256 一致で、デコード処理を変更していません。プラグイン専用の効果音抽出・リソース名・読み込み処理は含みません。既存の `SoundFileUtilsMp3`（長さ・形式判定）とは別のユニットです。

CC0 1.0 の Delphi コア・minimp3 と MIT の SYNC_RhythmShooter 由来の統合コードについて、`LICENSE.md`、`LICENSE.minimp3.txt`、`LICENSE.SYNC_RhythmShooter.txt` を保持しています。`Provenance` 内の記録と `Original` は由来・差分確認の資料で、ビルドには含めません。

## 検証

`Tests/MP3DecoderRegression.dpr` はプラグインを読み込まない Win64 コンソールテストです。たとえば `Tests` をカレントディレクトリにし、Delphi の環境を設定したうえで実行します。

```powershell
dcc64 -B "-U$env:BDS\lib\Win64\release" '-NSSystem;Winapi' MP3DecoderRegression.dpr
.\MP3DecoderRegression.exe '<SYNC_PhotoShot の場所>\Tests\MP3\data'
```

テストには SYNC_PhotoShot の既存の合成音 MP3 と FFmpeg 参照 PCM を指定します（共通ライブラリには音源や参照 PCM を同梱しません）。Delphi 37.0 / Win64 で9サンプルレート・モノ／ステレオ・CBR／VBRの9件を検証し、ファイル入力とメモリストリーム入力の PCM は全件が同一、FFmpeg 参照との差は全件最大1 LSBでした。44.1 kHz 変換、無効入力の拒否、キャンセルも確認しました。すべての MP3 や AviUtl2 上の動作を保証するものではありません。
