program operacoes_de_conjunto;
const Max = 64; { Capacidade da demonstracao. }
type TItens = array[1..Max] of Integer;
     TConjunto = record
       tam: Integer;
       v: TItens;
     end;

var a,b,r: TConjunto;

procedure inicializar(var c: TConjunto);
begin
  c.tam := 0
end;

function cardinalidade(var c: TConjunto): Integer;
begin
  cardinalidade := c.tam
end;

function vazio(var c: TConjunto): Boolean;
begin
  vazio := c.tam = 0
end;

function posicao(x: Integer; var c: TConjunto): Integer;
var i: Integer;
begin
  i := 1;
  while (i <= c.tam) and (c.v[i] <> x) do i := i+1;
  if i > c.tam then posicao := 0 else posicao := i
end;

function pertence(x: Integer; var c: TConjunto): Boolean;
begin
  pertence := posicao(x,c) <> 0
end;

procedure insere(x: Integer; var c: TConjunto);
begin
  if (c.tam < Max) and not pertence(x,c) then
  begin
    c.tam := c.tam+1;
    c.v[c.tam] := x
  end
end;

procedure remove(x: Integer; var c: TConjunto);
var p,i: Integer;
begin
  p := posicao(x,c);
  if p > 0 then
  begin
    for i := p to c.tam-1 do c.v[i] := c.v[i+1];
    c.tam := c.tam-1
  end
end;

function contido(var a,b: TConjunto): Boolean;
var i: Integer;
begin
  contido := false;
  for i := 1 to a.tam do
    if not pertence(a.v[i],b) then exit;
  contido := true
end;

procedure uniao(var a,b,r: TConjunto);
var i: Integer;
begin
  r := a;
  for i := 1 to b.tam do insere(b.v[i],r)
end;

procedure intersecao(var a,b,r: TConjunto);
var i: Integer;
begin
  inicializar(r);
  for i := 1 to a.tam do
    if pertence(a.v[i],b) then insere(a.v[i],r)
end;

procedure diferenca(var a,b,r: TConjunto);
var i: Integer;
begin
  inicializar(r);
  for i := 1 to a.tam do
    if not pertence(a.v[i],b) then insere(a.v[i],r)
end;

procedure mostrar(var c: TConjunto);
var i: Integer;
begin
  for i := 1 to c.tam do
  begin
    if i > 1 then write(' ');
    write(c.v[i])
  end;
  writeln
end;

procedure ler(var c: TConjunto);
var i,n,x: Integer;
begin
  inicializar(c);
  read(n);
  for i := 1 to n do
  begin
    read(x);
    insere(x,c)
  end
end;

begin
  ler(a); ler(b);
  uniao(a,b,r);
  write('Uniao: '); mostrar(r);
  intersecao(a,b,r);
  write('Intersecao: '); mostrar(r);
  diferenca(a,b,r);
  write('Diferenca: '); mostrar(r);
  if contido(a,b) then writeln('A esta contido em B')
  else writeln('A nao esta contido em B');
  if not vazio(a) then remove(a.v[1],a);
  writeln('Tamanho de A apos remocao: ',cardinalidade(a))
end.
