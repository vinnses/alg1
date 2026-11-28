program quantas_divisoes;
var a,b: Integer;

function fatora(a,b: Integer): Integer;
var total: Integer;
begin
  total := 0;
  { O divisor 1 nao altera o dividendo, portanto nao tem contagem finita. }
  if (a > 0) and (b > 1) then
    while a mod b = 0 do
    begin
      a := a div b;
      total := total+1
    end;
  fatora := total
end;

begin
read(a,b);
while (a <> 0) or (b <> 0) do
begin
  if (a <= 0) or (b <= 0) then writeln('Entrada invalida.')
  else if b = 1 then writeln('Ilimitado')
  else writeln(fatora(a,b));
  read(a,b)
end
end.
