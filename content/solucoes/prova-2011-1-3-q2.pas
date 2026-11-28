program logotipos_em_quadros;
const Max = 16; { Dimensao reduzida para o simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
var a,padrao: TMatriz;
    x,y,k,n,m,caso,total,t,i,j: Integer;

procedure ler(var a: TMatriz; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do read(a[i,j])
end;

function coincide(var a,p: TMatriz; l,c,n,m: Integer): Boolean;
var i,j: Integer;
begin
  coincide := false;
  for i := 1 to n do
    for j := 1 to m do
      if a[l+i-1,c+j-1] <> p[i,j] then exit;
  coincide := true
end;

begin
caso := 0;
read(x,y);
while (x <> 0) or (y <> 0) do
begin
  if (x < 1) or (x > Max) or (y < 1) or (y > Max) then exit;
  ler(padrao,x,y);
  read(k,n,m);
  if (n < 1) or (n > Max) or (m < 1) or (m > Max) then exit;
  total := 0;
  for t := 1 to k do
  begin
    ler(a,n,m);
    for i := 1 to n-x+1 do
      for j := 1 to m-y+1 do
        if coincide(a,padrao,i,j,x,y) then total := total+1
  end;
  caso := caso+1;
  writeln('Logotipo ',caso);
  writeln(total);
  writeln;
  read(x,y)
end
end.
