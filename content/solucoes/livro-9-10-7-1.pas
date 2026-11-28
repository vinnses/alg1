program celebridades;
const Convidados = 150;
var i,cracha,apertos,populares: Integer;

begin
populares := 0;
for i := 1 to Convidados do
begin
  read(cracha,apertos);
  if apertos >= 120 then populares := populares+1
end;
writeln(populares)
end.
