program FileirasDeSensores;
const LINHAS = 3; COLUNAS = 4; { Dimensões da amostra no simulador. }
type TMatriz = array[1..LINHAS, 1..COLUNAS] of Integer;
var a: TMatriz;

procedure ler(var a: TMatriz; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do read(a[i,j])
end;

function livres(var a: TMatriz): Integer;
var i,j,quantidade: Integer;
    vazia: Boolean;
begin
  quantidade := 0;
  for i := 1 to LINHAS do
  begin
    vazia := true;
    for j := 1 to COLUNAS do
      if a[i,j] <> 0 then vazia := false;
    if vazia then quantidade := quantidade + 1
  end;
  livres := quantidade
end;

begin
ler(a, LINHAS, COLUNAS);
writeln(livres(a))
end.
