program InicializarVetor;
const MAX = 5; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Integer;
var v: TVetor; n: Integer;

function valor_inicial(i: Integer): Integer;
begin
  if i mod 2 = 0 then valor_inicial := 7
  else valor_inicial := -2
end;

procedure gerar_vetor(var v: TVetor; n: Integer);
var i: Integer;
begin
  for i := 1 to n do v[i] := valor_inicial(i)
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
if (n >= 0) and (n <= MAX) then
begin
  gerar_vetor(v, n);
  imprimir_vetor(v, n)
end
end.
