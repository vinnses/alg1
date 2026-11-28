program multiplicacao_por_dobras;
var x,y: Integer;

function produto(a,b: Int64): Int64;
var total: Int64;
    negativo: Boolean;
begin
  negativo := a < 0;
  a := abs(a);
  total := 0;
  while a > 0 do
  begin
    if a mod 2 = 1 then total := total+b;
    a := a div 2;
    if a > 0 then b := b*2
  end;
  if negativo then total := -total;
  produto := total
end;

begin
  read(x,y);
  writeln(produto(x,y))
end.
