program LinhasColunasNulas;
const LINHAS = 4; COLUNAS = 4; { Dimensões da amostra no simulador. }
type TMatriz = array[1..LINHAS, 1..COLUNAS] of Integer;
var a: TMatriz; n,m,i,j,nl,nc: Integer; nula: Boolean;

procedure ler(var a: TMatriz; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do read(a[i,j])
end;

begin
read(n, m);
if (n < 1) or (m < 1) or (n > LINHAS) or (m > COLUNAS) then exit;
ler(a, n, m);
nl := 0; nc := 0;
for i := 1 to n do
begin
  nula := true;
  for j := 1 to m do
    if a[i,j] <> 0 then nula := false;
  if nula then nl := nl + 1
end;
for j := 1 to m do
begin
  nula := true;
  for i := 1 to n do
    if a[i,j] <> 0 then nula := false;
  if nula then nc := nc + 1
end;
writeln(nl, ' ', nc)
end.
