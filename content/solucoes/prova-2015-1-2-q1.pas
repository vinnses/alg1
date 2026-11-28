program sorteio_dos_positivos;
const Max = 100; { Capacidade da demonstracao. }
type TVetor = array[1..Max] of Integer;

var a: TVetor;
    n,x: Integer;
    estado: Int64;
    imprimiu: Boolean;

{ A semente fixa permite reproduzir a amostra. Descarte a sobra antes
  de aplicar mod, de modo que cada indice tenha o mesmo numero de estados. }
function sorteia(n: Integer): Integer;
var teto,x: Int64;
begin
  teto := (2147483646 div n)*n;
  repeat
    estado := (estado*48271) mod 2147483647;
    x := estado-1
  until x < teto;
  sorteia := x mod n+1
end;

begin
n := 0;
estado := 23;
imprimiu := false;
read(x);
while x <> 0 do
begin
  if x > 0 then
  begin
    if n = Max then exit;
    n := n+1; a[n] := x
  end
  else if n > 0 then
  begin
    if imprimiu then write(' ');
    write(a[sorteia(n)]);
    imprimiu := true
  end;
  read(x)
end;
writeln
end.
