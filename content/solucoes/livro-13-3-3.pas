program duas_frotas;
const Max = 12; { Tabuleiro reduzido para o simulador. }
      Barcos = 5;
type TTabuleiro = array[1..Max,1..Max] of Integer;
     TFrota = record
       mapa: TTabuleiro;
       restantes: Integer;
     end;
var a,b: TFrota;
    n,l,c,jogador: Integer;
    acertou: Boolean;

procedure iniciar(var f: TFrota; n: Integer);
var i,j: Integer;
begin
  f.restantes := 0;
  for i := 1 to n do
    for j := 1 to n do f.mapa[i,j] := 0
end;

function posicionar(var f: TFrota; n,l,c,d,tam: Integer): Boolean;
var dl,dc,i,j,k,y,x: Integer;
begin
  posicionar := false;
  if (d <> 0) and (d <> 1) then exit;
  dl := d; dc := 1-d;
  if (l < 2) or (c < 2) or (l+dl*(tam-1) >= n) or (c+dc*(tam-1) >= n) then exit;
  for k := 0 to tam-1 do
  begin
    y := l+k*dl;
    x := c+k*dc;
    for i := y-1 to y+1 do
      for j := x-1 to x+1 do
        if f.mapa[i,j] <> 0 then exit
  end;
  for k := 0 to tam-1 do f.mapa[l+k*dl,c+k*dc] := tam;
  f.restantes := f.restantes+tam;
  posicionar := true
end;

function montar(var f: TFrota; n: Integer): Boolean;
var tam,l,c,d: Integer;
begin
  montar := false;
  iniciar(f,n);
  for tam := 1 to Barcos do
  begin
    read(l,c,d);
    if not posicionar(f,n,l,c,d,tam) then exit
  end;
  montar := true
end;

function atirar(var f: TFrota; l,c: Integer; var acertou: Boolean): Boolean;
begin
  atirar := false;
  if f.mapa[l,c] < 0 then exit;
  acertou := f.mapa[l,c] > 0;
  if acertou then
  begin
    f.mapa[l,c] := -2;
    f.restantes := f.restantes-1
  end
  else f.mapa[l,c] := -1;
  atirar := true
end;

begin
  { Cada tabuleiro guarda zero para agua, o tamanho para uma celula
    de barco, -1 para tiro na agua e -2 para tiro em barco.
    Leia n e cinco trios linha, coluna, direcao para cada jogador,
    em ordem crescente de tamanho. Use 0 horizontal ou 1 vertical.
    Depois leia os alvos alternados. O par 0 0 encerra a disputa. }
  read(n);
  if (n < 7) or (n > Max) then exit;
  if not montar(a,n) or not montar(b,n) then
  begin
    writeln('Posicao de barco invalida.');
    exit
  end;
  jogador := 1;
  while (a.restantes > 0) and (b.restantes > 0) do
  begin
    read(l,c);
    if (l = 0) and (c = 0) then exit;
    if (l < 1) or (c < 1) or (l > n) or (c > n) then writeln('Tiro invalido.')
    else
    begin
      if jogador = 1 then
      begin
        if not atirar(b,l,c,acertou) then writeln('Tiro repetido.')
        else
        begin
          if acertou then writeln('1 acertou ',l,' ',c) else writeln('1 agua ',l,' ',c);
          jogador := 2
        end
      end
      else
      begin
        if not atirar(a,l,c,acertou) then writeln('Tiro repetido.')
        else
        begin
          if acertou then writeln('2 acertou ',l,' ',c) else writeln('2 agua ',l,' ',c);
          jogador := 1
        end
      end
    end
  end;
  if b.restantes = 0 then writeln('Vencedor: 1') else writeln('Vencedor: 2')
end.
