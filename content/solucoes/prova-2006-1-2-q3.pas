program permutacao_de_reais;
const Max = 100;
type TVetor = array[1..Max] of Real;

var a,b: TVetor;
    n,m,i: Integer;
    iguais: Boolean;

procedure ordenar(var v: TVetor; n: Integer);
var i,j: Integer;
    x: Real;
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
procedure ler(var a: TVetor; var n: Integer);
var x: Real;
begin
  n := 0;
  read(x);
  while x <> 0 do
  begin
    if n = Max then exit;
    n := n+1; a[n] := x;
    read(x)
  end
end;

begin
ler(a,n);
ler(b,m);
iguais := n = m;
if iguais then
begin
  ordenar(a,n);
  ordenar(b,m);
  for i := 1 to n do
    if a[i] <> b[i] then iguais := false
end;
if iguais then writeln('sim') else writeln('nao')
end.
