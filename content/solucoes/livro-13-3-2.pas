program tres_em_linha;
type TTabuleiro = array[1..3,1..3] of Char;
var a: TTabuleiro;
    l,c,jogadas: Integer;
    jogador: Char;
    venceu: Boolean;

function ganhou(var a: TTabuleiro; jogador: Char): Boolean;
var i: Integer;
begin
  ganhou := true;
  for i := 1 to 3 do
  begin
    if (a[i,1] = jogador) and (a[i,2] = jogador) and (a[i,3] = jogador) then exit;
    if (a[1,i] = jogador) and (a[2,i] = jogador) and (a[3,i] = jogador) then exit
  end;
  ganhou := (a[2,2] = jogador) and
            (((a[1,1] = jogador) and (a[3,3] = jogador)) or
             ((a[1,3] = jogador) and (a[3,1] = jogador)))
end;

procedure mostrar(var a: TTabuleiro);
var i,j: Integer;
begin
  for i := 1 to 3 do
  begin
    for j := 1 to 3 do
    begin
      if j > 1 then write(' ');
      write(a[i,j])
    end;
    writeln
  end
end;

begin
for l := 1 to 3 do
  for c := 1 to 3 do a[l,c] := '.';
jogador := 'X'; jogadas := 0; venceu := false;
{ Cada jogada e dada por um par linha, coluna. O par 0 0 encerra. }
while (jogadas < 9) and not venceu do
begin
  read(l,c);
  if (l = 0) and (c = 0) then exit;
  if (l < 1) or (l > 3) or (c < 1) or (c > 3) then writeln('Jogada invalida.')
  else if a[l,c] <> '.' then writeln('Jogada invalida.')
  else
  begin
    a[l,c] := jogador;
    jogadas := jogadas+1;
    venceu := ganhou(a,jogador);
    if not venceu then
      if jogador = 'X' then jogador := '0' else jogador := 'X'
  end
end;
mostrar(a);
if venceu then writeln('Vencedor: ',jogador) else writeln('Empate')
end.
