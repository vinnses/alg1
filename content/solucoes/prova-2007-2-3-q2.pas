program soma_com_a_transposta;
const Max = 16; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
var a,b: TMatriz;
    n: Integer;

procedure ler(var a: TMatriz; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do read(a[i,j])
end;

function corresponde(var a,b: TMatriz; n: Integer): Boolean;
var i,j: Integer;
begin
  corresponde := false;
  for i := 1 to n do
    for j := 1 to n do
      if b[i,j] <> a[i,j]+a[j,i] then exit;
  corresponde := true
end;

begin
  read(n);
  if (n < 1) or (n > Max) then exit;
  ler(a,n,n);
  ler(b,n,n);
  if corresponde(a,b,n) then writeln('sim') else writeln('nao')
end.
