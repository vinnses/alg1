program ajuste_circular_de_imagem;
const Max = 16; { Dimensao reduzida para o simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
var a: TMatriz;
    n,m,x,y,dc,dl,caso: Integer;

procedure ler(var a: TMatriz; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do read(a[i,j])
end;

function circular(i,n: Integer): Integer;
begin
  circular := ((i mod n)+n) mod n
end;

procedure mostrar(var a: TMatriz; n,m,dl,dc: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
  begin
    for j := 1 to m do
    begin
      if j > 1 then write(' ');
      write(a[1+circular(i-1-dl,n),1+circular(j-1-dc,m)])
    end;
    writeln
  end
end;

begin
caso := 0;
read(n,m);
while (n <> 0) or (m <> 0) do
begin
  if (n < 1) or (n > Max) or (m < 1) or (m > Max) then exit;
  ler(a,n,m);
  dc := 0; dl := 0;
  read(x,y);
  while (x <> 0) or (y <> 0) do
  begin
    dc := circular(dc+x mod m,m);
    dl := circular(dl-y mod n,n);
    read(x,y)
  end;
  caso := caso+1;
  writeln('Teste ',caso);
  mostrar(a,n,m,dl,dc);
  writeln;
  read(n,m)
end
end.
