unit Per_DataSetLoader;

interface

uses
  System.SysUtils, System.Classes;

type
  // ─── Структура одной картинки (строки из CSV) ──────────────────────────────
  TSample = record
    Inputs: array of Double;  // 784 пикселя (от 0.0 до 1.0)
    Label1: Integer;           // Реальная цифра (от 0 до 9)
    Targets: array of Double; // Ожидаемый ответ сети (One-Hot вектор: [0, 0, 1, 0, ...])
  end;

  // ─── Класс для управления загруженными данными ─────────────────────────────
  TDataSetLoader = class
  private
    FDataSet: TArray<TSample>; // <-- Поменяй "array of TSample" на "TArray<TSample>"
    FCount: Integer;
  public
    constructor Create;
    destructor Destroy; override;

    // Загружает MNIST CSV (785 колонок: метка + 784 пикселя)
    procedure LoadCSV(const Path: string);

    // Перемешивает данные случайным образом (Fisher-Yates)
    procedure Shuffle;

    // Возвращает количество загруженных строк
    function GetCount: Integer;

    // Возвращает весь массив данных
    function GetDataSet: TArray<TSample>;
  end;

implementation

{ TDataSetLoader }

constructor TDataSetLoader.Create;
begin
  inherited Create;
  FCount := 0;
  SetLength(FDataSet, 0);
  Randomize;
end;

destructor TDataSetLoader.Destroy;
begin
  SetLength(FDataSet, 0); // Освобождаем память массива
  inherited;
end;

// =============================================================================
// ЗАГРУЗКА CSV И НОРМАЛИЗАЦИЯ
// =============================================================================
procedure TDataSetLoader.LoadCSV(const Path: string);
var
  Lines: TStringList;
  Parts: TArray<string>;
  I, J: Integer;
begin
  if not FileExists(Path) then
    raise Exception.CreateFmt('Файл датасета не найден: %s', [Path]);

  Lines := TStringList.Create;
  try
    // Загружаем весь файл в память
    Lines.LoadFromFile(Path);
    FCount := 0;

    // Выделяем память с запасом под все строки
    SetLength(FDataSet, Lines.Count);

    I := 0;
    // Проверка на наличие заголовка в первой строке (если текст, а не число)
    if (Lines.Count > 0) and not TryStrToInt(Trim(Lines[0].Split([','])[0]), J) then
      I := 1; // Пропускаем заголовок

    while I < Lines.Count do
    begin
      // Пропускаем пустые строки
      if Trim(Lines[I]) = '' then
      begin
        Inc(I);
        Continue;
      end;

      Parts := Lines[I].Split([',']);

      // MNIST содержит 1 метку + 784 пикселя = 785 колонок
      if Length(Parts) < 785 then
      begin
        Inc(I);
        Continue;
      end;

      // 1. Читаем метку (первая колонка)
      TryStrToInt(Trim(Parts[0]), FDataSet[FCount].Label1);

      // 2. Готовим One-Hot вектор для выходов сети
      SetLength(FDataSet[FCount].Targets, 10);
      for J := 0 to 9 do
        FDataSet[FCount].Targets[J] := 0.0;
      // Ставим 1.0 на место правильной цифры
      FDataSet[FCount].Targets[FDataSet[FCount].Label1] := 1.0;

      // 3. Читаем 784 пикселя и нормализуем (от 0 до 255 -> от 0.0 до 1.0)
      SetLength(FDataSet[FCount].Inputs, 784);
      for J := 0 to 783 do
      begin
        var Pix: Integer;
        TryStrToInt(Trim(Parts[J + 1]), Pix);
        FDataSet[FCount].Inputs[J] := Pix / 255.0;
      end;

      Inc(FCount);
      Inc(I);
    end;

    // Отрезаем лишнюю выделенную память (если были пустые строки)
    SetLength(FDataSet, FCount);

  finally
    Lines.Free;
  end;
end;

// =============================================================================
// ПЕРЕМЕШИВАНИЕ (SHUFFLE)
// =============================================================================
procedure TDataSetLoader.Shuffle;
var
  I, RndIndex: Integer;
  Temp: TSample;
begin
  if FCount < 2 then Exit;

  // Алгоритм Фишера-Йетса
  for I := FCount - 1 downto 1 do
  begin
    RndIndex := Random(I + 1); // Выбираем случайный индекс от 0 до I

    // Меняем местами элементы
    Temp := FDataSet[I];
    FDataSet[I] := FDataSet[RndIndex];
    FDataSet[RndIndex] := Temp;
  end;
end;

function TDataSetLoader.GetCount: Integer;
begin
  Result := FCount;
end;

function TDataSetLoader.GetDataSet: TArray<TSample>;
begin
  Result := FDataSet;
end;

end.
