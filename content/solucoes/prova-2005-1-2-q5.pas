program primeira_ocorrencia_binaria;
const Max = 100;
type TVetor = array[1..Max] of Integer;
var a: TVetor;
    n,x: Integer;

function ler(var a: TVetor; var n: Integer): Boolean;
var i: Integer;
begin
  read(n);
  ler := (n >= 0) and (n <= Max);
  if (n < 0) or (n > Max) then exit;
  for i := 1 to n do read(a[i])
end;

function buscar(var a: TVetor; n,x: Integer): Integer;
var ini,fim,meio: Integer;
begin
  ini := 1; fim := n+1;
  while ini < fim do
  begin
    meio := (ini+fim) div 2;
    if a[meio] < x then ini := meio+1 else fim := meio
  end;
  if (ini <= n) and (a[ini] = x) then buscar := ini else buscar := 0
end;

begin
  { Leia um vetor em ordem crescente e depois o valor procurado. }
  if not ler(a,n) then exit;
  read(x);
  writeln(buscar(a,n,x))
end.
