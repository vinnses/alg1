program RemoverOrdenado;
const MAX = 7; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Integer;
var v: TVetor; n, i, p: Integer;

procedure remover(var v: TVetor; var n: Integer; p: Integer);
var i: Integer;
begin
  for i := p to n - 1 do v[i] := v[i + 1];
  n := n - 1
end;

procedure imprimir_vetor(var v: TVetor; tam: Integer);
var i: Integer;
begin
  for i := 1 to tam do
  begin
    if i > 1 then write(' ');
    write(v[i])
  end;
  writeln
end;

begin
read(n);
if (n < 0) or (n > MAX) then exit;
for i := 1 to n do read(v[i]);
read(p);
if (p >= 1) and (p <= n) then remover(v, n, p);
imprimir_vetor(v, n)
end.
