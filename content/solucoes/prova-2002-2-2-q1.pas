program segmentos_consecutivos_iguais;
const Max = 100; { Capacidade da demonstracao. }
type TVetor = array[1..Max] of Real;
var a: TVetor;
    n,i,m: Integer;

function iguais(var a: TVetor; l,m: Integer): Boolean;
var k: Integer;
begin
  iguais := false;
  for k := 0 to m-1 do
    if a[l+k] <> a[l+m+k] then exit;
  iguais := true
end;

begin
  read(n);
  if (n < 0) or (n > Max) then exit;
  for i := 1 to n do read(a[i]);
  for i := 1 to n-1 do
    for m := 1 to (n-i+1) div 2 do
      if iguais(a,i,m) then
      begin
        writeln(i,' ',m);
        exit
      end
end.
