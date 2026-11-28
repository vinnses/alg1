program geracoes_celulares;
const Max = 12; { Limite de dimensao no simulador. }
type TGeracao = array[1..Max,1..Max] of Integer;
var a,b: TGeracao;
    n,m,g,t,i,j: Integer;

function vizinhos(var origem: TGeracao; l,c,n,m: Integer): Integer;
var i,j,soma: Integer;
begin
  soma := 0;
  for i := l-1 to l+1 do
    for j := c-1 to c+1 do
      if ((i <> l) or (j <> c)) and
         (i >= 1) and (i <= n) and (j >= 1) and (j <= m) then soma := soma+origem[i,j];
  vizinhos := soma
end;

procedure evoluir(var origem,destino: TGeracao; n,m: Integer);
var i,j,c: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do
    begin
      c := vizinhos(origem,i,j,n,m);
      if (c = 3) or ((c = 2) and (origem[i,j] = 1)) then destino[i,j] := 1
      else destino[i,j] := 0
    end
end;

procedure mostrar(var a: TGeracao; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
  begin
    for j := 1 to m do
    begin
      if j > 1 then write(' ');
      write(a[i,j])
    end;
    writeln
  end
end;

begin
  { No Playground, leia as dimensoes pela entrada, como os demais dados. }
  read(n,m,g);
  if (n < 1) or (n > Max) or (m < 1) or (m > Max) or (g < 0) then exit;
  for i := 1 to n do
    for j := 1 to m do read(a[i,j]);
  mostrar(a,n,m);
  for t := 1 to g do
  begin
    writeln;
    if t mod 2 = 1 then
    begin
      evoluir(a,b,n,m);
      mostrar(b,n,m)
    end
    else
    begin
      evoluir(b,a,n,m);
      mostrar(a,n,m)
    end
  end
end.
