program converte_base;
const Max = 10;
type TVetor = array[0..Max] of Integer;
var a: TVetor;
    i,n: Integer;

function decimal(var a: TVetor; n: Integer): Int64;
var i,base: Integer;
    r: Int64;
begin
  decimal := -1;
  base := a[0];
  if base < 2 then exit;
  r := 0;
  for i := 1 to n do
  begin
    if (a[i] < 0) or (a[i] >= base) then exit;
    r := r*base+a[i]
  end;
  decimal := r
end;

begin
  read(a[0],n);
  if (n < 1) or (n > Max) then exit;
  for i := 1 to n do read(a[i]);
  writeln(decimal(a,n))
end.
