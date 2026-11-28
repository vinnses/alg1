program palavras_cruzadas;
const Max = 16; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
var a: TMatriz;
    n,m,i,j,num: Integer;

function inicio_horizontal(var a: TMatriz; i,j,m: Integer): Boolean;
begin
  inicio_horizontal :=
    ((j = 1) or (a[i,j-1] = -1)) and (j < m) and (a[i,j+1] = 0)
end;

function inicio_vertical(var a: TMatriz; i,j,n: Integer): Boolean;
begin
  inicio_vertical :=
    ((i = 1) or (a[i-1,j] = -1)) and (i < n) and (a[i+1,j] = 0)
end;

begin
read(n,m);
if (n < 1) or (m < 1) or (n > Max) or (m > Max) then exit;
for i := 1 to n do
  for j := 1 to m do read(a[i,j]);
num := 0;
for i := 1 to n do
  for j := 1 to m do
    if a[i,j] = 0 then
      if inicio_horizontal(a,i,j,m) or inicio_vertical(a,i,j,n) then
      begin
        num := num+1;
        a[i,j] := num
      end;
for i := 1 to n do
begin
  for j := 1 to m do
  begin
    if j > 1 then write(' ');
    write(a[i,j])
  end;
  writeln
end
end.
