program caca_palavras;
const Max = 16; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
     TVetor = array[1..Max] of Integer;
var a: TMatriz;
    v: TVetor;
    n,m,p,l,c,i,j: Integer;

function busca(var a: TMatriz; n,m: Integer; var palavra: TVetor;
               p,l,c,dl,dc: Integer): Boolean;
var k: Integer;
begin
  busca := false;
  for k := 1 to p do
  begin
    if (l < 1) or (l > n) or (c < 1) or (c > m) then exit;
    if a[l,c] <> palavra[k] then exit;
    l := l+dl; c := c+dc
  end;
  busca := true
end;

function direita(var a: TMatriz; n,m: Integer; var palavra: TVetor;
                p,l,c: Integer): Boolean;
begin
  direita := busca(a,n,m,palavra,p,l,c,0,1)
end;

function esquerda(var a: TMatriz; n,m: Integer; var palavra: TVetor;
                p,l,c: Integer): Boolean;
begin
  esquerda := busca(a,n,m,palavra,p,l,c,0,-1)
end;

function abaixo(var a: TMatriz; n,m: Integer; var palavra: TVetor;
                p,l,c: Integer): Boolean;
begin
  abaixo := busca(a,n,m,palavra,p,l,c,1,0)
end;

function acima(var a: TMatriz; n,m: Integer; var palavra: TVetor;
                p,l,c: Integer): Boolean;
begin
  acima := busca(a,n,m,palavra,p,l,c,-1,0)
end;

begin
  read(n,m);
  if (n < 1) or (m < 1) or (n > Max) or (m > Max) then exit;
  for i := 1 to n do
    for j := 1 to m do read(a[i,j]);
  read(p);
  if (p < 1) or (p > n) or (p > m) then exit;
  for i := 1 to p do read(v[i]);
  read(l,c);
  if direita(a,n,m,v,p,l,c) or esquerda(a,n,m,v,p,l,c) or
     abaixo(a,n,m,v,p,l,c) or acima(a,n,m,v,p,l,c) then writeln('sim')
  else writeln('nao')
end.
