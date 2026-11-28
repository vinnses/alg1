program verifica_ordenacao;
const Max = 100;
type TVetor = array[1..Max] of Integer;
var a: TVetor;
    n: Integer;

function ler(var a: TVetor; var n: Integer): Boolean;
var i: Integer;
begin
  read(n);
  ler := (n >= 0) and (n <= Max);
  if (n < 0) or (n > Max) then exit;
  for i := 1 to n do read(a[i])
end;

function ordenado(var a: TVetor; n: Integer): Boolean;
var i: Integer;
begin
  ordenado := false;
  for i := 2 to n do
    if a[i] < a[i-1] then exit;
  ordenado := true
end;

begin
  if not ler(a,n) then exit;
  if ordenado(a,n) then writeln('true') else writeln('false')
end.
