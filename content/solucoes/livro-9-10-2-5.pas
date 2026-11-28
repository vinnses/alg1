program RemoverSemOrdenar;
{ A regra escrita pede substituir o ultimo elemento. A tabela do livro difere dessa regra. }
const Max = 7; { Capacidade da demonstração. }
type TVetor = array[1..Max] of Integer;
var v: TVetor; n,i,p: Integer;

procedure remove(var v: TVetor; var n: Integer; p: Integer);
begin
  v[p] := v[n]; n := n - 1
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
  if (n < 0) or (n > Max) then exit;
  for i := 1 to n do read(v[i]);
  read(p);
  if (p >= 1) and (p <= n) then remove(v,n,p);
  mostrar(v,n)
end.
