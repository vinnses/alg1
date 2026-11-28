program VetorOrdenado;
const MAX = 7; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Integer;
var v: TVetor; n, i: Integer;

function em_ordem(var v: TVetor; n: Integer): Boolean;
var i: Integer;
begin
  em_ordem := false;
  for i := 2 to n do
    if v[i - 1] > v[i] then exit;
  em_ordem := true
end;

begin
read(n);
if (n < 0) or (n > MAX) then exit;
for i := 1 to n do read(v[i]);
if n = 0 then writeln('vetor vazio')
else if em_ordem(v, n) then writeln('sim')
else writeln('nao')
end.
