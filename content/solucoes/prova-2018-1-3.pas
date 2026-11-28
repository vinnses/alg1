program inverte_cor_se_existe_x;
const Max = 16; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
var a: TMatriz;
    n,l,c,t: Integer;
    achou: Boolean;

procedure ler_matriz(var a: TMatriz; n: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to n do read(a[i,j])
end;

function achar_X(var a: TMatriz; n,linIni,colIni,tam: Integer): Boolean;
var k,centro: Integer;
begin
  achar_X := false;
  if (tam < 2) or (linIni < 1) or (colIni < 1) or
     (linIni+tam-1 > n) or (colIni+tam-1 > n) then exit;
  centro := a[linIni,colIni];
  for k := 0 to tam-1 do
    if (a[linIni+k,colIni+k] <> centro) or
       (a[linIni+k,colIni+tam-1-k] <> centro) then exit;
  achar_X := true
end;

procedure inverte_cor(var a: TMatriz; n: Integer);
var i,j,maior: Integer;
begin
  maior := a[1,1];
  for i := 1 to n do
    for j := 1 to n do
      if a[i,j] > maior then maior := a[i,j];
  for i := 1 to n do
    for j := 1 to n do a[i,j] := maior-a[i,j]
end;

procedure imprimir_matriz(var a: TMatriz; n: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
  begin
    for j := 1 to n do
    begin
      if j > 1 then write(' ');
      write(a[i,j])
    end;
    writeln
  end
end;

begin
read(n);
if (n < 1) or (n > Max) then exit;
ler_matriz(a,n);
achou := false;
t := 2;
while (t <= n) and not achou do
begin
  l := 1;
  while (l <= n-t+1) and not achou do
  begin
    c := 1;
    while (c <= n-t+1) and not achou do
    begin
      achou := achar_X(a,n,l,c,t);
      c := c+1
    end;
    l := l+1
  end;
  t := t+1
end;
if achou then inverte_cor(a,n);
imprimir_matriz(a,n)
end.
