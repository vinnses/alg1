program RazaoAbsoluta;
{ O enunciado pede valor absoluto. O sinal negativo na tabela nao entra no resultado. }
const Max = 4; { Capacidade da demonstração. }
type TVetor = array[1..Max] of Real;
var v: TVetor; n,i: Integer; positivas,negativas: Real;

begin
  read(n);
  if (n < 0) or (n > Max) then exit;
  if n = 0 then
  begin writeln('vetor vazio'); exit end;
  for i := 1 to n do read(v[i]);
  positivas := 0; negativas := 0;
  for i := 1 to n do
    if v[i] > 0 then positivas := positivas + v[i]
    else negativas := negativas + v[i];
  if negativas = 0 then writeln('divisao por zero')
  else writeln(abs(positivas / negativas):0:2)
end.
