program Ocorrencias;
const Max = 5; { Capacidade da demonstração. }
type TVetor = array[1..Max] of Integer;
var v,contagem: TVetor; n,i,j,distintos,x: Integer;

function posicao(var v: TVetor; n,x: Integer): Integer;
var i: Integer;
begin
  posicao := 0;
  for i := 1 to n do
    if v[i] = x then
    begin posicao := i; exit end
end;

begin
read(n);
if (n < 0) or (n > Max) then exit;
distintos := 0;
for i := 1 to n do
begin
  read(x);
  j := posicao(v,distintos,x);
  if j = 0 then
  begin
    distintos := distintos + 1; j := distintos;
    v[j] := x; contagem[j] := 0
  end;
  contagem[j] := contagem[j] + 1
end;
writeln(distintos, ' distintos');
for i := 1 to distintos do writeln(v[i], ' ocorre ', contagem[i], ' vez(es)')
end.
