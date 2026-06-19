unit Per_NeuralNet;

interface

uses
  System.SysUtils, System.Classes, System.Math,
  Per_Matrix,
  Per_Activations;

type
  TLayer = record
    W: TMatrix;
    B: TMatrix;
    Z: TMatrix;
    A: TMatrix;
    dW: TMatrix;
    dB: TMatrix;
    Delta: TMatrix;
  end;

  TPerceptron = class
  private
    FLayers: TArray<TLayer>;     // Строго TArray<TLayer> ! И никаких дубликатов ниже.
    FTopology: array of Integer;
    FLR: Double;
    FLayerCount: Integer;
  public
    constructor Create(const ATopology: array of Integer; ALearningRate: Double);
    destructor Destroy; override;

    function FeedForward(const Input: array of Double): TMatrix;
    procedure BackProp(const Target: array of Double);
    function Predict(const Input: array of Double): Integer;
    function ComputeLoss(const Target: array of Double): Double;

    // --- НОВЫЕ МЕТОДЫ ДЛЯ СОХРАНЕНИЯ И ЗАГРУЗКИ ---
    procedure SaveWeightsToFile(const FileName: string);
    procedure LoadWeightsFromFile(const FileName: string);

    property Layers: TArray<TLayer> read FLayers;
    property LayerCount: Integer read FLayerCount;
  end;

implementation

{ TPerceptron }

constructor TPerceptron.Create(const ATopology: array of Integer; ALearningRate: Double);
var
  L: Integer;
begin
  inherited Create;

  if Length(ATopology) < 2 then
    raise Exception.Create('Сеть должна содержать минимум 2 слоя (входной и выходной).');

  FLR := ALearningRate;
  FLayerCount := Length(ATopology);

  SetLength(FTopology, FLayerCount);
  SetLength(FLayers, FLayerCount);

  for L := 0 to FLayerCount - 1 do
    FTopology[L] := ATopology[L];

  FLayers[0].A := MatCreate(FTopology[0], 1);

  for L := 1 to FLayerCount - 1 do
  begin
    FLayers[L].W := MatCreate(FTopology[L], FTopology[L - 1]);
    MatRandom(FLayers[L].W);

    FLayers[L].B := MatCreate(FTopology[L], 1);
  end;
end;

destructor TPerceptron.Destroy;
begin
  inherited;
end;

function TPerceptron.FeedForward(const Input: array of Double): TMatrix;
var
  L, I: Integer;
begin
  if Length(Input) <> FTopology[0] then
    raise Exception.Create('Размер входных данных не совпадает с входным слоем сети.');

  for I := 0 to FTopology[0] - 1 do
    FLayers[0].A.Data[I][0] := Input[I];

  for L := 1 to FLayerCount - 1 do
  begin
    FLayers[L].Z := MatAdd(MatMul(FLayers[L].W, FLayers[L - 1].A), FLayers[L].B);
    FLayers[L].A := MatMap(FLayers[L].Z, Sigmoid);
  end;

  Result := FLayers[FLayerCount - 1].A;
end;

procedure TPerceptron.BackProp(const Target: array of Double);
var
  L, I: Integer;
  TargetMat, OutError, WT: TMatrix;
begin
  TargetMat := MatCreate(FTopology[FLayerCount - 1], 1);
  for I := 0 to FTopology[FLayerCount - 1] - 1 do
    TargetMat.Data[I][0] := Target[I];

  L := FLayerCount - 1;
  OutError := MatSub(TargetMat, FLayers[L].A);
  FLayers[L].Delta := MatMulElem(OutError, MatMap(FLayers[L].A, DSigmoid));

  for L := FLayerCount - 2 downto 1 do
  begin
    WT := MatTranspose(FLayers[L + 1].W);
    OutError := MatMul(WT, FLayers[L + 1].Delta);
    FLayers[L].Delta := MatMulElem(OutError, MatMap(FLayers[L].A, DSigmoid));
  end;

  for L := 1 to FLayerCount - 1 do
  begin
    FLayers[L].dW := MatMul(FLayers[L].Delta, MatTranspose(FLayers[L - 1].A));
    FLayers[L].dB := FLayers[L].Delta;

    MatScale(FLayers[L].dW, FLR);
    MatScale(FLayers[L].dB, FLR);

    FLayers[L].W := MatAdd(FLayers[L].W, FLayers[L].dW);
    FLayers[L].B := MatAdd(FLayers[L].B, FLayers[L].dB);
  end;
