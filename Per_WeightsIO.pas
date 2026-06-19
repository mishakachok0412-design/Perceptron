unit Per_WeightsIO;

interface

uses
  System.SysUtils, System.Classes, Per_NeuralNet, Per_Main;

type
  // Статический класс-помощник для сохранения и загрузки весов
  TWeightsIO = class
  public
    // Сохраняет веса обученной сети в бинарный файл
    class procedure SaveToFile(Net: TPerceptron; const FileName: string);
    // Загружает веса из бинарного файла в созданную сеть
    class procedure LoadFromFile(Net: TPerceptron; const FileName: string);
  end;

implementation

{ TWeightsIO }

class procedure TWeightsIO.SaveToFile(Net: TPerceptron; const FileName: string);
var
  FS: TFileStream;
  L, R, C: Integer;
  Val: Double;
begin
  if Net = nil then
    raise Exception.Create('Сеть не инициализирована. Сохранять нечего.');

  // Создаем файл для записи (или перезаписываем, если он есть)
  FS := TFileStream.Create(FileName, fmCreate);
  try
    // Записываем количество слоев как "проверочное число"
    L := Net.LayerCount;
    FS.WriteBuffer(L, SizeOf(Integer));

    // Пробегаемся по всем слоям, начиная со скрытого (индекс 1)
    for L := 1 to Net.LayerCount - 1 do
    begin
      // 1. Сохраняем размеры матрицы весов W
      FS.WriteBuffer(Net.Layers[L].W.Rows, SizeOf(Integer));
      FS.WriteBuffer(Net.Layers[L].W.Cols, SizeOf(Integer));

      // Записываем каждый элемент матрицы W
      for R := 0 to Net.Layers[L].W.Rows - 1 do
        for C := 0 to Net.Layers[L].W.Cols - 1 do
        begin
          Val := Net.Layers[L].W.Data[R][C];
          FS.WriteBuffer(Val, SizeOf(Double));
        end;

      // 2. Сохраняем размеры вектора смещений B
      FS.WriteBuffer(Net.Layers[L].B.Rows, SizeOf(Integer));
      FS.WriteBuffer(Net.Layers[L].B.Cols, SizeOf(Integer));

      // Записываем каждый элемент B
      for R := 0 to Net.Layers[L].B.Rows - 1 do
        for C := 0 to Net.Layers[L].B.Cols - 1 do
        begin
          Val := Net.Layers[L].B.Data[R][C];
          FS.WriteBuffer(Val, SizeOf(Double));
        end;
    end;
  finally
    FS.Free;
  end;
end;

class procedure TWeightsIO.LoadFromFile(Net: TPerceptron; const FileName: string);
var
  FS: TFileStream;
  SavedLayerCount, L, R, C: Integer;
  SavedRows, SavedCols: Integer;
  Val: Double;
begin
  if Net = nil then
    raise Exception.Create('Сначала нужно инициализировать сеть (кнопка "Создать сеть").');

  if not FileExists(FileName) then
    raise Exception.CreateFmt('Файл с весами не найден: %s', [FileName]);

  // Открываем файл для чтения
  FS := TFileStream.Create(FileName, fmOpenRead or fmShareDenyWrite);
  try
    // Читаем количество слоев и проверяем, совпадает ли оно с нашей сетью
    FS.ReadBuffer(SavedLayerCount, SizeOf(Integer));

    if SavedLayerCount <> Net.LayerCount then
      raise Exception.Create('Архитектура сети в файле не совпадает с текущей!');

    // Восстанавливаем матрицы
    for L := 1 to Net.LayerCount - 1 do
    begin
      // 1. Восстанавливаем матрицу W
      FS.ReadBuffer(SavedRows, SizeOf(Integer));
      FS.ReadBuffer(SavedCols, SizeOf(Integer));

      if (SavedRows <> Net.Layers[L].W.Rows) or (SavedCols <> Net.Layers[L].W.Cols) then
        raise Exception.CreateFmt('Размер слоя %d не совпадает с файлом.', [L]);

      for R := 0 to SavedRows - 1 do
        for C := 0 to SavedCols - 1 do
        begin
          FS.ReadBuffer(Val, SizeOf(Double));
          Net.Layers[L].W.Data[R][C] := Val;
        end;

      // 2. Восстанавливаем вектор B
      FS.ReadBuffer(SavedRows, SizeOf(Integer));
      FS.ReadBuffer(SavedCols, SizeOf(Integer));

      for R := 0 to SavedRows - 1 do
        for C := 0 to SavedCols - 1 do
        begin
          FS.ReadBuffer(Val, SizeOf(Double));
          Net.Layers[L].B.Data[R][C] := Val;
        end;
    end;
  finally
    FS.Free;
  end;
end;

end.
