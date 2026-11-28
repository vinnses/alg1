program bilhetes_premiados;
const Max = 24; { Capacidade da demonstracao. }
type TItens = array[1..Max] of Integer;
     TLista = record
       v: TItens;
       n: Integer;
     end;

var sorteio,bilhete: TLista;
    total,i,acertos,premiados: Integer;

procedure criar(var a: TLista);
begin
  a.n := 0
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

function inserir_fim(var a: TLista; x: Integer): Boolean;
begin
  inserir_fim := inserir(a,a.n+1,x)
end;

function consultar(var a: TLista; p: Integer; var x: Integer): Boolean;
begin
  consultar := (p >= 1) and (p <= a.n);
  if (p >= 1) and (p <= a.n) then x := a.v[p]
end;


function ler(var a: TLista; n: Integer): Boolean;
var i,x: Integer;
begin
  ler := false;
  criar(a);
  if (n < 6) or (n > Max) then exit;
  for i := 1 to n do
  begin
    read(x);
    if not inserir_fim(a,x) then exit
  end;
  ler := true
end;

function contem(var a: TLista; x: Integer): Boolean;
var i,valor: Integer;
begin
  i := 1;
  contem := false;
  while consultar(a,i,valor) do
  begin
    if valor = x then
    begin contem := true; exit end;
    i := i+1
  end
end;

function contar(var sorteio,bilhete: TLista): Integer;
var i,x,total: Integer;
begin
  total := 0; i := 1;
  while consultar(sorteio,i,x) do
  begin
    if contem(bilhete,x) then total := total+1;
    i := i+1
  end;
  contar := total
end;

begin
{ Leia os seis numeros sorteados, a quantidade de bilhetes e,
  para cada bilhete, a quantidade de numeros seguida dos numeros.
  O exemplo considera premios de quatro, cinco e seis acertos. }
if not ler(sorteio,6) then exit;
read(total);
premiados := 0;
for i := 1 to total do
begin
  read(acertos);
  if not ler(bilhete,acertos) then exit;
  acertos := contar(sorteio,bilhete);
  if acertos >= 4 then
  begin
    writeln('Bilhete ',i,': ',acertos,' acertos');
    premiados := premiados+1
  end
end;
if premiados = 0 then writeln('Nenhum bilhete premiado.')
end.
