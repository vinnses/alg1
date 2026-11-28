program ConcatenarVetores;
const Max = 9; { Capacidade da demonstração. }
type TVetor = array[1..Max] of Integer;
var a,b,c: TVetor; n,m,i: Integer;

procedure ler_vetor(var v: TVetor; var n: Integer);
var x: Integer;
begin
  n := 0; read(x);
  while x <> 0 do
  begin
    if n < Max then
    begin n := n + 1; v[n] := x end;
    read(x)
  end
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
  ler_vetor(a,n); ler_vetor(b,m);
  if n + m > Max then exit;
  for i := 1 to n do c[i] := a[i];
  for i := 1 to m do c[n+i] := b[i];
  mostrar(c,n+m)
end.
