program NotacaoUMC;
const Max = 5; { Capacidade da demonstração. }
type TVetor = array[1..Max] of Integer;
var digitos: TVetor; x,n,i,fat,total: Integer;

procedure separar(x: Integer; var v: TVetor; var n: Integer);
begin
  n := 0;
  while (x > 0) and (n < Max) do
  begin n := n + 1; v[n] := x mod 10; x := x div 10 end
end;

begin
read(x);
while x <> 0 do
begin
  separar(x,digitos,n);
  fat := 1; total := 0;
  for i := 1 to n do
  begin
    fat := fat * i;
    total := total + digitos[i] * fat
  end;
  write(total, ' = ');
  for i := n downto 1 do
  begin
    if i < n then write(' + ');
    write(digitos[i], ' x ', i, '!')
  end;
  writeln; read(x)
end
end.
