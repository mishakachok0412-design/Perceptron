unit Per_Trainer;

interface

uses
  System.SysUtils, System.Classes, System.Threading,
  Per_NeuralNet, Per_DataSetLoader;

type
  // ─── Типы событий для связи с главной формой ─────────────────────────────

  // Вызывается в конце каждой эпохи (чтобы обновить график и лог)
  TOnEpochEndEvent = procedure(Epoch: Integer; Loss, Accuracy: Double) of object;

  // Вызывается когда обучение полностью закончено или прервано
  TOnTrainFinishedEvent = procedure(StoppedByUser: Boolean) of object;

  // ─── Класс Тренера ───────────────────────────────────────────────────────
  TTrainer = class
  private
    FNet: TPerceptron;
    FData: TDataSetLoader;
    FStopFlag: Boolean;

    FOnEpochEnd: TOnEpochEndEvent;
    FOnTrainFinished: TOnTrainFinishedEvent;

    // Внутренний метод, который крутится в фоновом потоке
    procedure RunTraining(Epochs: Integer);
  public
    // Передаем Тренеру уже созданную Сеть и Датасет
    constructor Create(ANet: TPerceptron; AData: TDataSetLoader);

    // Асинхронный запуск (не вешает интерфейс)
    procedure TrainAsync(Epochs: Integer);

    // Команда на досрочную остановку
    procedure Stop;

    // События (Events), на которые подпишется Form1
    property OnEpochEnd: TOnEpochEndEvent read FOnEpochEnd write FOnEpochEnd;
    property OnTrainFinished: TOnTrainFinishedEvent read FOnTrainFinished write FOnTrainFinished;
  end;

implementation

{ TTrainer }

constructor TTrainer.Create(ANet: TPerceptron; AData: TDataSetLoader);
begin
  inherited Create;
  FNet := ANet;
  FData := AData;
  FStopFlag := False;
end;

procedure TTrainer.Stop;
begin
  FStopFlag := True; // Поднимаем флаг остановки
end;

procedure TTrainer.TrainAsync(Epochs: Integer);
begin
  FStopFlag := False;

  // Запускаем тяжелый процесс в фоновом потоке
  TTask.Run(
    procedure
    begin
      RunTraining(Epochs);
    end);
end;

procedure TTrainer.RunTraining(Epochs: Integer);
var
  Epoch, S, Predicted: Integer;
  EpochLoss: Double;
  Correct: Integer;
  DatasetArray: TArray<TSample>;
  TotalSamples: Integer;
  Acc: Double;
begin
  try
    DatasetArray := FData.GetDataSet;
    TotalSamples := FData.GetCount;

    // Главный цикл эпох
    for Epoch := 1 to Epochs do
    begin
      if FStopFlag then Break;

      // 1. Обязательно перемешиваем датасет перед эпохой!
      FData.Shuffle;
      DatasetArray := FData.GetDataSet;

      EpochLoss := 0;
      Correct := 0;

      // 2. Проходим по каждой картинке в базе
      for S := 0 to TotalSamples - 1 do
      begin
        if FStopFlag then Break;

        // Кормим сеть данными и обновляем веса
        FNet.FeedForward(DatasetArray[S].Inputs);
        FNet.BackProp(DatasetArray[S].Targets);

        // Накапливаем ошибку (MSE)
        EpochLoss := EpochLoss + FNet.ComputeLoss(DatasetArray[S].Targets);

        // Проверяем, угадала ли сеть текущую картинку
        Predicted := FNet.Predict(DatasetArray[S].Inputs);
        if Predicted = DatasetArray[S].Label1 then
          Inc(Correct);
      end;

      // 3. Считаем средние показатели за эпоху
      Acc := 0;
      if TotalSamples > 0 then
      begin
        EpochLoss := EpochLoss / TotalSamples;
        Acc := (Correct / TotalSamples) * 100.0;
      end;

      // 4. Безопасно отправляем данные на форму через TThread.Queue
      TThread.Queue(nil,
        procedure
        begin
          if Assigned(FOnEpochEnd) then
            FOnEpochEnd(Epoch, EpochLoss, Acc);
        end);
    end;

    // 5. Обучение завершилось (или было прервано)
    TThread.Queue(nil,
      procedure
      begin
        if Assigned(FOnTrainFinished) then
          FOnTrainFinished(FStopFlag);
      end);

  except
    on E: Exception do
    begin
      // Если что-то упало внутри потока (например, переполнение),
      // безопасно сигнализируем форме об остановке
      TThread.Queue(nil,
        procedure
        begin
          if Assigned(FOnTrainFinished) then
            FOnTrainFinished(True);
        end);
    end;
  end;
end;

end.
