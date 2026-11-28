program SomarVizinhos;
const LINHAS = 2; COLUNAS = 2; { Dimensões da amostra no simulador. }
type TMatriz = array[1..LINHAS, 1..COLUNAS] of Integer;
var a,b: TMatriz; n,m,i,j: Integer;

procedure ler(var a: TMatriz; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do read(a[i,j])
end;

function soma_vizinhos(var a: TMatriz; n,m,lin,col: Integer): Integer;
var i,j,soma: Integer;
begin
  soma := 0;
  for i := lin - 1 to lin + 1 do
    for j := col - 1 to col + 1 do
      if (i >= 1) and (i <= n) and (j >= 1) and (j <= m) and
         ((i <> lin) or (j <> col)) then soma := soma + a[i,j];
  soma_vizinhos := soma
end;

begin
read(n, m);
if (n < 1) or (m < 1) or (n > LINHAS) or (m > COLUNAS) then exit;
ler(a, n, m);
for i := 1 to n do
  for j := 1 to m do b[i,j] := soma_vizinhos(a, n, m, i, j);
for i := 1 to n do
begin
  for j := 1 to m do
  begin
    if j > 1 then write(' ');
    write(b[i,j])
  end;
  writeln
end
end.
