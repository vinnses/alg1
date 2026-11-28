program mmc_de_um_vetor;
const N = 34;
type TVetor = array[1..N] of Integer;
var a: TVetor;
    i: Integer;
    total,x: Int64;

function mdc(a,b: Int64): Int64;
var r: Int64;
begin
  while b <> 0 do
  begin
    r := a mod b; a := b; b := r
  end;
  mdc := a
end;

begin
for i := 1 to N do read(a[i]);
total := 1;
for i := 1 to N do
begin
  x := a[i];
  x := abs(x);
  if (total = 0) or (x = 0) then total := 0
  else total := (total div mdc(total,x))*x
end;
writeln(total)
end.
