program LerImprimirVetor;
const MAX = 8; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Integer;
var v: TVetor; tam: Integer;

procedure ler_vetor(var v: TVetor; var tam: Integer);
var i: Integer;
begin
  read(tam);
  if (tam < 0) or (tam > MAX) then
  begin tam := 0; exit end;
  for i := 1 to tam do read(v[i])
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
ler_vetor(v, tam);
imprimir_vetor(v, tam)
end.
