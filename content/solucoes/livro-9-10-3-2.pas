program MaiorSoma;
const MAX = 12; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Real;
var v: TVetor; n, i: Integer; atual, melhor: Real;



begin
read(n);
if (n < 0) or (n > MAX) then exit;
for i := 1 to n do read(v[i]);
if n > 0 then
begin
  atual := v[1]; melhor := atual;
  for i := 2 to n do
  begin
    if atual < 0 then atual := 0;
    atual := atual + v[i];
    if atual > melhor then melhor := atual
  end;
  writeln(melhor:0:2)
end
end.
