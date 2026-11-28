program vetores_parecidos;
const N = 10;
type TVetor = array[1..N] of Integer;
var a,b: TVetor;
    i,grau,discrepantes: Integer;

begin
  for i := 1 to N do read(a[i]);
  for i := 1 to N do read(b[i]);
  read(grau);
  discrepantes := 0;
  for i := 1 to N do
    if abs(a[i]-b[i]) > grau then discrepantes := discrepantes+1;
  if discrepantes = 0 then writeln('PARECIDOS')
  else writeln('DIFERENTES com ',discrepantes,' discrepantes')
end.
