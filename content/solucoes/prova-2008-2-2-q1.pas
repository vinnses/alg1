program sorteia_reais_no_vetor;
const Max = 48; { Capacidade da demonstracao. }
type TVetor = array[1..Max] of Real;
     TVagas = array[1..Max] of Boolean;
var a: TVetor;
    usada: TVagas;
    estado: Int64;
    n,i,j: Integer;
    minimo,maximo,x: Real;

function porcao: Real;
begin
  { Semente fixa para que a demonstracao possa ser reproduzida. }
  estado := (estado*48271) mod 2147483647;
  porcao := estado/2147483647
end;

begin
read(n,minimo,maximo);
if (n < 1) or (n > Max) or (minimo >= maximo) then exit;
estado := 7;
for i := 1 to n do usada[i] := false;
for i := 1 to n do
begin
  x := minimo+(maximo-minimo)*porcao();
  j := 1+trunc(porcao()*n);
  while usada[j] do j := j mod n+1;
  a[j] := x;
  usada[j] := true
end;
for i := 1 to n do
begin
  if i > 1 then write(' ');
  write(a[i]:0:3)
end;
writeln
end.
