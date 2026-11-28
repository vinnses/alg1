program PrimeiraOcorrencia;
const MAX = 7; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Integer;
var v: TVetor; n, x, p: Integer;

procedure ordenar(var v: TVetor; n: Integer);
var i, j, x: Integer;
begin
  for i := 2 to n do
  begin
    x := v[i]; j := i - 1;
    while (j >= 1) and (v[j] > x) do
    begin
      v[j + 1] := v[j];
      j := j - 1
    end;
    v[j + 1] := x
  end
end;

function primeira(var v: TVetor; n, x: Integer): Integer;
var esq, dir, meio: Integer;
begin
  primeira := 0; esq := 1; dir := n;
  while esq <= dir do
  begin
    meio := (esq + dir) div 2;
    if v[meio] < x then esq := meio + 1
    else
    begin
      if v[meio] = x then primeira := meio;
      dir := meio - 1
    end
  end
end;

begin
n := 0; read(x);
while x <> 0 do
begin
  if n = MAX then exit;
  n := n + 1; v[n] := x; read(x)
end;
read(x);
ordenar(v, n);
p := primeira(v, n, x);
if p = 0 then writeln('nao esta presente') else writeln(p)
end.
