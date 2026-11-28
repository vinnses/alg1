program MaiorSubmatrizDeUns;
const MAX = 6; { Capacidade escolhida para a matriz da amostra da prova. }
type TMatriz = array[1..MAX, 1..MAX] of Integer;

var matriz: TMatriz;
    n, primeiraLinha, primeiraColuna, ultimaLinha, ultimaColuna: Integer;

procedure ler_matriz(var m: TMatriz; n: Integer);
var linha, coluna: Integer;
begin
  for linha := 1 to n do
    for coluna := 1 to n do read(m[linha, coluna])
end;

function toda_de_uns(var m: TMatriz; linha, coluna, lado: Integer): Boolean;
var i, j: Integer;
begin
  toda_de_uns := false;
  for i := linha to linha + lado - 1 do
    for j := coluna to coluna + lado - 1 do
      if m[i, j] <> 1 then exit;
  toda_de_uns := true
end;

procedure procurar_maior(var m: TMatriz; n: Integer;
                         var a, b, x, y: Integer);
var lado, linha, coluna, limite: Integer;
    encontrou: Boolean;
begin
  a := 0; b := 0; x := 0; y := 0;
  lado := 1;
  encontrou := true;
  while (lado <= n) and encontrou do
  begin
    encontrou := false;
    limite := n - lado + 1;
    for linha := 1 to limite do
      for coluna := 1 to limite do
        if toda_de_uns(m, linha, coluna, lado) then
        begin
          { Em caso de empate, conserva o primeiro desta ordem. }
          if not encontrou then
          begin
            a := linha;
            b := coluna;
            x := linha + lado - 1;
            y := coluna + lado - 1
          end;
          encontrou := true
        end;
    { Se nenhum quadrado deste lado existe, nenhum maior pode existir. }
    lado := lado + 1
  end
end;

begin
  read(n);
  if (n < 1) or (n > MAX) then
  begin
    writeln('Dimensão fora da capacidade desta demonstração.');
    exit
  end;
  ler_matriz(matriz, n);
  procurar_maior(matriz, n, primeiraLinha, primeiraColuna, ultimaLinha, ultimaColuna);
  if primeiraLinha = 0 then writeln('Sem submatriz de uns.')
  else writeln('(', primeiraLinha, ',', primeiraColuna, ') (',
               ultimaLinha, ',', ultimaColuna, ')')
end.
