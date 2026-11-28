program triangulo_de_pascal;
const N = 10;
type TVetor = array[1..N] of Integer;
var impar,par: TVetor;
    i: Integer;

procedure linha(var anterior,seguinte: TVetor; n: Integer);
var j: Integer;
begin
  seguinte[1] := 1;
  for j := 2 to n-1 do seguinte[j] := anterior[j-1]+anterior[j];
  seguinte[n] := 1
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
  impar[1] := 1;
  mostrar(impar,1);
  for i := 2 to N do
    if i mod 2 = 0 then
    begin linha(impar,par,i); mostrar(par,i) end
    else
    begin linha(par,impar,i); mostrar(impar,i) end
end.
