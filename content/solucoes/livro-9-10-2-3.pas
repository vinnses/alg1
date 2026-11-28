program Pertence;
{ O primeiro zero encerra a leitura, conforme a regra escrita no enunciado. }
const Max = 6; { Capacidade da demonstração. }
type TVetor = array[1..Max] of Integer;
var v: TVetor; n,x: Integer;

procedure ler_vetor(var v: TVetor; var n: Integer);
var x: Integer;
begin
  n := 0; read(x);
  while x <> 0 do
  begin
    if n < Max then
    begin n := n + 1; v[n] := x end;
    read(x)
  end
end;
function pertence(var v: TVetor; n,x: Integer): Boolean;
var i: Integer;
begin
  pertence := false;
  for i := 1 to n do
    if v[i] = x then
    begin pertence := true; exit end
end;

begin
ler_vetor(v,n);
read(x);
while x <> 0 do
begin
  if pertence(v,n,x) then writeln('pertence') else writeln('nao pertence');
  read(x)
end
end.
