program ValorAusente;
const MAX = 4; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Integer;
var v: TVetor;

function valorQueFalta(var v: TVetor; n: Integer): Integer;
var i: Integer;
    soma: Int64;
begin
  soma := 0;
  for i := 1 to n do soma := soma + i;
  for i := 1 to n - 1 do soma := soma - v[i];
  valorQueFalta := soma
end;

begin
v[1] := 1; v[2] := 2; v[3] := 3; v[4] := 5;
writeln(valorQueFalta(v, 5))
end.
