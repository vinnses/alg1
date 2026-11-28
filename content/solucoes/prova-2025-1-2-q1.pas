program SubsequenciaComSoma;
const MAX = 5; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Integer;
var v: TVetor; n,i,j,x: Integer; alvo,soma: Int64;



begin
n := 0; read(x);
while x <> 0 do
begin
  if n = MAX then exit;
  n := n + 1; v[n] := x; read(x)
end;
read(alvo);
for i := 1 to n do
begin
  soma := 0; j := i;
  while (j <= n) and (soma < alvo) do
  begin
    soma := soma + v[j];
    if soma = alvo then
    begin writeln(i, ' ', j); exit end;
    j := j + 1
  end
end;
writeln('NAO')
end.
