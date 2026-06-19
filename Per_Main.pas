unit Per_Main;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, // <-- ПРОВЕРЬ ЭТУ СТРОКУ
  VCLTee.TeEngine, VCLTee.TeeProcs, VCLTee.Chart, VCLTee.Series,
  // ...

  // Подключаем НАШИ новые модули!
  Per_NeuralNet, Per_DataSetLoader, Per_Trainer, VclTee.TeeGDIPlus;

type
  TForm1 = class(TForm)
    lblTopology : TLabel;
    edtTopology : TEdit;
    lblLR       : TLabel;
    edtLR       : TEdit;
    lblEpochs   : TLabel;
    edtEpochs   : TEdit;
    btnLoadCSV  : TButton;
    btnInit     : TButton;
    btnTrain    : TButton;
    btnStop     : TButton;
    lblStatus   : TLabel;
    memLog      : TMemo;
    ChartLoss   : TChart;
    OpenDialog1 : TOpenDialog;
    Panel1: TPanel;
    pbDraw: TPaintBox;
    btnClear: TButton;
    btnPredict: TButton;
    lblResult: TLabel;
    btnSaveWeights: TButton;
    btnLoadWeights: TButton;
    edtCorrectDigit: TEdit;
    btnSaveCustomDigit: TButton;
    btnShuffleCSV: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnLoadCSVClick(Sender: TObject);
    procedure btnInitClick(Sender: TObject);
    procedure btnTrainClick(Sender: TObject);
    procedure btnStopClick(Sender: TObject);
    procedure pbDrawPaint(Sender: TObject);
    procedure btnClearClick(Sender: TObject);
    procedure btnPredictClick(Sender: TObject);
    procedure btnSaveWeightsClick(Sender: TObject);
    procedure btnLoadWeightsClick(Sender: TObject);
    procedure pbDrawMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure pbDrawMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure pbDrawMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure lblEpochsClick(Sender: TObject);
    procedure btnSaveCustomDigitClick(Sender: TObject);
    procedure btnShuffleCSVClick(Sender: TObject);

  private
    SeriesLoss: TLineSeries; // Создаем серию в коде (как обсуждали ранее)

    // Наши новые объекты-помощники
    FIsDrawing: Boolean;
    FNet     : TPerceptron;
    FData    : TDataSetLoader;
    FTrainer : TTrainer;

    // Вспомогательные методы формы
    procedure Log(const Msg: string);
    procedure UpdateStatus(const Msg: string);
    procedure SetUITraining(Active: Boolean);
    function  ParseTopology(const S: string): TArray<Integer>;

    // Обработчики событий от Тренера
    procedure TrainerEpochEnd(Epoch: Integer; Loss, Accuracy: Double);
    procedure TrainerFinished(StoppedByUser: Boolean);
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

// =============================================================================
//  ИНИЦИАЛИЗАЦИЯ И УНИЧТОЖЕНИЕ ФОРМЫ
// =============================================================================
procedure TForm1.FormCreate(Sender: TObject);
begin
  Memlog.Clear; // Очищаем лог при старте
//  Log('Приложение запущено. Ожидание загрузки датасета...');
//  Caption := 'Perceptron — MLP Trainer';

  // Создаем серию для графика
  SeriesLoss := TLineSeries.Create(ChartLoss);
  SeriesLoss.ParentChart := ChartLoss;
  SeriesLoss.Title := 'Loss';
  SeriesLoss.LinePen.Color := clRed;
  SeriesLoss.LinePen.Width := 2;

  // Инициализируем загрузчик данных (он живет все время работы программы)
  FData := TDataSetLoader.Create;

  FNet := nil;
  FTrainer := nil;

  SetUITraining(False);
  btnInit.Enabled := False;
  btnTrain.Enabled := False;

  Log('Приложение запущено. Ожидание загрузки датасета...');
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FTrainer);
  FreeAndNil(FNet);
  FreeAndNil(FData);
end;

procedure TForm1.lblEpochsClick(Sender: TObject);
begin

end;

// =============================================================================
//  ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ФОРМЫ
// =============================================================================
procedure TForm1.Log(const Msg: string);
begin
  memLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + ' │ ' + Msg);
  SendMessage(memLog.Handle, WM_VSCROLL, SB_BOTTOM, 0); // Автопрокрутка вниз
