program RepetidosAoFinal;
const Max = 11; { Capacidade da demonstração. }
type TVetor = array[1..Max] of Integer;
var v,primeiras,repetidas: TVetor; n,i,j,p,r: Integer; visto: Boolean;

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
p := 0; r := 0;
for i := 1 to n do
begin
  read(v[i]); visto := false;
  for j := 1 to p do
    if primeiras[j] = v[i] then visto := true;
  if visto then
  begin r := r+1; repetidas[r] := v[i] end
  else
  begin p := p+1; primeiras[p] := v[i] end
end;
ordenar(repetidas,r);
for i := 1 to p do v[i] := primeiras[i];
for i := 1 to r do v[p+i] := repetidas[i];
mostrar(v,n)
end.
