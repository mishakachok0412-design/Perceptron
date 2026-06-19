unit Per_Activations;

interface

uses
  System.Math;

// ─── Сигмоида (классическая функция активации для выходов 0..1) ──────────────
function Sigmoid(X: Double): Double;
function DSigmoid(X: Double): Double; // Производная сигмоиды (X - уже значение сигмоиды)

// ─── ReLU (Rectified Linear Unit - современный стандарт для скрытых слоев) ───
function ReLU(X: Double): Double;
function DReLU(X: Double): Double;    // Производная ReLU (X - уже значение ReLU)

implementation

// =============================================================================
//  СИГМОИДА
// =============================================================================

function Sigmoid(X: Double): Double;
begin
  // Ограничиваем X, чтобы избежать переполнения (overflow) при вычислении Exp
  if X < -45.0 then
    Result := 0.0
  else if X > 45.0 then
    Result := 1.0
  else
    Result := 1.0 / (1.0 + Exp(-X));
end;

function DSigmoid(X: Double): Double;
begin
  // Внимание: на вход подается уже ВЫЧИСЛЕННОЕ значение сигмоиды (Y), а не исходный X.
  // Это математическая оптимизация: f'(x) = f(x) * (1 - f(x))
  Result := X * (1.0 - X);
end;

// =============================================================================
//  ReLU (Rectified Linear Unit)
// =============================================================================

function ReLU(X: Double): Double;
begin
  if X > 0 then
    Result := X
  else
    Result := 0.0;
end;

function DReLU(X: Double): Double;
begin
  // Внимание: на вход подается уже ВЫЧИСЛЕННОЕ значение ReLU.
  // Производная ReLU равна 1 при x > 0, и 0 при x <= 0.
  if X > 0 then
    Result := 1.0
  else
    Result := 0.0;
end;

end.
