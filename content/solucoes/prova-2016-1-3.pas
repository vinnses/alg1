program componentes_atingidos;
const Max = 16; { Dimensao reduzida para o simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
     TContagem = array[1..Max*Max] of Integer;
var mapa: TMatriz;
    restantes: TContagem;
    n,m,i,j,k,l,c,id,total,destruidos: Integer;

procedure ler_tabuleiro(var a: TMatriz; n,m: Integer);
var i,j: Integer;
    x: Char;
begin
  for i := 1 to n do
  begin
    for j := 1 to m do
    begin
      read(x);
      if x = '#' then a[i,j] := -1 else a[i,j] := 0
    end;
    readln
  end
end;

procedure marcar(var a: TMatriz; n,m,l,c,id: Integer; var tamanho: Integer);
begin
  if (l < 1) or (l > n) or (c < 1) or (c > m) then exit;
  if a[l,c] <> -1 then exit;
  a[l,c] := id;
  tamanho := tamanho+1;
  marcar(a,n,m,l-1,c,id,tamanho);
  marcar(a,n,m,l+1,c,id,tamanho);
  marcar(a,n,m,l,c-1,id,tamanho);
  marcar(a,n,m,l,c+1,id,tamanho)
end;

begin
readln(n,m);
if (n < 1) or (n > Max) or (m < 1) or (m > Max) then exit;
ler_tabuleiro(mapa,n,m);
total := 0;
for i := 1 to n do
  for j := 1 to m do
    if mapa[i,j] = -1 then
    begin
      total := total+1;
      restantes[total] := 0;
      marcar(mapa,n,m,i,j,total,restantes[total])
    end;
destruidos := 0;
read(k);
for i := 1 to k do
begin
  read(l,c);
  if (l >= 1) and (l <= n) and (c >= 1) and (c <= m) then
  begin
    id := mapa[l,c];
    if id > 0 then
    begin
      mapa[l,c] := 0;
      restantes[id] := restantes[id]-1;
      if restantes[id] = 0 then destruidos := destruidos+1
    end
  end
end;
writeln(destruidos)
end.
