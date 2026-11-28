program rotacoes_circulares;
const Max = 16; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
var a: TMatriz;
    n,m,i: Integer;
    tudo: Boolean;

procedure le_matriz(var a: TMatriz; linhas,colunas: Integer);
var i,j: Integer;
begin
  for i := 1 to linhas do
    for j := 1 to colunas do read(a[i,j])
end;

function rotacao(var a: TMatriz; linha,colunas: Integer): Boolean;
var deslocamento,k,origem: Integer;
begin
  rotacao := false;
  for deslocamento := 0 to colunas-1 do
  begin
    k := 1;
    origem := 1+deslocamento;
    while (k <= colunas) and (a[linha,k] = a[1,origem]) do
    begin
      k := k+1;
      origem := origem mod colunas+1
    end;
    if k > colunas then
    begin
      rotacao := true;
      exit
    end
  end
end;

begin
  read(n,m);
  if (n < 1) or (m < 1) or (n > Max) or (m > Max) then exit;
  le_matriz(a,n,m);
  tudo := true;
  for i := 2 to n do
    if not rotacao(a,i,m) then
    begin
      if not tudo then write(' ');
      write(i);
      tudo := false
    end;
  if tudo then writeln('Matriz com linhas em rotacao circular')
  else writeln(' : linhas que nao sao rotacoes circulares')
end.
