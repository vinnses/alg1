program Repetidos;
const MAX = 10; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Integer;
var v: TVetor; i, j: Integer; antes, depois: Boolean;



begin
for i := 1 to MAX do read(v[i]);
for i := 1 to MAX do
begin
  antes := false; depois := false;
  for j := 1 to i - 1 do
    if v[i] = v[j] then antes := true;
  for j := i + 1 to MAX do
    if v[i] = v[j] then depois := true;
  if (not antes) and depois then write(v[i], ' ')
end;
writeln
end.
