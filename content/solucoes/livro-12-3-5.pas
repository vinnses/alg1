program lista_de_inteiros;
const Max = 24; { Capacidade da demonstracao. }
type TItens = array[1..Max] of Integer;
     TLista = record
       v: TItens;
       n: Integer;
     end;

var a,b,r: TLista;
    x: Integer;

procedure criar(var a: TLista);
begin
  a.n := 0
end;

function tamanho(var a: TLista): Integer;
begin
  tamanho := a.n
end;

function vazia(var a: TLista): Boolean;
begin
  vazia := a.n = 0
end;

function cheia(var a: TLista): Boolean;
begin
  cheia := a.n = Max
end;

function inserir(var a: TLista; p,x: Integer): Boolean;
var i: Integer;
begin
  inserir := false;
  if cheia(a) or (p < 1) or (p > a.n+1) then exit;
  for i := a.n downto p do a.v[i+1] := a.v[i];
  a.v[p] := x;
  a.n := a.n+1;
  inserir := true
end;

function inserir_inicio(var a: TLista; x: Integer): Boolean;
begin
  inserir_inicio := inserir(a,1,x)
end;

function inserir_fim(var a: TLista; x: Integer): Boolean;
begin
  inserir_fim := inserir(a,a.n+1,x)
end;

function consultar(var a: TLista; p: Integer; var x: Integer): Boolean;
begin
  consultar := (p >= 1) and (p <= a.n);
  if (p >= 1) and (p <= a.n) then x := a.v[p]
end;

function remover(var a: TLista; p: Integer; var x: Integer): Boolean;
var i: Integer;
begin
  remover := false;
  if not consultar(a,p,x) then exit;
  for i := p to a.n-1 do a.v[i] := a.v[i+1];
  a.n := a.n-1;
  remover := true
end;

function remover_inicio(var a: TLista; var x: Integer): Boolean;
begin
  remover_inicio := remover(a,1,x)
end;

function remover_fim(var a: TLista; var x: Integer): Boolean;
begin
  remover_fim := remover(a,a.n,x)
end;

procedure copiar(var a,b: TLista);
begin
  b := a
end;

procedure mostrar(var a: TLista);
var i: Integer;
begin
  for i := 1 to a.n do
  begin
    if i > 1 then write(' ');
    write(a.v[i])
  end;
  writeln
end;

procedure mostrar_ordenada(var a: TLista);
var b: TLista;
    i,j,x: Integer;
begin
  copiar(a,b);
  for i := 2 to b.n do
  begin
    j := i-1;
    x := b.v[i];
    while (j > 0) and (b.v[j] > x) do
    begin
      b.v[j+1] := b.v[j];
      j := j-1
    end;
    b.v[j+1] := x
  end;
  mostrar(b)
end;

function fundir(var a,b,r: TLista): Boolean;
var i: Integer;
    c: TLista;
begin
  fundir := false;
  if a.n+b.n > Max then exit;
  copiar(a,c);
  for i := 1 to b.n do
    if not inserir_fim(c,b.v[i]) then exit;
  copiar(c,r);
  fundir := true
end;

function intercalar(var a,b,r: TLista): Boolean;
var i: Integer;
    c: TLista;
begin
  intercalar := false;
  if a.n+b.n > Max then exit;
  criar(c);
  i := 1;
  while (i <= a.n) or (i <= b.n) do
  begin
    if i <= a.n then if not inserir_fim(c,a.v[i]) then exit;
    if i <= b.n then if not inserir_fim(c,b.v[i]) then exit;
    i := i+1
  end;
  copiar(c,r);
  intercalar := true
end;

function ler(var a: TLista): Boolean;
var i,n,x: Integer;
begin
  ler := false;
  criar(a);
  read(n);
  if (n < 0) or (n > Max) then exit;
  for i := 1 to n do
  begin
    read(x);
    if not inserir_fim(a,x) then exit
  end;
  ler := true
end;

begin
  { Cada lista e lida como quantidade seguida dos elementos.
    Depois vem um valor para inserir no inicio da primeira lista. }
  if not ler(a) or not ler(b) then exit;
  read(x);
  if not inserir_inicio(a,x) then exit;
  write('Lista A: '); mostrar(a);
  write('A em ordem: '); mostrar_ordenada(a);
  if fundir(a,b,r) then begin write('Fundidas: '); mostrar(r) end;
  if intercalar(a,b,r) then begin write('Intercaladas: '); mostrar(r) end;
  if remover_fim(a,x) then writeln('Removido: ',x);
  writeln('Tamanho de A: ',tamanho(a))
end.
