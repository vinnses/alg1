program particao_por_pivo;
const Max = 100;
type TVetor = array[1..Max] of Real;
var a,r: TVetor;
    n,i,p: Integer;
    x: Real;

procedure particionar(var a,b: TVetor; n,p: Integer);
var i,k: Integer;
begin
  k := 0;
  for i := 1 to n do
    if a[i] < a[p] then
    begin k := k+1; b[k] := a[i] end;
  k := k+1;
  b[k] := a[p];
  for i := 1 to n do
    if (i <> p) and (a[i] >= a[p]) then
    begin k := k+1; b[k] := a[i] end
end;
procedure mostrar(var v: TVetor; n: Integer);
var i: Integer;
begin
  for i := 1 to n do
  begin
    if i > 1 then write(' ');
    write(v[i]:0:2)
  end;
  writeln
end;

begin
n := 0;
read(x);
while x <> 0 do
begin
  if n = Max then exit;
  n := n+1; a[n] := x;
  read(x)
end;
read(p);
if (p < 1) or (p > n) then exit;
particionar(a,r,n,p);
mostrar(r,n)
end.
