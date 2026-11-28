program MatrizPermutacao;
const LINHAS = 3; COLUNAS = 3; { Dimensões da amostra no simulador. }
type TMatriz = array[1..LINHAS, 1..COLUNAS] of Integer;
var a: TMatriz; n: Integer;

procedure ler(var a: TMatriz; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do read(a[i,j])
end;

function permutacao(var a: TMatriz; n: Integer): Boolean;
var i,j,somaLinha,somaColuna: Integer;
begin
  permutacao := false;
  for i := 1 to n do
  begin
    somaLinha := 0; somaColuna := 0;
    for j := 1 to n do
    begin
      if (a[i,j] <> 0) and (a[i,j] <> 1) then exit;
      somaLinha := somaLinha + a[i,j];
      somaColuna := somaColuna + a[j,i]
    end;
    if (somaLinha <> 1) or (somaColuna <> 1) then exit
  end;
  permutacao := true
end;

begin
read(n);
if (n < 1) or (n > LINHAS) then exit;
ler(a, n, n);
if permutacao(a, n) then writeln('sim') else writeln('nao')
end.
