program notacao_umc;
type TVetor = array[1..5] of Integer;
var d: TVetor;
    x,n,i: Integer;

procedure separar(x: Integer; var a: TVetor; var n: Integer);
begin
  n := 0;
  while x > 0 do
  begin
    n := n+1;
    a[n] := x mod 10;
    x := x div 10
  end
end;

function decimal(var a: TVetor; n: Integer): Integer;
var i,peso,total: Integer;
begin
  peso := 1; total := 0;
  for i := 1 to n do
  begin
    peso := peso*i;
    total := total+a[i]*peso
  end;
  decimal := total
end;

begin
read(x);
while x <> 0 do
begin
  if (x < 0) or (x > 99999) then exit;
  separar(x,d,n);
  write(decimal(d,n),' = ');
  for i := n downto 1 do
  begin
    if i < n then write(' + ');
    write(d[i],' x ',i,'!')
  end;
  writeln;
  read(x)
end
end.
