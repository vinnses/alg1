program conta_ocorrencias;
const Max = 100;
type TVetor = array[1..Max] of Integer;
var x,y: TVetor;
    n,m,i: Integer;

function ocorre(var a,b: TVetor; pos,n: Integer): Boolean;
var j: Integer;
begin
  ocorre := false;
  for j := 1 to n do
    if a[pos+j-1] <> b[j] then exit;
  ocorre := true
end;
function quantas_vezes(var x,y: TVetor; n,m: Integer): Integer;
var i,total: Integer;
begin
  total := 0;
  for i := 1 to m-n+1 do
    if ocorre(y,x,i,n) then total := total+1;
  quantas_vezes := total
end;

begin
  read(n,m);
  if (n < 1) or (m < n) or (m > Max) then exit;
  for i := 1 to n do read(x[i]);
  for i := 1 to m do read(y[i]);
  writeln(quantas_vezes(x,y,n,m))
end.
