program PosicoesDoTrecho;
const Max = 10; { Capacidade da demonstração. }
type TVetor = array[1..Max] of Integer;
var a,b,p: TVetor; n,m,i,total: Integer;

function ocorre(var a,b: TVetor; pos,n: Integer): Boolean;
var j: Integer;
begin
  ocorre := false;
  for j := 1 to n do
    if a[pos+j-1] <> b[j] then exit;
  ocorre := true
end;

begin
  read(n,m);
  if (n < 1) or (n > Max) or (m < 1) or (m > n) then exit;
  for i := 1 to n do read(a[i]);
  for i := 1 to m do read(b[i]);
  total := 0;
  for i := 1 to n-m+1 do
    if ocorre(a,b,i,m) then
    begin total := total+1; p[total] := i end;
  write(total);
  for i := 1 to total do write(' ',p[i]);
  writeln
end.
