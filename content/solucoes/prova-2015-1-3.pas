program menor_caminho_no_labirinto;
const Max = 16; { Dimensao reduzida para o simulador. }
type TLabirinto = array[1..Max,1..Max] of Integer;
     TCoordenada = record
       l,c: Integer;
     end;
     TFila = array[1..Max*Max] of TCoordenada;
var labirinto: TLabirinto;
    inicio,saida: TCoordenada;
    n,m,i,j: Integer;

function dentro(l,c,n,m: Integer): Boolean;
begin
  dentro := (l >= 1) and (l <= n) and (c >= 1) and (c <= m)
end;

procedure marca_vizinho(var a: TLabirinto; var f: TFila; var fim: Integer;
                        n,m,l,c,distancia: Integer);
begin
  if not dentro(l,c,n,m) or (a[l,c] <> 0) then exit;
  a[l,c] := distancia;
  fim := fim+1;
  f[fim].l := l;
  f[fim].c := c
end;

procedure marcar_distancias(var a: TLabirinto; n,m: Integer; saida: TCoordenada);
var fila: TFila;
    comeco,fim,l,c,passo: Integer;
begin
  comeco := 1;
  fim := 0;
  marca_vizinho(a,fila,fim,n,m,saida.l,saida.c,1);
  while comeco <= fim do
  begin
    l := fila[comeco].l;
    c := fila[comeco].c;
    comeco := comeco+1;
    passo := a[l,c]+1;
    marca_vizinho(a,fila,fim,n,m,l-1,c,passo);
    marca_vizinho(a,fila,fim,n,m,l+1,c,passo);
    marca_vizinho(a,fila,fim,n,m,l,c-1,passo);
    marca_vizinho(a,fila,fim,n,m,l,c+1,passo)
  end
end;

procedure imprimir_menor_caminho(var a: TLabirinto; n,m: Integer; inicio: TCoordenada);
var l,c,alvo: Integer;
begin
  l := inicio.l;
  c := inicio.c;
  if not dentro(l,c,n,m) or (a[l,c] <= 0) then
  begin
    writeln('Sem caminho.');
    exit
  end;
  writeln('Distancia: ',a[l,c]-1);
  while a[l,c] > 1 do
  begin
    writeln(l,' ',c);
    alvo := a[l,c]-1;
    if (l > 1) and (a[l-1,c] = alvo) then l := l-1
    else if (l < n) and (a[l+1,c] = alvo) then l := l+1
    else if (c > 1) and (a[l,c-1] = alvo) then c := c-1
    else if (c < m) and (a[l,c+1] = alvo) then c := c+1
    else exit
  end;
  writeln(l,' ',c)
end;

begin
  read(n,m);
  if (n < 1) or (n > Max) or (m < 1) or (m > Max) then exit;
  read(inicio.l,inicio.c,saida.l,saida.c);
  for i := 1 to n do
    for j := 1 to m do read(labirinto[i,j]);
  marcar_distancias(labirinto,n,m,saida);
  imprimir_menor_caminho(labirinto,n,m,inicio)
end.
