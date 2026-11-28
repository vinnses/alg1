program soma_digito_a_digito;
const Max = 100; { Capacidade da demonstracao. }
type TVetor = array[0..Max] of Integer;
var a,b,r: TVetor;
    n,i: Integer;

procedure somar(var a,b,r: TVetor; n: Integer);
var i,x,vai: Integer;
begin
  vai := 0;
  for i := n downto 1 do
  begin
    x := a[i]+b[i]+vai;
    r[i] := x mod 10;
    vai := x div 10
  end;
  r[0] := vai
end;

begin
read(n);
if (n < 1) or (n > Max) then exit;
for i := 1 to n do read(a[i]);
for i := 1 to n do read(b[i]);
somar(a,b,r,n);
if r[0] <> 0 then write(r[0],' ');
for i := 1 to n do
begin
  if i > 1 then write(' ');
  write(r[i])
end;
writeln
end.
