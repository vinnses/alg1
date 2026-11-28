program intersecao_retangulos;
const Max = 16; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
     TRetangulo = record
       topo,esquerda,fundo,direita: Integer;
     end;
var a: TMatriz;
    r,s: TRetangulo;
    n,m,i,j: Integer;

procedure ler_retangulo(var r: TRetangulo);
begin
  read(r.topo,r.esquerda,r.fundo,r.direita)
end;

function maior(a,b: Integer): Integer;
begin
  if a > b then maior := a else maior := b
end;

function menor(a,b: Integer): Integer;
begin
  if a < b then menor := a else menor := b
end;

function soma_intersecao(var a: TMatriz; r,s: TRetangulo): Integer;
var i,j,total: Integer;
begin
  total := 0;
  for i := maior(r.topo,s.topo) to menor(r.fundo,s.fundo) do
    for j := maior(r.esquerda,s.esquerda) to menor(r.direita,s.direita) do
      total := total+a[i,j];
  soma_intersecao := total
end;

begin
  read(n,m);
  if (n < 1) or (m < 1) or (n > Max) or (m > Max) then exit;
  for i := 1 to n do
    for j := 1 to m do read(a[i,j]);
  ler_retangulo(r);
  ler_retangulo(s);
  writeln('soma: ',soma_intersecao(a,r,s))
end.
