program comparacao_lexicografica;
type TPalavra = String[20];
var a,b: TPalavra;

function comparar(a,b: TPalavra): Integer;
begin
  if a < b then comparar := -1
  else if a > b then comparar := 1
  else comparar := 0
end;

begin
  readln(a);
  readln(b);
  writeln(comparar(a,b))
end.
