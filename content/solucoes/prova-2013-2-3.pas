program compactacao_de_colunas;
const Max = 15;
type TMatriz = array[1..Max,1..Max] of Integer;
var a: TMatriz;
    n,i,j: Integer;

function limpar_linhas(var a: TMatriz; n: Integer): Boolean;
var i,j: Integer;
begin
  limpar_linhas := false;
  for i := 1 to n do
  begin
    j := 1;
    while (j <= n) and (a[i,j] = 1) do j := j+1;
    if j > n then
    begin
      limpar_linhas := true;
      for j := 1 to n do a[i,j] := 0
    end
  end
end;

procedure compactar(var a: TMatriz; n: Integer);
var c,l,d: Integer;
begin
  for c := 1 to n do
  begin
    d := n;
    for l := n downto 1 do
      if a[l,c] = 1 then
      begin
        if d <> l then
        begin a[d,c] := 1; a[l,c] := 0 end;
        d := d-1
      end
  end
end;

procedure mostrar(var a: TMatriz; n: Integer);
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
for i := 1 to n do
  for j := 1 to n do read(a[i,j]);
if limpar_linhas(a,n) then
begin
  mostrar(a,n);
  repeat
    compactar(a,n);
    writeln;
    mostrar(a,n)
  until not limpar_linhas(a,n)
end
else
begin
  mostrar(a,n);
  writeln;
  mostrar(a,n)
end
end.
