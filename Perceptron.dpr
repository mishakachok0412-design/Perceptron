program Perceptron;

uses
  Vcl.Forms,
  Per_Main in 'Per_Main.pas' {Form1},
  Per_Matrix in 'Per_Matrix.pas',
  Per_Activations in 'Per_Activations.pas',
  Per_NeuralNet in 'Per_NeuralNet.pas',
  Per_Trainer in 'Per_Trainer.pas',
  Per_DataSetLoader in 'Per_DataSetLoader.pas',
  Per_WeightsIO in 'Per_WeightsIO.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
