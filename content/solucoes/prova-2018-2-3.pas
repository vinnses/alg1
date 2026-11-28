program maxpooling;
const Max = 16; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
var a,b: TMatriz;
    n,passo,tam,i,j: Integer;

function maximo_bloco(var imagem: TMatriz; linha,coluna: Integer): Integer;
var i,j,maior: Integer;
begin
  maior := imagem[linha,coluna];
  for i := linha to linha+1 do
    for j := coluna to coluna+1 do
      if imagem[i,j] > maior then maior := imagem[i,j];
  maximo_bloco := maior
end;

begin
read(n,passo);
if (n < 2) or (n > Max) or (n mod 2 <> 0) or
   ((passo <> 1) and (passo <> 2)) then exit;
for i := 1 to n do
  for j := 1 to n do read(a[i,j]);
tam := (n-2) div passo+1;
for i := 1 to tam do
  for j := 1 to tam do b[i,j] := maximo_bloco(a,(i-1)*passo+1,(j-1)*passo+1);
for i := 1 to tam do
begin
  for j := 1 to tam do
  begin
    if j > 1 then write(' ');
    write(b[i,j])
  end;
  writeln
end
end.
