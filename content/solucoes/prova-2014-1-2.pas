program vetor_arrumado;
const Max = 128; { Capacidade da demonstracao no simulador. }
type TVetor = array[1..Max] of Real;
var v: TVetor;
    n,j: Integer;

procedure ler(var a: TVetor; n: Integer);
var i: Integer;
begin
  for i := 1 to n do read(a[i])
end;

function separador(var a: TVetor; n: Integer): Integer;
var j,k: Integer;
    maior_ate_aqui: Real;
begin
  maior_ate_aqui := a[1];
  separador := 0;
  for j := 1 to n do
    if a[j] >= maior_ate_aqui then
    begin
      maior_ate_aqui := a[j];
      k := j+1;
      while (k <= n) and (a[k] > a[j]) do k := k+1;
      if k > n then
      begin
        separador := j;
        exit
      end
    end
end;

begin
  read(n);
  if (n < 1) or (n > Max) then exit;
  ler(v,n);
  j := separador(v,n);
  if j = 0 then writeln('o vetor nao esta arrumado')
  else writeln(j)
end.
