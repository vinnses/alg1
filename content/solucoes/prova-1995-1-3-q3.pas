program multiplicacao_pela_tabela;
var a,b: Real;

{ A tabela da prova divide o primeiro fator e dobra o segundo.
  O primeiro fator precisa de parte inteira para testar paridade. }
function multiplicar(a,b: Real): Real;
var x: Int64;
    r: Real;
begin
  x := trunc(abs(a));
  r := 0;
  while x > 0 do
  begin
    if x mod 2 = 1 then r := r+b;
    x := x div 2;
    if x > 0 then b := 2*b
  end;
  if a < 0 then r := -r;
  multiplicar := r
end;

begin
  read(a,b);
  writeln(multiplicar(a,b):0:2)
end.
