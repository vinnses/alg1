program estabilidade_insercao;
const N = 10;
type TElemento = record
       valor,origem: Integer;
     end;
     TVetor = array[1..N] of TElemento;
var v: TVetor;
    i: Integer;

procedure ordenar(var a: TVetor);
var i,j: Integer;
    aux: TElemento;
begin
  for i := 2 to N do
  begin
    aux := a[i]; j := i-1;
    while (j >= 1) and (a[j].valor > aux.valor) do
    begin
      a[j+1] := a[j]; j := j-1
    end;
    a[j+1] := aux
  end
end;

begin
{ A insercao so desloca valores maiores, preservando a ordem dos iguais.
  A posicao original identifica cada ocorrencia do mesmo numero. }
for i := 1 to N do
begin
  read(v[i].valor);
  v[i].origem := i
end;
ordenar(v);
for i := 1 to N do
begin
  if i > 1 then write(' ');
  write(v[i].valor,':',v[i].origem)
end;
writeln
end.