end;

procedure TForm1.UpdateStatus(const Msg: string);
begin
  lblStatus.Caption := 'Статус: ' + Msg;
end;

procedure TForm1.SetUITraining(Active: Boolean);
begin
  btnLoadCSV.Enabled  := not Active;
  btnInit.Enabled     := not Active;
  btnTrain.Enabled    := not Active;
  edtTopology.Enabled := not Active;
  edtLR.Enabled       := not Active;
  edtEpochs.Enabled   := not Active;
  btnStop.Enabled     := Active;
end;

function TForm1.ParseTopology(const S: string): TArray<Integer>;
var
  Parts: TArray<string>;
  I, V: Integer;
begin
  Parts := S.Split([',']);
  if Length(Parts) < 2 then
    raise Exception.Create('Нужно минимум 2 слоя. Пример: 784,128,10');

  SetLength(Result, Length(Parts));
  for I := 0 to High(Parts) do
  begin
    if not TryStrToInt(Trim(Parts[I]), V) or (V <= 0) then
      raise Exception.CreateFmt('Неверное значение: "%s"', [Parts[I]]);
    Result[I] := V;
  end;
end;

procedure TForm1.pbDrawMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    FIsDrawing := True; // Пользователь зажал кнопку - начинаем рисовать
end;

procedure TForm1.pbDrawMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if FIsDrawing then
  begin
    if (X < 0) or (X > pbDraw.Width) or (Y < 0) or (Y > pbDraw.Height) then Exit;

    pbDraw.Canvas.Brush.Color := clBlack;
    pbDraw.Canvas.Pen.Color := clBlack;

    // Увеличили толщину! Радиус 14 (диаметр 28) - имитация толстого маркера
    pbDraw.Canvas.Ellipse(X - 10, Y - 10, X + 10, Y + 10);
  end;
end;

procedure TForm1.pbDrawMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  FIsDrawing := False; // Кнопка отпущена
end;
procedure TForm1.pbDrawPaint(Sender: TObject);
begin
  // Заливаем фон белым цветом при обновлении компонента
  pbDraw.Canvas.Brush.Color := clWhite;
  pbDraw.Canvas.FillRect(pbDraw.ClientRect);
end;

// =============================================================================
//  ОБРАБОТЧИКИ СОБЫТИЙ ОТ ТРЕНЕРА (Вызываются из фонового потока безопасно)
// =============================================================================
procedure TForm1.TrainerEpochEnd(Epoch: Integer; Loss, Accuracy: Double);
begin
  // Обновляем график и лог
  SeriesLoss.AddXY(Epoch, Loss);
  Log(Format('Эпоха %d  |  Loss: %.5f  |  Accuracy: %.1f%%', [Epoch, Loss, Accuracy]));
  UpdateStatus(Format('Эпоха %d завершена', [Epoch]));
end;

procedure TForm1.TrainerFinished(StoppedByUser: Boolean);
begin
  SetUITraining(False);
  if StoppedByUser then
  begin
    Log('Обучение прервано пользователем.');
    UpdateStatus('Остановлено');
  end
  else
  begin
    Log('Обучение успешно завершено!');
    UpdateStatus('Завершено');
  end;
end;

// =============================================================================
//  КНОПКИ УПРАВЛЕНИЯ
// =============================================================================
procedure TForm1.btnLoadCSVClick(Sender: TObject);
begin
  if OpenDialog1.Execute then
  try
    Log('Чтение файла, подождите...');
    Application.ProcessMessages; // Чтобы UI не "повис" сразу

    // Вся логика загрузки теперь внутри нашего класса!
    FData.LoadCSV(OpenDialog1.FileName);

    Log(Format('Успешно загружено строк: %d', [FData.GetCount]));
    UpdateStatus('CSV загружен');
    btnInit.Enabled := True;
  except
    on E: Exception do
    begin
      Log('Ошибка загрузки: ' + E.Message);
      UpdateStatus('Ошибка');
    end;
  end;
end;

procedure TForm1.btnLoadWeightsClick(Sender: TObject);
begin
  if FNet = nil then
  begin
    ShowMessage('Сначала нажми "Создать сеть" (с топологией 784,128,10).');
    Exit;
  end;
  FNet.LoadWeightsFromFile(ExtractFilePath(Application.ExeName) + 'weights.bin');
  Log('Веса загружены! Сеть готова к работе.');
