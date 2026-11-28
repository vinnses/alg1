program CompactarSequencias;
const Max = 7; { Capacidade da demonstração. }
type TVetor = array[1..Max] of Integer;
var v,w: TVetor; n,m,i,j: Integer; novo: Boolean;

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
  if (n < 0) or (n > Max) then exit;
  m := 0;
  for i := 1 to n do
  begin
    read(v[i]); novo := true;
    for j := 1 to m do
      if w[j] = v[i] then novo := false;
    if novo then
    begin m := m+1; w[m] := v[i] end
  end;
  mostrar(v,n); mostrar(w,m);
  read(n)
end
end.
