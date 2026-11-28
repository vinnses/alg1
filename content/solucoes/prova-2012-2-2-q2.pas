program repeticao_mais_frequente;
const Max = 100; { Limite da demonstracao para uma mesma repeticao. }
type TContagem = array[1..9,2..Max] of Integer;
var frequencias: TContagem;
    a,b,i,j,comprimento,maior,base: Integer;

begin
{ Conte trechos maximais pelo par (base, comprimento). Em empate
  e impressa a menor base. Zero indica que nao houve repeticao. }
for i := 1 to 9 do
  for j := 2 to Max do frequencias[i,j] := 0;
read(a);
while a <> 0 do
begin
  if (a < 1) or (a > 9) then exit;
  comprimento := 0;
  repeat
    comprimento := comprimento+1;
    read(b)
  until a <> b;
  if comprimento > Max then exit;
  if comprimento >= 2 then frequencias[a,comprimento] := frequencias[a,comprimento]+1;
  a := b
end;
maior := 0; base := 0;
for i := 1 to 9 do
  for j := 2 to Max do
    if frequencias[i,j] > maior then
    begin maior := frequencias[i,j]; base := i end;
writeln(base)
end.
