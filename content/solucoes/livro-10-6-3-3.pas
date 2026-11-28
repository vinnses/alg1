program QuadradoMagico;
const LINHAS = 3; COLUNAS = 3; { Dimensões da amostra no simulador. }
type TMatriz = array[1..LINHAS, 1..COLUNAS] of Integer;
var a: TMatriz; n: Integer;

procedure ler(var a: TMatriz; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do read(a[i,j])
end;

function magico(var a: TMatriz; n: Integer): Boolean;
var i,j,diagonal,secundaria,somaLinha,somaColuna: Integer;
begin
  diagonal := 0; secundaria := 0;
  for i := 1 to n do
  begin
    diagonal := diagonal + a[i,i];
    secundaria := secundaria + a[i,n - i + 1]
  end;
  magico := false;
  if diagonal <> secundaria then exit;
  for i := 1 to n do
  begin
    somaLinha := 0; somaColuna := 0;
    for j := 1 to n do
    begin
      somaLinha := somaLinha + a[i,j];
      somaColuna := somaColuna + a[j,i]
    end;
    if (somaLinha <> diagonal) or (somaColuna <> diagonal) then exit
  end;
  magico := true
end;

begin
read(n);
if (n < 1) or (n > LINHAS) then exit;
ler(a, n, n);
if magico(a, n) then writeln('sim') else writeln('nao')
end.
