program BuscarTrecho;
const Max = 8; { Capacidade da demonstração. }
type TVetor = array[1..Max] of Integer;
var a,b: TVetor; n,m,i: Integer;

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
  if (n < 0) or (n > Max) or (m < 1) or (m > Max) then exit;
  for i := 1 to n do read(a[i]);
  for i := 1 to m do read(b[i]);
  for i := 1 to n-m+1 do
    if ocorre(a,b,i,m) then
    begin writeln(i); exit end;
  writeln(0)
end.
