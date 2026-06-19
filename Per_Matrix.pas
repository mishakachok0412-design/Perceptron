unit Per_Matrix;

interface

uses
  System.SysUtils, System.Math;

type
  // Основная структура для работы с матрицами
  TMatrix = record
    Data: array of array of Double;
    Rows: Integer;
    Cols: Integer;
  end;

// ─── Объявления математических функций ─────────────────────────────

function MatCreate(R, C: Integer): TMatrix;
procedure MatRandom(var M: TMatrix);
function MatMul(const A, B: TMatrix): TMatrix;
function MatAdd(const A, B: TMatrix): TMatrix;
function MatSub(const A, B: TMatrix): TMatrix;
function MatTranspose(const A: TMatrix): TMatrix;
procedure MatScale(var M: TMatrix; Factor: Double);
function MatMap(const A: TMatrix; Func: TFunc<Double, Double>): TMatrix;
function MatMulElem(const A, B: TMatrix): TMatrix;


implementation

// ─── Реализация функций ────────────────────────────────────────────

// Создание пустой матрицы заданного размера (заполнена нулями)
function MatCreate(R, C: Integer): TMatrix;
var
  I: Integer;
begin
  Result.Rows := R;
  Result.Cols := C;
  SetLength(Result.Data, R);
  for I := 0 to R - 1 do
    SetLength(Result.Data[I], C);
end;

// Случайная инициализация весов (He-initialization для нейросетей)
procedure MatRandom(var M: TMatrix);
var
  I, J: Integer;
begin
  for I := 0 to M.Rows - 1 do
    for J := 0 to M.Cols - 1 do
      M.Data[I][J] := (Random - 0.5) * 2.0 * Sqrt(2.0 / M.Cols);
end;

// Умножение матриц (Dot Product)
function MatMul(const A, B: TMatrix): TMatrix;
var
  I, J, K: Integer;
  Sum: Double;
begin
  if A.Cols <> B.Rows then
    raise Exception.CreateFmt('Ошибка MatMul: A.Cols(%d) <> B.Rows(%d)', [A.Cols, B.Rows]);

  Result := MatCreate(A.Rows, B.Cols);
  for I := 0 to A.Rows - 1 do
    for J := 0 to B.Cols - 1 do
    begin
      Sum := 0;
      for K := 0 to A.Cols - 1 do
        Sum := Sum + A.Data[I][K] * B.Data[K][J];
      Result.Data[I][J] := Sum;
    end;
end;

// Поэлементное сложение
function MatAdd(const A, B: TMatrix): TMatrix;
var
  I, J: Integer;
begin
  if (A.Rows <> B.Rows) or (A.Cols <> B.Cols) then
    raise Exception.Create('Ошибка MatAdd: размеры матриц не совпадают.');

  Result := MatCreate(A.Rows, A.Cols);
  for I := 0 to A.Rows - 1 do
    for J := 0 to A.Cols - 1 do
      Result.Data[I][J] := A.Data[I][J] + B.Data[I][J];
end;

// Поэлементное вычитание
function MatSub(const A, B: TMatrix): TMatrix;
var
  I, J: Integer;
begin
  if (A.Rows <> B.Rows) or (A.Cols <> B.Cols) then
    raise Exception.Create('Ошибка MatSub: размеры матриц не совпадают.');

  Result := MatCreate(A.Rows, A.Cols);
  for I := 0 to A.Rows - 1 do
    for J := 0 to A.Cols - 1 do
      Result.Data[I][J] := A.Data[I][J] - B.Data[I][J];
end;

// Транспонирование матрицы (переворот)
function MatTranspose(const A: TMatrix): TMatrix;
var
  I, J: Integer;
begin
  Result := MatCreate(A.Cols, A.Rows);
  for I := 0 to A.Rows - 1 do
    for J := 0 to A.Cols - 1 do
      Result.Data[J][I] := A.Data[I][J];
end;

// Умножение всех элементов матрицы на число (скаляр)
procedure MatScale(var M: TMatrix; Factor: Double);
var
  I, J: Integer;
begin
  for I := 0 to M.Rows - 1 do
    for J := 0 to M.Cols - 1 do
      M.Data[I][J] := M.Data[I][J] * Factor;
end;

// Применение функции (например, Sigmoid) к каждому элементу матрицы
function MatMap(const A: TMatrix; Func: TFunc<Double, Double>): TMatrix;
var
  I, J: Integer;
begin
  Result := MatCreate(A.Rows, A.Cols);
  for I := 0 to A.Rows - 1 do
    for J := 0 to A.Cols - 1 do
      Result.Data[I][J] := Func(A.Data[I][J]);
end;

// Поэлементное умножение матриц (Hadamard product)
function MatMulElem(const A, B: TMatrix): TMatrix;
var
  I, J: Integer;
begin
  if (A.Rows <> B.Rows) or (A.Cols <> B.Cols) then
    raise Exception.Create('Ошибка MatMulElem: размеры матриц не совпадают.');

  Result := MatCreate(A.Rows, A.Cols);
  for I := 0 to A.Rows - 1 do
    for J := 0 to A.Cols - 1 do
      Result.Data[I][J] := A.Data[I][J] * B.Data[I][J];
end;

end.