end;

procedure TForm1.btnPredictClick(Sender: TObject);
var
  InputArray: array of Double;
  Bmp28, TempBmp: TBitmap;
  X, Y, MinX, MinY, MaxX, MaxY: Integer;
  PixelColor: TColor;
  Val: Double;
  PredictedDigit: Integer;
  DigitWidth, DigitHeight, MaxDim, DestX, DestY, DestSize: Integer;
begin
  if FNet = nil then
  begin
    ShowMessage('Сеть не создана!');
    Exit;
  end;

  // 1. КОПИРУЕМ ЭКРАН В ПАМЯТЬ ДЛЯ СВЕРХБЫСТРОГО СКАНИРОВАНИЯ
  TempBmp := TBitmap.Create;
  Bmp28 := TBitmap.Create;
  try
    TempBmp.Width := pbDraw.Width;
    TempBmp.Height := pbDraw.Height;
    TempBmp.PixelFormat := pf24bit;

    // Функция BitBlt моментально переносит картинку с экрана (pbDraw) в память (TempBmp)
    BitBlt(TempBmp.Canvas.Handle, 0, 0, pbDraw.Width, pbDraw.Height,
           pbDraw.Canvas.Handle, 0, 0, SRCCOPY);

    // 2. ИЩЕМ ГРАНИЦЫ ЦИФРЫ В ОПЕРАТИВНОЙ ПАМЯТИ
    MinX := TempBmp.Width; MinY := TempBmp.Height;
    MaxX := 0; MaxY := 0;

    for Y := 0 to TempBmp.Height - 1 do
    begin
      for X := 0 to TempBmp.Width - 1 do
      begin
        // Читаем из TempBmp - это происходит за доли миллисекунды!
        if TempBmp.Canvas.Pixels[X, Y] <> clWhite then
        begin
          if X < MinX then MinX := X;
          if Y < MinY then MinY := Y;
          if X > MaxX then MaxX := X;
          if Y > MaxY then MaxY := Y;
        end;
      end;
    end;

    if (MinX > MaxX) or (MinY > MaxY) then
    begin
      ShowMessage('Нарисуйте цифру!');
      Exit;
    end;

    DigitWidth := MaxX - MinX + 1;
    DigitHeight := MaxY - MinY + 1;

    // 3. СОЗДАЕМ КАРТИНКУ 28x28 (ТАКЖЕ В ПАМЯТИ)
    Bmp28.Width := 28;
    Bmp28.Height := 28;
    Bmp28.PixelFormat := pf24bit;
    Bmp28.Canvas.Brush.Color := clWhite;
    Bmp28.Canvas.FillRect(Rect(0, 0, 28, 28));

    if DigitWidth > DigitHeight then MaxDim := DigitWidth else MaxDim := DigitHeight;
    DestSize := 20;

    DestX := 4 + ((DestSize - Round(DigitWidth * (DestSize / MaxDim))) div 2);
    DestY := 4 + ((DestSize - Round(DigitHeight * (DestSize / MaxDim))) div 2);

    SetStretchBltMode(Bmp28.Canvas.Handle, HALFTONE);
    SetBrushOrgEx(Bmp28.Canvas.Handle, 0, 0, nil);

    // Масштабируем из памяти (TempBmp) в память (Bmp28)
    StretchBlt(Bmp28.Canvas.Handle,
               DestX, DestY,
               Round(DigitWidth * (DestSize / MaxDim)),
               Round(DigitHeight * (DestSize / MaxDim)),
               TempBmp.Canvas.Handle,
               MinX, MinY, DigitWidth, DigitHeight, SRCCOPY);

    // 4. СКАНИРУЕМ 28x28 И ОТПРАВЛЯЕМ В СЕТЬ
    SetLength(InputArray, 784);

    for Y := 0 to 27 do
    begin
      for X := 0 to 27 do
      begin
        PixelColor := Bmp28.Canvas.Pixels[X, Y];
        Val := (255 - GetRValue(ColorToRGB(PixelColor))) / 255.0;
        Val := Val * 1.2;
        if Val > 1.0 then Val := 1.0;
        InputArray[Y * 28 + X] := Val;
      end;
    end;

  finally
    // Освобождаем память
    TempBmp.Free;
    Bmp28.Free;
  end;

  // Распознаем
  PredictedDigit := FNet.Predict(InputArray);
  lblResult.Caption := 'Результат: ' + IntToStr(PredictedDigit);
