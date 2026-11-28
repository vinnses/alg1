program troca_de_cartas_ordenadas;
const Max = 128; { Capacidade da demonstracao no simulador. }
type TCartas = array[1..Max] of Integer;
var a,b: TCartas;
    n,m,i: Integer;

function trocas(var a,b: TCartas; n,m: Integer): Integer;
var i,j,comuns: Integer;
begin
  i := 1; j := 1; comuns := 0;
  while (i <= n) and (j <= m) do
    if a[i] = b[j] then
    begin comuns := comuns+1; i := i+1; j := j+1 end
    else if a[i] < b[j] then i := i+1 else j := j+1;
  if n < m then trocas := n-comuns else trocas := m-comuns
end;

begin
read(n,m);
while (n <> 0) or (m <> 0) do
begin
  if (n < 1) or (n > Max) or (m < 1) or (m > Max) then exit;
  for i := 1 to n do read(a[i]);
  for i := 1 to m do read(b[i]);
  writeln(trocas(a,b,n,m));
  read(n,m)
end
end.
