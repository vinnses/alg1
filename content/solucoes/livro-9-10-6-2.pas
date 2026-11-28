program insercao_circular_sorteada;
const Capacidade = 32; { Capacidade da demonstracao. }
type TVetor = array[1..Capacidade] of Integer;
var a: TVetor;
    estado: Int64;
    n,minimo,maximo,i,k,pos,valor: Integer;

{ Uma semente fixa permite repetir a mesma amostra em ambos os motores. }
function sorteia(limite: Integer): Integer;
begin
  estado := (estado*48271) mod 2147483647;
  sorteia := estado mod limite
end;

procedure imprimir(var a: TVetor; n: Integer);
var j: Integer;
begin
  for j := 1 to n do
    if a[j] = 0 then write('            ')
    else write(a[j]:12);
  writeln
end;

begin
read(n,minimo,maximo);
if (n < 1) or (n > Capacidade) or (minimo < 1) or (maximo <= minimo) then exit;
for i := 1 to n do a[i] := 0;
estado := 7;
for k := 1 to n do
begin
  valor := minimo+sorteia(maximo-minimo+1);
  pos := 1+sorteia(n);
  writeln(valor,' ',pos);
  while a[pos] <> 0 do pos := pos mod n+1;
  a[pos] := valor;
  imprimir(a,n)
end
end.
