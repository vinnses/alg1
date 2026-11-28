program distribuicao_salarial;
const Minimo = 450;
type TFaixas = array[1..4] of Integer;
var cont: TFaixas;
    n,i,idade,f: Integer;
    salario: Real;

function faixa(valor: Real): Integer;
begin
  if valor <= 3*Minimo then faixa := 1
  else if valor <= 9*Minimo then faixa := 2
  else if valor <= 20*Minimo then faixa := 3
  else faixa := 4
end;

begin
{ Para testar no simulador, informe a quantidade e cole as linhas do censo.
  As faixas sao continuas: ate 3, ate 9, ate 20 e acima de 20 minimos. }
read(n);
if n < 1 then exit;
for i := 1 to 4 do cont[i] := 0;
for i := 1 to n do
begin
  read(idade,salario);
  f := faixa(salario);
  cont[f] := cont[f]+1
end;
for i := 1 to 4 do writeln((100.0*cont[i]/n):0:2,'%')
end.
