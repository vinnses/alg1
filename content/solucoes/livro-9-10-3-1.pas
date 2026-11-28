program SegmentosIguais;
const MAX = 8; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Real;
var v: TVetor; n, i, m: Integer;

function iguais(var v: TVetor; inicio, tam: Integer): Boolean;
var k: Integer;
begin
  iguais := false;
  for k := 0 to tam - 1 do
    if v[inicio + k] <> v[inicio + tam + k] then exit;
  iguais := true
end;

begin
read(n);
if (n < 0) or (n > MAX) then exit;
for i := 1 to n do read(v[i]);
for i := 1 to n do
  for m := 1 to (n - i + 1) div 2 do
    if iguais(v, i, m) then
    begin writeln(i, ' ', m); exit end
end.
