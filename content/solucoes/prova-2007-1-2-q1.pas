program subtrai_sinal_e_magnitude;
const Max = 31; { Capacidade da demonstracao. }
type TBits = array[1..Max] of Integer;
var a,b,r: TBits;
    n,i: Integer;

function decimal(var a: TBits; n: Integer): Int64;
var i: Integer;
    numero: Int64;
begin
  numero := 0;
  for i := 2 to n do numero := 2*numero+a[i];
  if a[1] = 1 then numero := -numero;
  decimal := numero
end;

procedure subtrair(var a,b: TBits; n: Integer; var r: TBits);
var x: Int64;
    i: Integer;
begin
  x := decimal(a,n)-decimal(b,n);
  r[1] := 0;
  if x < 0 then
  begin r[1] := 1; x := -x end;
  for i := n downto 2 do
  begin
    r[i] := x mod 2;
    x := x div 2
  end
end;
procedure mostrar(var v: TBits; n: Integer);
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
  if (n < 2) or (n > Max) then exit;
  for i := 1 to n do read(a[i]);
  for i := 1 to n do read(b[i]);
  subtrair(a,b,n,r);
  mostrar(r,n)
end.
