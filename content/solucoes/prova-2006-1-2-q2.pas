program razao_das_somas;
const Max = 100;
type TVetor = array[1..Max] of Real;

var a: TVetor;
    x,pos,neg: Real;
    i,n: Integer;

begin
n := 0;
read(x);
while x <> 0 do
begin
  if n = Max then exit;
  n := n+1; a[n] := x;
  read(x)
end;
pos := 0; neg := 0;
for i := 1 to n do
  if a[i] > 0 then pos := pos+a[i] else neg := neg+a[i];
if neg = 0 then writeln('Divisao por zero.')
else writeln(pos/neg:0:2)
end.
