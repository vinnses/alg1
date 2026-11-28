program ParticionarPeloPivo;
const Max = 6; { Capacidade da demonstração. }
type TVetor = array[1..Max] of Real;
var v,r: TVetor; n,i,k: Integer; pivo: Real;

begin
read(n);
if (n < 1) or (n > Max) then exit;
for i := 1 to n do read(v[i]);
pivo := v[1]; k := 0;
for i := 2 to n do
  if v[i] < pivo then
  begin k := k+1; r[k] := v[i] end;
k := k+1; r[k] := pivo;
for i := 2 to n do
  if v[i] >= pivo then
  begin k := k+1; r[k] := v[i] end;
for i := 1 to n do
begin
  if i > 1 then write(' ');
  write(r[i]:0:2)
end;
writeln
end.
