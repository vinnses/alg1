program valida_digitos_cpf;
const Max = 100;
type TEntrada = array[1..Max] of Int64;
     TDigitos = array[1..11] of Integer;
var entrada: TEntrada;
    d: TDigitos;
    n,i,total: Integer;

procedure ler(var v: TEntrada; var n: Integer);
var x: Int64;
begin
  n := 0;
  read(x);
  while x <> 0 do
  begin
    if n = Max then exit;
    n := n+1; v[n] := x;
    read(x)
  end
end;

function digitos(x: Int64; var d: TDigitos): Integer;
var c,i: Integer;
    y: Int64;
begin
  y := x; c := 0;
  while (y > 0) and (c < 11) do
  begin c := c+1; y := y div 10 end;
  digitos := c;
  for i := c downto 1 do
  begin
    d[i] := x mod 10;
    x := x div 10
  end
end;

function verificador(var d: TDigitos; n: Integer): Integer;
var i,peso,soma,resto: Integer;
begin
  soma := 0; peso := 2;
  for i := n downto 1 do
  begin
    soma := soma+d[i]*peso;
    peso := peso+1
  end;
  resto := soma mod 11;
  if resto < 2 then verificador := 0
  else verificador := 11-resto
end;

begin
ler(entrada,n);
for i := n downto 1 do
begin
  total := digitos(entrada[i],d);
  write(entrada[i],' ');
  if (total = 11) and (verificador(d,9) = d[10]) and (verificador(d,10) = d[11]) then
    writeln('valido')
  else writeln('invalido')
end
end.
