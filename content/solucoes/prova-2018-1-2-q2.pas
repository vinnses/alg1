program frequencias;
const Max = 100;
type TVetor = array[1..Max] of Integer;
var vNum,vCont: TVetor;
    n,i,x: Integer;

procedure contar(var num,cont: TVetor; var n: Integer; x: Integer);
var i: Integer;
begin
  i := 1;
  while (i <= n) and (num[i] <> x) do i := i+1;
  if i > n then
  begin
    if n = Max then exit;
    n := n+1;
    num[i] := x;
    cont[i] := 0
  end;
  cont[i] := cont[i]+1
end;

begin
n := 0;
read(x);
while x <> 0 do
begin
  contar(vNum,vCont,n,x);
  read(x)
end;
for i := 1 to n do writeln(vNum[i],': ',vCont[i],' vezes')
end.
