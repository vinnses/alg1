program substitui_primeira_palavra;
const Max = 120; { Capacidade da demonstracao. }
type TTexto = array[1..Max] of Char;

var a,b,c: TTexto;
    n,m,k,i: Integer;

procedure ler(var a: TTexto; n: Integer);
var i: Integer;
begin
  for i := 1 to n do read(a[i]);
  readln
end;

function igual(var a,b: TTexto; inicio,n: Integer): Boolean;
var i: Integer;
begin
  igual := false;
  for i := 1 to n do
    if a[inicio+i-1] <> b[i] then exit;
  igual := true
end;

function procurar(var a,b: TTexto; n,m,inicio: Integer): Integer;
var i: Integer;
begin
  procurar := 0;
  if (inicio < 1) or (m < 1) then exit;
  for i := inicio to n-m+1 do
    if igual(a,b,i,m) then
    begin
      procurar := i;
      exit
    end
end;

function substituir(var a,b,c: TTexto; var n: Integer; m,k: Integer): Boolean;
var i,p,delta: Integer;
begin
  substituir := false;
  p := procurar(a,b,n,m,1);
  delta := k-m;
  if (p = 0) or (n+delta > Max) then exit;
  if delta > 0 then
    for i := n downto p+m do a[i+delta] := a[i]
  else if delta < 0 then
    for i := p+m to n do a[i+delta] := a[i];
  for i := 1 to k do a[p+i-1] := c[i];
  n := n+delta;
  substituir := true
end;

begin
readln(n,m,k);
if (n < 0) or (n > Max) or (m < 1) or (m > Max) or (k < 0) or (k > Max) then exit;
ler(a,n); ler(b,m); ler(c,k);
if substituir(a,b,c,n,m,k) then
begin
  for i := 1 to n do write(a[i]);
  writeln
end
else writeln('Nao foi possivel substituir.')
end.
