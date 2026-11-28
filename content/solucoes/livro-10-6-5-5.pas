program gotas_na_janela_2;
const Max = 16; { Dimensao reduzida para o simulador. }
type TJanela = array[1..Max,1..Max] of Integer;
var a,b: TJanela;
    n,m,i,j,t,gotas: Integer;

procedure limpar(var a: TJanela; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do a[i,j] := 0
end;

procedure mostrar(var a: TJanela; n,m,t: Integer);
var i,j: Integer;
begin
  writeln('Tempo ',t);
  for i := 1 to n do
  begin
    for j := 1 to m do
      if a[i,j] > 0 then write('G') else write('.');
    writeln
  end
end;

procedure descer(var a,b: TJanela; n,m: Integer; var gotas: Integer);
var i,j,destino,v: Integer;
begin
  limpar(b,n,m);
  gotas := 0;
  for i := n downto 1 do
    for j := 1 to m do
    begin
      v := a[i,j];
      if v > 0 then
      begin
        destino := i+v;
        if destino <= n then
        begin
          if b[destino,j] = 0 then gotas := gotas+1;
          if v > b[destino,j] then b[destino,j] := v
        end
      end
    end
end;

begin
read(n,m);
if (n < 1) or (n > Max) or (m < 1) or (m > Max) then exit;
limpar(a,n,m);
gotas := 0;
read(i,j);
while (i <> 0) or (j <> 0) do
begin
  if (i >= 1) and (i <= n) and (j >= 1) and (j <= m) and (a[i,j] = 0) then
  begin
    a[i,j] := 1;
    if i = 1 then a[i,j] := 2;
    gotas := gotas+1
  end;
  read(i,j)
end;
t := 0;
mostrar(a,n,m,t);
while gotas > 0 do
begin
  descer(a,b,n,m,gotas);
  a := b;
  t := t+1;
  mostrar(a,n,m,t)
end
end.
