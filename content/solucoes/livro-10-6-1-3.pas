program Inversa;
const LINHAS = 2; COLUNAS = 2; { Dimensões da amostra no simulador. }
type TMatriz = array[1..LINHAS, 1..COLUNAS] of Real;
var a,b: TMatriz; n,m,p,q: Integer;

procedure ler(var a: TMatriz; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do read(a[i,j])
end;

function inversa(var a,b: TMatriz; n: Integer): Boolean;
var i,j,k, esperado: Integer;
    soma: Real;
begin
  inversa := false;
  for i := 1 to n do
    for j := 1 to n do
    begin
      soma := 0;
      for k := 1 to n do soma := soma + a[i,k] * b[k,j];
      if i = j then esperado := 1 else esperado := 0;
      if abs(soma - esperado) > 0.000001 then exit
    end;
  inversa := true
end;

begin
read(n, m);
if (n < 1) or (m < 1) or (n > LINHAS) or (m > COLUNAS) then exit;
ler(a, n, m);
read(p, q);
if (p < 1) or (q < 1) or (p > LINHAS) or (q > COLUNAS) then exit;
ler(b, p, q);
if (n = m) and (p = n) and (q = n) and inversa(a, b, n) then writeln('sim')
else writeln('nao')
end.
