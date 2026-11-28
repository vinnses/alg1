program compacta_varios_vetores;
const Max = 100; { Capacidade da demonstracao. }
type TVetor = array[1..Max] of Integer;
var a: TVetor;
    n,i: Integer;

procedure remover_repetidos(var a: TVetor; var n: Integer);
var i,j,unicos: Integer;
begin
  unicos := 0;
  for i := 1 to n do
  begin
    j := 1;
    while (j <= unicos) and (a[j] <> a[i]) do j := j+1;
    if j > unicos then
    begin unicos := unicos+1; a[unicos] := a[i] end
  end;
  n := unicos
end;

procedure mostrar(var v: TVetor; n: Integer);
var i: Integer;
begin
  for i := 1 to n do
  begin
    if i > 1 then write(' ');
    write(v[i])
  end;
  writeln
end;

begin
read(n);
while n <> 0 do
begin
  if (n < 1) or (n > Max) then exit;
  for i := 1 to n do read(a[i]);
  mostrar(a,n);
  remover_repetidos(a,n);
  mostrar(a,n);
  read(n)
end
end.