end;

function TPerceptron.Predict(const Input: array of Double): Integer;
var
  Output: TMatrix;
  I, BestI: Integer;
  BestV: Double;
begin
  Output := FeedForward(Input);
  BestI := 0;
  BestV := Output.Data[0][0];
  for I := 1 to Output.Rows - 1 do
    if Output.Data[I][0] > BestV then
    begin
      BestV := Output.Data[I][0];
      BestI := I;
    end;
  Result := BestI;
end;

function TPerceptron.ComputeLoss(const Target: array of Double): Double;
var
  Output: TMatrix;
  I: Integer;
  Diff, Sum: Double;
begin
  Output := FLayers[FLayerCount - 1].A;
  Sum := 0;
  for I := 0 to Output.Rows - 1 do
  begin
    Diff := Target[I] - Output.Data[I][0];
    Sum := Sum + Diff * Diff;
  end;
  Result := Sum / Output.Rows;
end;

// =============================================================================
//  СОХРАНЕНИЕ И ЗАГРУЗКА ВЕСОВ
// =============================================================================

procedure TPerceptron.SaveWeightsToFile(const FileName: string);
var
  FS: TFileStream;
  L, R, C: Integer;
  Val: Double;
begin
  FS := TFileStream.Create(FileName, fmCreate);
  try
    FS.WriteBuffer(FLayerCount, SizeOf(Integer));

    for L := 1 to FLayerCount - 1 do
    begin
      FS.WriteBuffer(FLayers[L].W.Rows, SizeOf(Integer));
      FS.WriteBuffer(FLayers[L].W.Cols, SizeOf(Integer));
      for R := 0 to FLayers[L].W.Rows - 1 do
        for C := 0 to FLayers[L].W.Cols - 1 do
        begin
          Val := FLayers[L].W.Data[R][C];
          FS.WriteBuffer(Val, SizeOf(Double));
        end;

      FS.WriteBuffer(FLayers[L].B.Rows, SizeOf(Integer));
      FS.WriteBuffer(FLayers[L].B.Cols, SizeOf(Integer));
      for R := 0 to FLayers[L].B.Rows - 1 do
        for C := 0 to FLayers[L].B.Cols - 1 do
        begin
          Val := FLayers[L].B.Data[R][C];
          FS.WriteBuffer(Val, SizeOf(Double));
        end;
    end;
  finally
    FS.Free;
  end;
end;

procedure TPerceptron.LoadWeightsFromFile(const FileName: string);
var
  FS: TFileStream;
  SavedLayerCount, L, R, C: Integer;
  SavedRows, SavedCols: Integer;
  Val: Double;
begin
  if not FileExists(FileName) then
    raise Exception.CreateFmt('Файл с весами не найден: %s', [FileName]);

  FS := TFileStream.Create(FileName, fmOpenRead or fmShareDenyWrite);
  try
    FS.ReadBuffer(SavedLayerCount, SizeOf(Integer));
    if SavedLayerCount <> FLayerCount then
      raise Exception.Create('Архитектура сети в файле не совпадает с текущей!');

    for L := 1 to FLayerCount - 1 do
    begin
      FS.ReadBuffer(SavedRows, SizeOf(Integer));
      FS.ReadBuffer(SavedCols, SizeOf(Integer));
      if (SavedRows <> FLayers[L].W.Rows) or (SavedCols <> FLayers[L].W.Cols) then
        raise Exception.CreateFmt('Размер слоя %d не совпадает с файлом.', [L]);

      for R := 0 to SavedRows - 1 do
        for C := 0 to SavedCols - 1 do
        begin
          FS.ReadBuffer(Val, SizeOf(Double));
          FLayers[L].W.Data[R][C] := Val;
        end;

      FS.ReadBuffer(SavedRows, SizeOf(Integer));
      FS.ReadBuffer(SavedCols, SizeOf(Integer));
      for R := 0 to SavedRows - 1 do
        for C := 0 to SavedCols - 1 do
        begin
          FS.ReadBuffer(Val, SizeOf(Double));
          FLayers[L].B.Data[R][C] := Val;
        end;
    end;
  finally
    FS.Free;
  end;
end;

end.
