program quando_usar_vetor;
const Max = 200;
type TVetor = array[1..Max] of Integer;
var v: TVetor;
    n,i: Integer;

procedure ordenar(var v: TVetor; n: Integer);
var i,j,x: Integer;
begin
  for i := 2 to n do
  begin
    x := v[i]; j := i - 1;
    while (j > 0) and (v[j] > x) do
    begin
      v[j+1] := v[j];
      j := j - 1
    end;
    v[j+1] := x
  end
end;procedure mostrar(var v: TVetor; n: Integer);
var i: Integer;
begin
  for i := 1 to n do
  begin
    if i > 1 then write(' ');
    write(v[i])
  end;
  writeln
end;

begin
  { Ordenar exige guardar os numeros ja lidos. Faixa, soma e minimos
    admitem uma passagem com variaveis escalares; para o segundo menor
    bastam os dois menores valores encontrados.
    O exemplo le n antes dos valores para permitir ensaios menores. }
  read(n);
  if (n < 1) or (n > Max) then exit;
  for i := 1 to n do read(v[i]);
  ordenar(v,n);
  mostrar(v,n)
end.
