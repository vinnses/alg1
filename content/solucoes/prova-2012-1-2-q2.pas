program proximo_primo;
var x: Integer;

function primo(n: Int64): Boolean;
var d: Int64;
begin
  primo := false;
  if n < 2 then exit;
  d := 2;
  while d <= n div d do
  begin
    if n mod d = 0 then exit;
    d := d+1
  end;
  primo := true
end;

function menor_primo_depois_de(n: Integer): Int64;
var candidato: Int64;
begin
  candidato := n;
  repeat candidato := candidato+1 until primo(candidato);
  menor_primo_depois_de := candidato
end;

begin
  read(x);
  if x > 0 then writeln(menor_primo_depois_de(x))
end.
