program posicoes_perdidas;
const Max = 24; { Limite de dimensao no simulador. }
type TTabuleiro = array[1..Max,1..Max] of Boolean;
var coberto: TTabuleiro;
    w,h,n,x,y,k,x1,y1,x2,y2,restantes: Integer;

procedure coloca_em_ordem(var primeiro,ultimo: Integer);
var t: Integer;
begin
  if primeiro > ultimo then
  begin
    t := primeiro; primeiro := ultimo; ultimo := t
  end
end;

begin
read(w,h,n);
while (w <> 0) or (h <> 0) or (n <> 0) do
begin
  if (w < 1) or (h < 1) or (w > Max) or (h > Max) then exit;
  for y := 1 to h do
    for x := 1 to w do coberto[y,x] := false;
  restantes := w*h;
  for k := 1 to n do
  begin
    read(x1,y1,x2,y2);
    coloca_em_ordem(x1,x2);
    coloca_em_ordem(y1,y2);
    for y := y1 to y2 do
      for x := x1 to x2 do
        if not coberto[y,x] then
        begin
          coberto[y,x] := true;
          restantes := restantes-1
        end
  end;
  if restantes = 0 then writeln('Não há posições perdidas.')
  else if restantes = 1 then writeln('Existe uma posição perdida.')
  else writeln('Existem ',restantes,' posições perdidas.');
  read(w,h,n)
end
end.
