program Regimentos;
const Max = 20; { Capacidade da demonstração. }
type TVetor = array[1..Max] of Integer;
var efetivo: TVetor; frente,semana,quinta,i: Integer;

procedure reforcar(var v: TVetor);
var i: Integer;
begin
  for i := 1 to Max do
    if v[i] > 0 then
      if i = 5 then v[i] := v[i] + 30 else v[i] := v[i] + 100
end;

function maior(var v: TVetor): Integer;
var i,p: Integer;
begin
  p := 1;
  for i := 2 to Max do
    if v[i] > v[p] then p := i;
  maior := p
end;

begin
for i := 1 to Max do efetivo[i] := 1050 - 50*i;
for semana := 1 to Max do
begin
  reforcar(efetivo);
  frente := maior(efetivo);
  writeln('Semana ', semana, ': regimento ', frente);
  efetivo[frente] := 0;
  for i := 1 to Max do
    if efetivo[i] > 0 then write(i, ':', efetivo[i], ' ');
  writeln;
  if frente = 5 then quinta := semana
end;
writeln('Quinto regimento: ', quinta)
end.
