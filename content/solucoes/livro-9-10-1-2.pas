program LerImprimirVetor;
const MAX = 8; { Capacidade da demonstração no simulador. }
type TVetor = array[1..MAX] of Integer;
var v: TVetor; tam: Integer;

procedure ler_vetor(var v: TVetor; var tam: Integer);
var x: Integer;
begin
  tam := 0;
  read(x);
  while x <> 0 do
  begin
    if tam = MAX then exit;
    tam := tam + 1;
    v[tam] := x;
    read(x)
  end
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
