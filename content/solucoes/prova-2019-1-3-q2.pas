program maior_ampulheta;
const Max = 12; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
var a: TMatriz;
    n,i,j,melhor,valor: Integer;

function soma(var a: TMatriz; i,j: Integer): Integer;
var k,total: Integer;
begin
  total := a[i+1,j+1];
  for k := j to j+2 do total := total+a[i,k]+a[i+2,k];
  soma := total
end;

begin
read(n);
if (n < 0) or (n > Max) then exit;
for i := 1 to n do
  for j := 1 to n do read(a[i,j]);
{ Se a matriz nao comporta uma ampulheta, a saida adotada e zero. }
melhor := 0;
if n >= 3 then
begin
  melhor := soma(a,1,1);
  for i := 1 to n-2 do
    for j := 1 to n-2 do
    begin
      valor := soma(a,i,j);
      if valor > melhor then melhor := valor
    end
end;
writeln(melhor)
end.
