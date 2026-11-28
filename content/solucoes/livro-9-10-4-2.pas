program TrianguloDePascal;
const MAX = 10; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Integer;
var anterior, atual: TVetor; linha, coluna: Integer;



begin
anterior[1] := 1; writeln(1);
for linha := 2 to MAX do
begin
  atual[1] := 1; atual[linha] := 1;
  for coluna := 2 to linha - 1 do
    atual[coluna] := anterior[coluna - 1] + anterior[coluna];
  for coluna := 1 to linha do
  begin
    if coluna > 1 then write(' ');
    write(atual[coluna]);
    anterior[coluna] := atual[coluna]
  end;
  writeln
end
end.
