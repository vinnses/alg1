program regimentos_por_semana;
const N = 20;
      Diferenciado = 5;
type TVetor = array[1..N] of Integer;
var a: TVetor;
    i,semana,maior,semana_quinto: Integer;

procedure atualizar(var a: TVetor);
var i: Integer;
begin
  for i := 1 to N do
    if a[i] > 0 then
      if i = Diferenciado then a[i] := a[i]+30
      else a[i] := a[i]+100
end;

function maior_regimento(var a: TVetor): Integer;
var i,p: Integer;
begin
  p := 1;
  for i := 2 to N do
    if a[i] > a[p] then p := i;
  maior_regimento := p
end;

procedure mostrar(var a: TVetor);
var i: Integer;
begin
  for i := 1 to N do
    if a[i] > 0 then write(i,':',a[i],' ');
  writeln
end;

begin
for i := 1 to N do a[i] := 50*(N-i+1);
semana_quinto := 0;
for semana := 1 to N do
begin
  atualizar(a);
  maior := maior_regimento(a);
  writeln('Semana ',semana,': ',maior);
  if maior = Diferenciado then semana_quinto := semana;
  a[maior] := 0;
  mostrar(a)
end;
writeln('Quinto regimento: ',semana_quinto)
end.
