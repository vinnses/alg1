program SubstituirTrecho;
const Max = 12; { Capacidade da demonstração. }
type TVetor = array[1..Max] of Integer;
var a,b,c,r: TVetor; n,m,k,i,p,t: Integer;

function ocorre(var a,b: TVetor; pos,n: Integer): Boolean;
var j: Integer;
begin
  ocorre := false;
  for j := 1 to n do
    if a[pos+j-1] <> b[j] then exit;
  ocorre := true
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
read(n,m,k);
if (n < 0) or (m < 1) or (k < 0) or (n > Max) or (m > Max) or (k > Max) then exit;
for i := 1 to n do read(a[i]);
for i := 1 to m do read(b[i]);
for i := 1 to k do read(c[i]);
p := 1;
while (p <= n-m+1) and not ocorre(a,b,p,m) do p := p+1;
if p > n-m+1 then mostrar(a,n)
else
begin
  if n-m+k > Max then exit;
  t := 0;
  for i := 1 to p-1 do
  begin t := t+1; r[t] := a[i] end;
  for i := 1 to k do
  begin t := t+1; r[t] := c[i] end;
  for i := p+m to n do
  begin t := t+1; r[t] := a[i] end;
  mostrar(r,t)
end
end.
