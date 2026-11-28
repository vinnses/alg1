program derivada_do_polinomio;
const Max = 16;
type TVetor = array[0..Max] of Integer;
var a: TVetor;
    n,i: Integer;
    coeficiente: Int64;
    imprimiu: Boolean;

begin
read(n);
if (n < 1) or (n > Max+1) then exit;
for i := 0 to n-1 do read(a[i]);
imprimiu := false;
for i := 1 to n-1 do
begin
  coeficiente := a[i];
  coeficiente := coeficiente*i;
  if coeficiente <> 0 then
  begin
    if imprimiu then
      if coeficiente > 0 then write(' + ') else write(' - ')
    else if coeficiente < 0 then write('-');
    if (abs(coeficiente) <> 1) or (i = 1) then write(abs(coeficiente));
    if i > 1 then write('x');
    if i > 2 then write('^',i-1);
    imprimiu := true
  end
end;
if not imprimiu then write(0);
writeln
end.
