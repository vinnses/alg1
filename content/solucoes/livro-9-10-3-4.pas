program estabilidade_selecao;
const N = 10;
type TElemento = record
       valor,origem: Integer;
     end;
     TVetor = array[1..N] of TElemento;
var v: TVetor;
    i: Integer;

procedure ordenar(var a: TVetor);
var i,j,menor: Integer;
    aux: TElemento;
begin
  for i := 1 to N-1 do
  begin
    menor := i;
    for j := i+1 to N do
      if a[j].valor < a[menor].valor then menor := j;
    if menor <> i then
    begin
      aux := a[i]; a[i] := a[menor]; a[menor] := aux
    end
  end
end;

begin
{ A troca pode levar um elemento para depois de outro elemento igual.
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
