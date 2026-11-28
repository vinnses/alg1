program equipes_e_habilidades;
const Max = 24; { Capacidade da demonstracao no simulador. }
type TItens = array[1..Max] of Integer;
     TConjunto = record
       v: TItens;
       tam: Integer;
     end;
     THabilidades = array[1..Max] of TConjunto;
var poderes: THabilidades;
    missao,equipe,melhor,lista: TConjunto;
    n: Integer;

procedure inicializar_conjunto(var c: TConjunto);
begin
  c.tam := 0
end;

function eh_vazio(var c: TConjunto): Boolean;
begin
  eh_vazio := c.tam = 0
end;

function cardinalidade(var c: TConjunto): Integer;
begin
  cardinalidade := c.tam
end;

function pertence(x: Integer; var c: TConjunto): Boolean;
var i: Integer;
begin
  i := 1;
  while (i <= c.tam) and (c.v[i] < x) do i := i+1;
  pertence := (i <= c.tam) and (c.v[i] = x)
end;

procedure inserir(x: Integer; var c: TConjunto);
var i: Integer;
begin
  if (c.tam = Max) or pertence(x,c) then exit;
  i := c.tam;
  while (i >= 1) and (c.v[i] > x) do
  begin
    c.v[i+1] := c.v[i];
    i := i-1
  end;
  c.v[i+1] := x;
  c.tam := c.tam+1
end;

procedure ler_conjunto(var c: TConjunto);
var x: Integer;
begin
  inicializar_conjunto(c);
  read(x);
  while x <> 0 do
  begin
    inserir(x,c);
    read(x)
  end
end;

procedure imprimir_conjunto(var c: TConjunto);
var i: Integer;
begin
  for i := 1 to c.tam do
  begin
    if i > 1 then write(' ');
    write(c.v[i])
  end;
  writeln
end;

function cobre_missao(var equipe,missao: TConjunto; var h: THabilidades; n: Integer): Boolean;
var i,j,heroi: Integer;
    encontrado: Boolean;
begin
  cobre_missao := false;
  for i := 1 to missao.tam do
  begin
    j := 1; encontrado := false;
    while (j <= equipe.tam) and not encontrado do
    begin
      heroi := equipe.v[j];
      if (heroi >= 1) and (heroi <= n) then encontrado := pertence(missao.v[i],h[heroi]);
      j := j+1
    end;
    if not encontrado then exit
  end;
  cobre_missao := true
end;

begin
{ O programa principal usa o TAD conjunto. Este arquivo inclui
  uma implementacao local para rodar sozinho no Playground. }
n := 0;
ler_conjunto(lista);
while not eh_vazio(lista) do
begin
  if n = Max then exit;
  n := n+1;
  poderes[n] := lista;
  ler_conjunto(lista)
end;
ler_conjunto(missao);
inicializar_conjunto(melhor);
ler_conjunto(equipe);
while not eh_vazio(equipe) do
begin
  if eh_vazio(melhor) or (cardinalidade(equipe) < cardinalidade(melhor)) then
    if cobre_missao(equipe,missao,poderes,n) then melhor := equipe;
  ler_conjunto(equipe)
end;
if eh_vazio(melhor) then writeln('NENHUMA')
else imprimir_conjunto(melhor)
end.
