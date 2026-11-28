program ordena_as_repeticoes;
const Max = 100; { Capacidade da demonstracao. }
type TVetor = array[1..Max] of Integer;

var v: TVetor;
    n,x: Integer;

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
end;
procedure deslocar(var v: TVetor; n: Integer);
var i,k,unicos,nrep: Integer;
    repetidos: TVetor;
begin
  unicos := 0; nrep := 0;
  for i := 1 to n do
  begin
    k := 1;
    while (k <= unicos) and (v[k] <> v[i]) do k := k+1;
    if k <= unicos then
    begin nrep := nrep+1; repetidos[nrep] := v[i] end
    else
    begin unicos := unicos+1; v[unicos] := v[i] end
  end;
  ordenar(repetidos,nrep);
  for i := 1 to nrep do v[unicos+i] := repetidos[i]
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
n := 0; read(x);
while x <> 0 do
begin
  if n = Max then exit;
  n := n+1; v[n] := x;
  read(x)
end;
deslocar(v,n);
mostrar(v,n)
end.
