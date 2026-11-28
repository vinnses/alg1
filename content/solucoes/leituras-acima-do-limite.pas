program Medicoes;
const MAX = 6; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Integer;
var v: TVetor; limite,i: Integer;

function acima(var v: TVetor; limite: Integer): Integer;
var i,quantidade: Integer;
begin
  quantidade := 0;
  for i := 1 to MAX do
    if v[i] > limite then quantidade := quantidade + 1;
  acima := quantidade
end;

begin
read(limite);
for i := 1 to MAX do read(v[i]);
writeln(acima(v, limite))
end.