end;

procedure TForm1.btnClearClick(Sender: TObject);
begin
  // Принудительно вызываем заливку белым
  pbDrawPaint(Self);
  //lblResult.Caption := 'Результат: ?';
end;

procedure TForm1.btnInitClick(Sender: TObject);
var
  Topology: TArray<Integer>;
  LR: Double;
  FS: TFormatSettings;
begin
  try
    Topology := ParseTopology(edtTopology.Text);

    FS := TFormatSettings.Create;
    FS.DecimalSeparator := '.';
    if not TryStrToFloat(Trim(edtLR.Text), LR, FS) or (LR <= 0) then
      raise Exception.Create('Learning Rate должен быть положительным. Пример: 0.01');

    // Пересоздаем сеть с новыми параметрами
    FreeAndNil(FNet);
    FNet := TPerceptron.Create(Topology, LR);

    SeriesLoss.Clear;
    Log(Format('Сеть создана. Топология: %s, LR: %.3f', [edtTopology.Text, LR]));
    UpdateStatus('Сеть готова');

    if FData.GetCount > 0 then
      btnTrain.Enabled := True;
  except
    on E: Exception do
      MessageDlg(E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TForm1.btnTrainClick(Sender: TObject);
var
  Epochs: Integer;
begin
  if not TryStrToInt(Trim(edtEpochs.Text), Epochs) or (Epochs <= 0) then
  begin
    MessageDlg('Введите корректное количество эпох.', mtWarning, [mbOK], 0);
    Exit;
  end;

  SeriesLoss.Clear;
  SetUITraining(True);
  Log('Подготовка к обучению...');

  // Пересоздаем тренера
  FreeAndNil(FTrainer);
  FTrainer := TTrainer.Create(FNet, FData);

  // Подписываемся на события тренера
  FTrainer.OnEpochEnd := TrainerEpochEnd;
  FTrainer.OnTrainFinished := TrainerFinished;

  Log('Старт обучения (в фоне)...');
  UpdateStatus('Обучение...');

  // Запускаем асинхронно!
  FTrainer.TrainAsync(Epochs);
end;

procedure TForm1.btnSaveCustomDigitClick(Sender: TObject);
var
  Bmp28, TempBmp: TBitmap;
  X, Y, MinX, MinY, MaxX, MaxY: Integer;
  PixelColor: TColor;
  Val: Double;
  DigitWidth, DigitHeight, MaxDim, DestX, DestY, DestSize: Integer;
  CSVLine: string;
  F: TextFile;
  CorrectDigit: Integer;
begin
  // Проверяем, ввели ли мы правильную цифру
  CorrectDigit := StrToIntDef(edtCorrectDigit.Text, -1);
  if (CorrectDigit < 0) or (CorrectDigit > 9) then
  begin
    ShowMessage('Введите правильную цифру (0-9) в поле!');
    Exit;
  end;

  // 1. КОПИРУЕМ ЭКРАН И ИЩЕМ ГРАНИЦЫ (как в кнопке Распознать)
  TempBmp := TBitmap.Create;
  Bmp28 := TBitmap.Create;
  try
    TempBmp.Width := pbDraw.Width; TempBmp.Height := pbDraw.Height;
    TempBmp.PixelFormat := pf24bit;
    BitBlt(TempBmp.Canvas.Handle, 0, 0, pbDraw.Width, pbDraw.Height, pbDraw.Canvas.Handle, 0, 0, SRCCOPY);

    MinX := TempBmp.Width; MinY := TempBmp.Height; MaxX := 0; MaxY := 0;
    for Y := 0 to TempBmp.Height - 1 do
      for X := 0 to TempBmp.Width - 1 do
        if TempBmp.Canvas.Pixels[X, Y] <> clWhite then
        begin
          if X < MinX then MinX := X; if Y < MinY then MinY := Y;
          if X > MaxX then MaxX := X; if Y > MaxY then MaxY := Y;
        end;

    if (MinX > MaxX) or (MinY > MaxY) then Exit;

    DigitWidth := MaxX - MinX + 1; DigitHeight := MaxY - MinY + 1;

    // 2. МАСШТАБИРУЕМ ДО 28x28
    Bmp28.Width := 28; Bmp28.Height := 28; Bmp28.PixelFormat := pf24bit;
    Bmp28.Canvas.Brush.Color := clWhite; Bmp28.Canvas.FillRect(Rect(0, 0, 28, 28));

    if DigitWidth > DigitHeight then MaxDim := DigitWidth else MaxDim := DigitHeight;
    DestSize := 20;
    DestX := 4 + ((DestSize - Round(DigitWidth * (DestSize / MaxDim))) div 2);
    DestY := 4 + ((DestSize - Round(DigitHeight * (DestSize / MaxDim))) div 2);

    SetStretchBltMode(Bmp28.Canvas.Handle, HALFTONE);
    SetBrushOrgEx(Bmp28.Canvas.Handle, 0, 0, nil);
    StretchBlt(Bmp28.Canvas.Handle, DestX, DestY, Round(DigitWidth * (DestSize / MaxDim)), Round(DigitHeight * (DestSize / MaxDim)), TempBmp.Canvas.Handle, MinX, MinY, DigitWidth, DigitHeight, SRCCOPY);

    // 3. ФОРМИРУЕМ СТРОКУ ДЛЯ CSV ФАЙЛА
    CSVLine := IntToStr(CorrectDigit); // Первое число - правильный ответ
    for Y := 0 to 27 do
    begin
      for X := 0 to 27 do
      begin
        PixelColor := Bmp28.Canvas.Pixels[X, Y];
        Val := (255 - GetRValue(ColorToRGB(PixelColor))) / 255.0;
        Val := Val * 1.2;
        if Val > 1.0 then Val := 1.0;

        // Добавляем яркость пикселя в строку (заменяем запятую на точку для стандарта CSV)
        CSVLine := CSVLine + ',' + StringReplace(FloatToStr(Val), ',', '.', [rfReplaceAll]);
      end;
    end;

  finally
    TempBmp.Free; Bmp28.Free;
  end;

  // 4. ЗАПИСЫВАЕМ СТРОКУ В ФАЙЛ
  AssignFile(F, ExtractFilePath(Application.ExeName) + 'my_custom_digits.csv');
  if FileExists(ExtractFilePath(Application.ExeName) + 'my_custom_digits.csv') then
    Append(F) // Дописываем в конец, если файл уже есть
  else
    Rewrite(F); // Создаем новый, если нет

  Writeln(F, CSVLine);
  CloseFile(F);

  pbDraw.Canvas.Brush.Color := clWhite;
  pbDraw.Canvas.FillRect(pbDraw.ClientRect); // Очищаем холст для следующей цифры
end;

procedure TForm1.btnSaveWeightsClick(Sender: TObject);
begin
  if FNet = nil then Exit;
  FNet.SaveWeightsToFile(ExtractFilePath(Application.ExeName) + 'weights.bin');
  Log('Веса сохранены!');
end;

procedure TForm1.btnShuffleCSVClick(Sender: TObject);
var
  List: TStringList;
  I, J: Integer;
  Temp: string;
begin
  List := TStringList.Create;
  try
    // Загружаем наш склеенный файл
    List.LoadFromFile('C:\Users\educa\OneDrive\Рабочий стол\2try\' + 'combined_mnist.csv');

    Randomize;
    // Алгоритм тасования Фишера-Йетса
    for I := List.Count - 1 downto 1 do
    begin
      J := Random(I + 1);
      Temp := List[I];
      List[I] := List[J];
      List[J] := Temp;
    end;

    // Сохраняем перемешанный датасет
    List.SaveToFile(ExtractFilePath(Application.ExeName) + 'shuffled_mnist.csv');
    ShowMessage('Датасет успешно перемешан! Размер: ' + IntToStr(List.Count) + ' строк.');
  finally
    List.Free;
  end;
end;

procedure TForm1.btnStopClick(Sender: TObject);
begin
  if Assigned(FTrainer) then
  begin
    FTrainer.Stop;
    Log('Отправлен сигнал на остановку...');
    btnStop.Enabled := False; // Защита от двойного клика
  end;
end;

end.
