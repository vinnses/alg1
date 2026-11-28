program sequencia_balanceada;
const Max = 100; { Capacidade da demonstracao. }
type TVetor = array[1..Max] of Integer;

var v: TVetor;
    n,x: Integer;

procedure ordenar(var v: TVetor; n: Integer);
var i,j,x: Integer;
begin
  for i := 2 to n do
  begin
    x := v[i]; j := i - 1;
    while (j > 0) and (v[j] > x) do
    begin
      v[j+1] := v[j];
      j := j - 1
    end;
    v[j+1] := x
  end
end;
function balanceada(var a: TVetor; n: Integer): Boolean;
var i: Integer;
    soma,par: Int64;
begin
  balanceada := false;
  if (n < 2) or (n mod 2 <> 0) then exit;
  soma := a[1];
  soma := soma+a[n];
  for i := 2 to n div 2 do
  begin
    par := a[i];
    par := par+a[n+1-i];
    if par <> soma then exit
  end;
  balanceada := true
end;

begin
n := 0; read(x);
while x <> 0 do
begin
  if n = Max then exit;
  n := n+1; v[n] := x;
  read(x)
end;
ordenar(v,n);
if balanceada(v,n) then writeln('Sim, eh balanceada.')
else writeln('Nao eh balanceada.')
end.
