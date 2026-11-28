program ordena_as_repeticoes;
const Max = 100; { Capacidade da demonstracao. }
type TVetor = array[1..Max] of Real;

var v: TVetor;
    i,n: Integer;

procedure ordenar(var v: TVetor; n: Integer);
var i,j: Integer;
    x: Real;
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

begin
read(n);
if (n < 0) or (n > Max) then exit;
for i := 1 to n do read(v[i]);
deslocar(v,n);
for i := 1 to n do
begin
  if i > 1 then write(' ');
  if v[i] = trunc(v[i]) then write(trunc(v[i]))
  else write(v[i]:0:6)
end;
writeln
end.
