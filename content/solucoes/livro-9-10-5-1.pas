program CompararSequencias;
const MAX = 6; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Integer;
var a,b: TVetor; n, i: Integer;

function iguais(var a,b: TVetor; n: Integer): Boolean;
var i: Integer;
begin
  iguais := false;
  for i := 1 to n do
    if a[i] <> b[i] then exit;
  iguais := true
end;

begin
read(n);
if (n < 0) or (n > MAX) then exit;
for i := 1 to n do read(a[i]);
for i := 1 to n do read(b[i]);
if iguais(a, b, n) then writeln('sim') else writeln('nao')
end.
