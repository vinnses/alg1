program tabuleiro_com_minas;
const Max = 10; { Dimensao reduzida para o simulador. }
type TMapa = array[1..Max,1..Max] of Integer;
     TPosicao = record
       l,c: Integer;
     end;
     TFila = array[1..Max*Max] of TPosicao;
var campo,estado: TMapa;
    n,m,total,i,j,k,l,c,op,abertos: Integer;
    perdeu: Boolean;

function valida(l,c,n,m: Integer): Boolean;
begin
  valida := (l >= 1) and (l <= n) and (c >= 1) and (c <= m)
end;

function vizinhas(var a: TMapa; l,c,n,m: Integer): Integer;
var i,j,quantas: Integer;
begin
  quantas := 0;
  for i := l-1 to l+1 do
    for j := c-1 to c+1 do
      if valida(i,j,n,m) and (a[i,j] = -1) then quantas := quantas+1;
  vizinhas := quantas
end;

procedure abrir(var a,s: TMapa; n,m,l,c: Integer; var total: Integer);
var fila: TFila;
    inicio,fim,i,j: Integer;
begin
  if s[l,c] <> 0 then exit;
  inicio := 1;
  fim := 1;
  fila[1].l := l;
  fila[1].c := c;
  s[l,c] := 1;
  while inicio <= fim do
  begin
    l := fila[inicio].l;
    c := fila[inicio].c;
    inicio := inicio+1;
    if a[l,c] = 0 then
      for i := l-1 to l+1 do
        for j := c-1 to c+1 do
          if valida(i,j,n,m) and (s[i,j] = 0) and (a[i,j] <> -1) then
          begin
            s[i,j] := 1;
            fim := fim+1;
            fila[fim].l := i;
            fila[fim].c := j
          end
  end;
  total := total+fim
end;

procedure imprimir(var a,s: TMapa; n,m: Integer; perdeu: Boolean);
var i,j: Integer;
begin
  for i := 1 to n do
  begin
    for j := 1 to m do
    begin
      if j > 1 then write(' ');
      if perdeu and (a[i,j] = -1) then write('*')
      else if s[i,j] = 2 then write('F')
      else if s[i,j] = 1 then write(a[i,j])
      else write('.')
    end;
    writeln
  end
end;

begin
  { Leia as dimensoes, o numero de minas e as suas coordenadas.
    Jogadas: 1 linha coluna abre, 2 linha coluna alterna a bandeira.
    Use 0 para terminar antes de abrir todas as casas seguras. }
  read(n,m,total);
  if (n < 1) or (n > Max) or (m < 1) or (m > Max) or
     (total < 0) or (total >= n*m) then exit;
  for i := 1 to n do
    for j := 1 to m do
    begin
      campo[i,j] := 0;
      estado[i,j] := 0
    end;
  for k := 1 to total do
  begin
    read(l,c);
    if not valida(l,c,n,m) or (campo[l,c] = -1) then exit;
    campo[l,c] := -1
  end;
  for i := 1 to n do
    for j := 1 to m do
      if campo[i,j] <> -1 then campo[i,j] := vizinhas(campo,i,j,n,m);
  abertos := 0;
  perdeu := false;
  while (abertos < n*m-total) and not perdeu do
  begin
    read(op);
    if op = 0 then exit;
    read(l,c);
    if valida(l,c,n,m) then
    begin
      if op = 1 then
      begin
        if estado[l,c] = 0 then
          if campo[l,c] = -1 then perdeu := true
          else abrir(campo,estado,n,m,l,c,abertos)
      end
      else if op = 2 then
        if estado[l,c] = 2 then estado[l,c] := 0
        else if estado[l,c] = 0 then estado[l,c] := 2;
      imprimir(campo,estado,n,m,perdeu)
    end
  end;
  if perdeu then writeln('Derrota') else writeln('Vitoria')
end.
