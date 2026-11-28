program mesmos_reais_sem_ordenar;
const Max = 100;
type TVetor = array[1..Max] of Real;
type TVistos = array[1..Max] of Boolean;
var a,b: TVetor;
    n,m,i: Integer;

function posicao(var a: TVetor; n: Integer; x: Real; var usado: TVistos): Integer;
var i: Integer;
begin
  posicao := 0;
  for i := 1 to n do
    if (a[i] = x) and not usado[i] then
    begin posicao := i; exit end
end;

function iguais(var a,b: TVetor; n,m: Integer): Boolean;
var i,p: Integer;
    usado: TVistos;
begin
  iguais := false;
  if n <> m then exit;
  for i := 1 to n do usado[i] := false;
  for i := 1 to m do
  begin
    p := posicao(a,n,b[i],usado);
    if p = 0 then exit;
    usado[p] := true
  end;
  iguais := true
end;

begin
  read(n,m);
  if (n < 0) or (n > Max) or (m < 0) or (m > Max) then exit;
  for i := 1 to n do read(a[i]);
  for i := 1 to m do read(b[i]);
  if iguais(a,b,n,m) then writeln('sim') else writeln('nao')
end.
