program custo_itinerario;
const Max = 16; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
var a: TMatriz;
    n,i,j,k,anterior,atual,total: Integer;

begin
read(n);
if (n < 1) or (n > Max) then exit;
for i := 1 to n do
  for j := 1 to n do read(a[i,j]);
read(k);
total := 0;
if k > 0 then
begin
  read(anterior);
  for i := 2 to k do
  begin
    read(atual);
    total := total + a[anterior,atual];
    anterior := atual
  end
end;
writeln(total)
end.
