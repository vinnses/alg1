program resultado_da_execucao;
var a,b: Integer;
    c: Real;

function f1(n1: Integer; var n2: Integer): Real;
var c: Real;
begin
  while n1 < n2 do n1 := n1+4;
  n2 := n2+245 div 10;
  c := n2/n1;
  f1 := c
end;

procedure p1(var a: Integer; var b: Real);
var c: Integer;
begin
  c := a+2;
  b := f1(8,c);
  if a < b then a := round(b)
  else a := a-5
end;

begin
  a := 10;
  b := 20;
  c := 1.5;
  { Formato explicito para mostrar os valores reais nos dois motores. }
  writeln(f1(a,b):0:2,' ',a,' ',b);
  p1(a,c);
  writeln(a,' ',c:0:2)
end.
