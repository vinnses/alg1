program remove_menor_subsequencia;
const Max = 128; { Capacidade da demonstracao no simulador. }
type TVetor = array[1..Max] of Integer;
var v: TVetor;
    n,i,posicao,quantidade: Integer;

procedure encontra_menor(var a: TVetor; n: Integer; var inicio,tamanho: Integer);
var i,j: Integer;
begin
  inicio := 1; tamanho := 0;
  for i := 1 to n-1 do
  begin
    j := i+1;
    while (j <= n) and (a[j] <> a[i]) do j := j+1;
    if (j <= n) and ((tamanho = 0) or (j-i+1 < tamanho)) then
    begin
      inicio := i; tamanho := j-i+1
    end
  end
end;

procedure compacta(var a: TVetor; var n: Integer; posicao,tamanho: Integer);
var i: Integer;
begin
  if tamanho > 0 then
  begin
    for i := posicao to n-tamanho do a[i] := a[i+tamanho];
    n := n-tamanho
  end
end;
procedure mostrar(var v: TVetor; n: Integer);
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
  read(n);
  if (n < 0) or (n > Max) then exit;
  for i := 1 to n do read(v[i]);
  encontra_menor(v,n,posicao,quantidade);
  compacta(v,n,posicao,quantidade);
  mostrar(v,n)
end.
