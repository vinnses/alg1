program movimentos_das_pecas;
type TTabuleiro = array[1..8,1..8] of Integer;
var a: TTabuleiro;
    i,j,k: Integer;

function movimento(var a: TTabuleiro; l,c,d: Integer): Boolean;
begin
  movimento := (l < 8) and (c+d >= 1) and (c+d <= 8) and (a[l+1,c+d] = 0)
end;

function captura(var a: TTabuleiro; l,c,d: Integer): Boolean;
begin
  captura := (l <= 6) and (c+2*d >= 1) and (c+2*d <= 8) and
             (a[l+1,c+d] = 1) and (a[l+2,c+2*d] = 0)
end;

procedure imprimir_posicoes(var a: TTabuleiro; categoria: Integer);
var i,j: Integer;
    toma,anda,imprimiu: Boolean;
begin
  imprimiu := false;
  for i := 1 to 8 do
    for j := 1 to 8 do
      if a[i,j] = -1 then
      begin
        toma := captura(a,i,j,-1) or captura(a,i,j,1);
        anda := movimento(a,i,j,-1) or movimento(a,i,j,1);
        if ((categoria = 1) and toma) or ((categoria = 2) and anda) or
           ((categoria = 3) and not toma and not anda) then
        begin
          if imprimiu then write(' ');
          write('(',i,',',j,')');
          imprimiu := true
        end
      end;
  if not imprimiu then write('nenhuma');
  writeln
end;

begin
  { Uma peca bloqueada nao pode capturar nem mover-se.
    O texto do exemplo lista por engano tambem as pecas moveis da linha 3. }
  for i := 1 to 8 do
    for j := 1 to 8 do read(a[i,j]);
  for k := 1 to 3 do imprimir_posicoes(a,k)
end.
