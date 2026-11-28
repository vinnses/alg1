program letras_repetidas;
const N = 10;
type TLetras = array[1..N] of Char;
var a: TLetras;
    i,j,cont: Integer;
    x: Char;
    primeira,imprimiu: Boolean;

begin
{ As letras podem ser consecutivas ou separadas por espacos. }
for i := 1 to N do
begin
  repeat
    read(x);
    if x < ' ' then exit
  until (x >= 'A') and (x <= 'Z');
  a[i] := x
end;
imprimiu := false;
for i := 1 to N do
begin
  primeira := true;
  for j := 1 to i-1 do
    if a[j] = a[i] then primeira := false;
  if primeira then
  begin
    cont := 0;
    for j := i+1 to N do
      if a[j] = a[i] then cont := cont+1;
    if cont > 0 then
    begin
      if imprimiu then write(' ');
      write(a[i]);
      imprimiu := true
    end
  end
end;
writeln
end.
