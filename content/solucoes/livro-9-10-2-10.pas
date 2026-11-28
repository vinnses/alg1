program ConverterBase;
const MAX = 11; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Integer;
var v: TVetor; b, n, i: Integer; valor: Int64;



begin
read(b, n);
if (b < 2) or (n < 1) or (n >= MAX) then
begin writeln(-1); exit end;
v[1] := b;
for i := 2 to n + 1 do read(v[i]);
valor := 0;
for i := 2 to n + 1 do
begin
  if (v[i] < 0) or (v[i] >= v[1]) then
  begin writeln(-1); exit end;
  valor := valor * v[1] + v[i]
end;
writeln(valor)
end.
