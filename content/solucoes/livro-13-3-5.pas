program inundacao_automatica;
const Max = 8; { Dimensao reduzida para o simulador. }
      Cores = 5;
type TMatriz = array[1..Max,1..Max] of Integer;
     TPosicao = record
       l,c: Integer;
     end;
     TFila = array[1..Max*Max] of TPosicao;
var a: TMatriz;
    n,m,i,j,cor,jogadas: Integer;

function inundar(var a: TMatriz; n,m,origem,nova: Integer): Integer;
var fila: TFila;
    inicio,fim,i,j,l,c: Integer;
begin
  inundar := 0;
  if origem = nova then exit;
  inicio := 1; fim := 1;
  fila[1].l := 1; fila[1].c := 1;
  a[1,1] := nova;
  while inicio <= fim do
  begin
    l := fila[inicio].l;
    c := fila[inicio].c;
    inicio := inicio+1;
    for i := l-1 to l+1 do
      for j := c-1 to c+1 do
        if (abs(i-l)+abs(j-c) = 1) and
           (i >= 1) and (i <= n) and (j >= 1) and (j <= m) and
           (a[i,j] = origem) then
        begin
          a[i,j] := nova;
          fim := fim+1;
          fila[fim].l := i;
          fila[fim].c := j
        end
  end;
  inundar := fim
end;

function escolhe_cor(var a: TMatriz; n,m: Integer): Integer;
var b: TMatriz;
    atual,c,regiao,alcance,melhor: Integer;
begin
  atual := a[1,1];
  b := a;
  regiao := inundar(b,n,m,atual,0);
  escolhe_cor := 0;
  if regiao = n*m then exit;
  melhor := regiao;
  for c := 1 to Cores do
    if c <> atual then
    begin
      b := a;
      alcance := inundar(b,n,m,atual,c);
      alcance := inundar(b,n,m,c,0);
      if alcance > melhor then
      begin
        escolhe_cor := c;
        melhor := alcance
      end
    end
end;

procedure imprimir(var a: TMatriz; n,m: Integer);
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
  { A estrategia simula cada cor e escolhe a que mais aumenta a
    regiao conectada ao canto superior esquerdo. Empates usam a menor cor. }
  read(n,m);
  if (n < 1) or (n > Max) or (m < 1) or (m > Max) then exit;
  for i := 1 to n do
    for j := 1 to m do
    begin
      read(a[i,j]);
      if (a[i,j] < 1) or (a[i,j] > Cores) then exit
    end;
  imprimir(a,n,m);
  jogadas := 0;
  cor := escolhe_cor(a,n,m);
  while cor <> 0 do
  begin
    if inundar(a,n,m,a[1,1],cor) = 0 then exit;
    jogadas := jogadas+1;
    writeln('Cor ',cor);
    imprimir(a,n,m);
    cor := escolhe_cor(a,n,m)
  end;
  writeln('Jogadas: ',jogadas)
end.
