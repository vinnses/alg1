program transposta_da_transposta;
const Max = 16; { Dimensao reduzida para o simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
var a,b: TMatriz;
    n,m,p,q,i,j: Integer;

function ler(var a: TMatriz; var n,m: Integer): Boolean;
var i,j: Integer;
begin
  ler := false;
  read(n,m);
  if (n < 1) or (n > Max) or (m < 1) or (m > Max) then exit;
  for i := 1 to n do
    for j := 1 to m do read(a[i,j]);
  ler := true
end;

function transpostas(var a,b: TMatriz; n,m,p,q: Integer): Boolean;
var i,j: Integer;
begin
  transpostas := false;
  if (n <> q) or (m <> p) then exit;
  for i := 1 to n do
    for j := 1 to m do
      if a[i,j] <> b[j,i] then exit;
  transpostas := true
end;

begin
if not ler(a,n,m) or not ler(b,p,q) then exit;
if not transpostas(a,b,n,m,p,q) then exit;
for i := 1 to q do
begin
  for j := 1 to p do
  begin
    if j > 1 then write(' ');
    write(b[j,i])
  end;
  writeln
end
end.
