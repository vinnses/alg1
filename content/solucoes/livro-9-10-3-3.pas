program trocas_na_selecao;
const N = 10;
type TVetor = array[1..N] of Integer;
var v: TVetor;
    i,caso,quantidade,menor,maior: Integer;
    letra,caso_menor,caso_maior: Char;

function trocas(var a: TVetor): Integer;
var i,j,k,aux,cont: Integer;
begin
  cont := 0;
  for i := 1 to N-1 do
  begin
    k := i;
    for j := i+1 to N do
      if a[j] < a[k] then k := j;
    if k <> i then
    begin
      aux := a[k]; a[k] := a[i]; a[i] := aux;
      cont := cont+1
    end
  end;
  trocas := cont
end;

begin
{ Uma troca ocorre quando o minimo da parte ainda desordenada
  esta em outra posicao. O caso d precisa mover o 1 e seguir
  corrigindo cada uma das outras posicoes. }
menor := N; maior := -1;
for caso := 1 to 5 do
begin
  for i := 1 to N do read(v[i]);
  case caso of
    1: letra := 'a';
    2: letra := 'b';
    3: letra := 'c';
    4: letra := 'd';
    5: letra := 'e'
  end;
  quantidade := trocas(v);
  writeln(letra,': ',quantidade);
  if quantidade < menor then
  begin menor := quantidade; caso_menor := letra end;
  if quantidade > maior then
  begin maior := quantidade; caso_maior := letra end
end;
writeln('Menor: ',caso_menor);
writeln('Maior: ',caso_maior)
end.
