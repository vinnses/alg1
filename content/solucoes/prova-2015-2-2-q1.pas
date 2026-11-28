program elementos_no_intervalo;
const Max = 100; { Capacidade da demonstracao. }
type TVetor = array[1..Max] of Integer;

var v,w: TVetor;
    i,n,m,menor,maior: Integer;

procedure filtrar(var v: TVetor; n,menor,maior: Integer; var w: TVetor; var m: Integer);
var i: Integer;
begin
  m := 0;
  for i := 1 to n do
    if (v[i] >= menor) and (v[i] <= maior) then
    begin m := m+1; w[m] := v[i] end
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
  read(menor,maior);
  filtrar(v,n,menor,maior,w,m);
  mostrar(w,m)
end.
