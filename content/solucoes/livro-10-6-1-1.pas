program Transposta;
const LINHAS = 3; COLUNAS = 3; { Dimensões da amostra no simulador. }
type TMatriz = array[1..LINHAS, 1..COLUNAS] of Integer;
var a,b: TMatriz; n,m,p,q: Integer;

procedure ler(var a: TMatriz; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do read(a[i,j])
end;

function transposta(var a,b: TMatriz; n,m: Integer): Boolean;
var i,j: Integer;
begin
  transposta := false;
  for i := 1 to n do
    for j := 1 to m do
      if a[i,j] <> b[j,i] then exit;
  transposta := true
end;

begin
read(n, m);
if (n < 1) or (m < 1) or (n > LINHAS) or (m > COLUNAS) then exit;
ler(a, n, m);
read(p, q);
if (p < 1) or (q < 1) or (p > LINHAS) or (q > COLUNAS) then exit;
ler(b, p, q);
if (p = m) and (q = n) and transposta(a, b, n, m) then writeln('sim')
else writeln('nao')
end.
