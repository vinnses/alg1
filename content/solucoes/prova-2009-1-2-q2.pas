program inserir_real_ordenado;
const Max = 100;
type TVetor = array[1..Max] of Real;

var v: TVetor;
    n: Integer;
    x: Real;

procedure insere_ordenado(var v: TVetor; var n: Integer; x: Real);
var i: Integer;
begin
  if n = Max then exit;
  i := n;
  while (i >= 1) and (v[i] > x) do
  begin
    v[i+1] := v[i];
    i := i-1
  end;
  v[i+1] := x;
  n := n+1
end;

function ler(var v: TVetor; var n: Integer): Boolean;
var i: Integer;
begin
  read(n);
  ler := (n >= 0) and (n <= Max);
  if (n < 0) or (n > Max) then exit;
  for i := 1 to n do read(v[i])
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
  if not ler(v,n) then exit;
  read(x);
  insere_ordenado(v,n,x);
  mostrar(v,n)
end.
