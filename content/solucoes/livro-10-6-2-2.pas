program SolucaoLinear;
const LINHAS = 2; COLUNAS = 2; { Dimensões da amostra no simulador. }
type TMatriz = array[1..LINHAS, 1..COLUNAS] of Real;
var a: TMatriz; x,y: array[1..LINHAS] of Real; n,i,j: Integer; soma: Real;

procedure ler(var a: TMatriz; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do read(a[i,j])
end;

begin
read(n);
if (n < 1) or (n > LINHAS) then exit;
ler(a, n, n);
for i := 1 to n do read(y[i]);
for i := 1 to n do read(x[i]);
for i := 1 to n do
begin
  soma := 0;
  for j := 1 to n do soma := soma + a[i,j] * x[j];
  if abs(soma - y[i]) > 0.000001 then
  begin writeln('nao'); exit end
end;
writeln('sim')
end.
