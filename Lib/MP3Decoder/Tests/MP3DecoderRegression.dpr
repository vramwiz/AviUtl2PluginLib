program MP3DecoderRegression;

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.IOUtils,
  MP3Decoder in '../MP3Decoder.pas',
  MP3Types in '../Core/MP3Types.pas',
  MP3BitStream in '../Core/MP3BitStream.pas',
  MP3Frame in '../Core/MP3Frame.pas',
  MP3Huffman in '../Core/MP3Huffman.pas',
  MP3ScaleFactors in '../Core/MP3ScaleFactors.pas',
  MP3Layer3 in '../Core/MP3Layer3.pas';

procedure Check(Condition: Boolean; const Details: string);
begin
  if not Condition then
    raise Exception.Create(Details);
end;

function S16(const B: TBytes; Index: Integer): SmallInt;
begin
  Move(B[Index * 2], Result, SizeOf(Result));
end;

procedure RunFixture(const Path: string; Rate, Channels, NativeFrames, StereoFrames: Integer);
var
  FileAudio, StreamAudio: TDecodedAudio;
  Input: TMemoryStream;
  Ref, Stereo: TBytes;
  I, Delta, MaxDelta: Integer;
begin
  FileAudio := DecodeMP3(Path);
  Input := TMemoryStream.Create;
  try
    Input.LoadFromFile(Path);
    Input.Position := Input.Size;
    StreamAudio := DecodeMP3Stream(Input);
    Input.Position := 0; // Caller still owns the stream.
    Check(Input.Size > 4, 'Input stream was unexpectedly altered');
  finally
    Input.Free;
  end;
  Check((FileAudio.SampleRate = Rate) and (FileAudio.Channels = Channels) and
    (StreamAudio.SampleRate = Rate) and (StreamAudio.Channels = Channels),
    'Native PCM format differs from expected');
  Check((FileAudio.FrameCount = NativeFrames) and (StreamAudio.FrameCount = NativeFrames),
    'Native frame count differs from expected');
  Check(FileAudio.GaplessApplied and StreamAudio.GaplessApplied, 'Missing gapless trim');
  Check(CompareMem(@FileAudio.PCM[0], @StreamAudio.PCM[0], Length(FileAudio.PCM)),
    'File and stream native PCM differ');
  Ref := TFile.ReadAllBytes(Path + '.reference.pcm');
  Check(Length(Ref) = Length(FileAudio.PCM), 'Unexpected FFmpeg reference length');
  MaxDelta := 0;
  for I := 0 to Length(Ref) div 2 - 1 do
  begin
    Delta := Abs(Integer(S16(Ref, I)) - Integer(S16(FileAudio.PCM, I)));
    if Delta > MaxDelta then
      MaxDelta := Delta;
  end;
  Check(MaxDelta <= 1, 'Native PCM differs from FFmpeg by more than 1 LSB');
  Stereo := ToStereo44100(FileAudio);
  Check(Length(Stereo) = StereoFrames * 4, 'Resampled frame count differs from expected');
  if Channels = 1 then
    for I := 0 to StereoFrames - 1 do
      Check(S16(Stereo, I * 2) = S16(Stereo, I * 2 + 1), 'Mono channel mapping differs');
  if (Rate = 44100) and (Channels = 2) then
    Check(CompareMem(@Stereo[0], @FileAudio.PCM[0], Length(Stereo)), '44100 stereo was not preserved');
  Writeln('PASS ', ExtractFileName(Path), ' native=', NativeFrames,
    ' stereo=', StereoFrames, ' max FFmpeg delta=', MaxDelta, ' LSB');
end;

var
  Dir: string;
  Rejected: Boolean;
begin
  try
    Check(ParamCount = 1, 'Usage: MP3DecoderRegression <synthetic test fixture directory>');
    Dir := IncludeTrailingPathDelimiter(ParamStr(1));
    RunFixture(Dir+'mpeg1_44100_stereo_cbr128.mp3', 44100, 2, 30870, 30870);
    RunFixture(Dir+'mpeg1_48000_stereo_vbr.mp3', 48000, 2, 33600, 30870);
    RunFixture(Dir+'mpeg1_32000_mono_cbr64.mp3', 32000, 1, 22400, 30870);
    RunFixture(Dir+'mpeg2_24000_stereo_cbr64.mp3', 24000, 2, 16800, 30870);
    RunFixture(Dir+'mpeg2_22050_mono_vbr.mp3', 22050, 1, 15435, 30870);
    RunFixture(Dir+'mpeg2_16000_mono_cbr32.mp3', 16000, 1, 11200, 30870);
    RunFixture(Dir+'mpeg25_12000_stereo_cbr32.mp3', 12000, 2, 8400, 30870);
    RunFixture(Dir+'mpeg25_11025_mono_cbr24.mp3', 11025, 1, 7718, 30872);
    RunFixture(Dir+'mpeg25_8000_mono_cbr16.mp3', 8000, 1, 5600, 30870);
    Rejected := False;
    try
      DecodeMP3(Dir+'invalid.mp3');
    except
      on EMP3DecodeError do Rejected := True;
    end;
    Check(Rejected, 'Invalid fixture was accepted');
    Writeln('PASS invalid MP3 rejected');

    Rejected := False;
    try
      DecodeMP3(Dir+'mpeg1_44100_stereo_cbr128.mp3',
        function: Boolean
        begin
          Result := True;
        end);
    except
      on EAbort do Rejected := True;
    end;
    Check(Rejected, 'Cancellation ignored');
    Writeln('PASS cancellation');
  except
    on E: Exception do
    begin
      Writeln(E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
end.
