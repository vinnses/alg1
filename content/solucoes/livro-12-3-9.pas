program sudoku_com_conjuntos;
type TItens = array[1..9] of Boolean;
     TConjunto = record
       v: TItens;
     end;
     TTabuleiro = array[1..9,1..9] of Integer;
var a: TTabuleiro;
    i,j: Integer;

{ Implementacao local do TAD para a execucao no simulador.
  O universo do conjunto e formado pelos digitos de 1 a 9. }
procedure inicializar(var c: TConjunto);
var i: Integer;
begin
  for i := 1 to 9 do c.v[i] := false
end;

function pertence(x: Integer; var c: TConjunto): Boolean;
begin
  pertence := c.v[x]
end;

procedure insere(x: Integer; var c: TConjunto);
begin
  c.v[x] := true
end;

function inclui_digito(x: Integer; var vistos: TConjunto): Boolean;
begin
  inclui_digito := false;
  if (x < 1) or (x > 9) or pertence(x,vistos) then exit;
  insere(x,vistos);
  inclui_digito := true
end;

function correto(var t: TTabuleiro): Boolean;
var vistos: TConjunto;
    i,j,l,c: Integer;
begin
  correto := false;
  for i := 1 to 9 do
  begin
    inicializar(vistos);
    for j := 1 to 9 do
      if not inclui_digito(t[i,j],vistos) then exit;
    inicializar(vistos);
    for j := 1 to 9 do
      if not inclui_digito(t[j,i],vistos) then exit
  end;
  for l := 0 to 2 do
    for c := 0 to 2 do
    begin
      inicializar(vistos);
      for i := 1 to 3 do
        for j := 1 to 3 do
          if not inclui_digito(t[3*l+i,3*c+j],vistos) then exit
    end;
  correto := true
end;

begin
  for i := 1 to 9 do
    for j := 1 to 9 do read(a[i,j]);
  if correto(a) then writeln('Correto') else writeln('Incorreto')
end.
