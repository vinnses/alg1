program inicializacao_pela_paridade;
const N = 50;
type TVetor = array[0..N-1] of Real;
var a: TVetor;
    i: Integer;

{ Os indices comecam em zero, como no vetor em C do enunciado. }
procedure iniciar(var a: TVetor);
var i: Integer;
begin
  for i := 0 to N-1 do a[i] := 7-9*(i mod 2)
end;

begin
iniciar(a);
for i := 0 to N-1 do
begin
  if i > 0 then write(' ');
  write(a[i]:0:1)
end;
writeln
end.
