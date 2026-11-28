program media_dos_digitos;
var x: Integer;
    numero: Int64;
    total,n: Integer;

begin
  read(x);
  numero := x;
  if numero < 0 then numero := -numero;
  total := 0; n := 0;
  repeat
    total := total+numero mod 10;
    n := n+1;
    numero := numero div 10
  until numero = 0;
  writeln((total/n):0:2)
end.
