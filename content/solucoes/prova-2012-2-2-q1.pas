program intersecao_vazia;
const Max = 100;
type TVetor = array[1..Max] of Integer;
var a,b: TVetor;
    n,m: Integer;

function ler(var a: TVetor; var n: Integer): Boolean;
var x: Integer;
begin
  ler := false; n := 0; read(x);
  while x <> 0 do
  begin
    if n = Max then exit;
    n := n+1; a[n] := x;
    read(x)
  end;
  ler := true
end;

function disjuntos(var a,b: TVetor; n,m: Integer): Boolean;
var i,j: Integer;
begin
  disjuntos := false;
  for i := 1 to n do
    for j := 1 to m do
      if a[i] = b[j] then exit;
  disjuntos := true
end;

begin
  if not ler(a,n) or not ler(b,m) then exit;
  if disjuntos(a,b,n,m) then writeln('Sim') else writeln('Nao')
end.
