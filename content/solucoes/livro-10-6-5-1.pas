program OrdenarDatas;
const LINHAS = 5; COLUNAS = 3; { Dimensões da amostra no simulador. }
type TMatriz = array[1..LINHAS, 1..COLUNAS] of Integer;
var a: TMatriz; n,i,j,k,p,tmp: Integer;

procedure ler(var a: TMatriz; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do read(a[i,j])
end;

function anterior(var a: TMatriz; i,j: Integer): Boolean;
begin
  if a[i,3] <> a[j,3] then anterior := a[i,3] < a[j,3]
  else if a[i,2] <> a[j,2] then anterior := a[i,2] < a[j,2]
  else anterior := a[i,1] < a[j,1]
end;

begin
read(n);
if (n < 1) or (n > LINHAS) then exit;
ler(a, n, COLUNAS);
for i := 1 to n - 1 do
begin
  p := i;
  for j := i + 1 to n do
    if anterior(a, j, p) then p := j;
  for k := 1 to COLUNAS do
  begin
    tmp := a[i,k]; a[i,k] := a[p,k]; a[p,k] := tmp
  end
end;
for i := 1 to n do writeln(a[i,1], ' ', a[i,2], ' ', a[i,3])
end.
