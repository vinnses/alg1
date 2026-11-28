program ligacoes_com_menos_cruzamentos;
const MaxPontos = 18;
      MaxLigacoes = 12; { Dimensoes da demonstracao no simulador. }
type TLigacao = record
       esq,dir,nivel: Integer;
     end;
     TLigacoes = array[1..MaxLigacoes] of TLigacao;
     TMapa = array[1..MaxLigacoes,1..MaxPontos] of Char;
var lig: TLigacoes;
    mapa: TMapa;
    n,x,y,i,largura,altura: Integer;

    j,nivel: Integer;
    aux: TLigacao;

procedure limpar(var a: TMapa; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do a[i,j] := ' '
end;

procedure marcar(var a: TMapa; l,c: Integer; simbolo: Char);
begin
  if a[l,c] = ' ' then a[l,c] := simbolo
  else if a[l,c] <> simbolo then a[l,c] := 'x'
end;

procedure desenhar(var a: TMapa; lig: TLigacao);
var i: Integer;
begin
  for i := 1 to lig.nivel-1 do
  begin
    marcar(a,i,lig.esq,'|');
    marcar(a,i,lig.dir,'|')
  end;
  marcar(a,lig.nivel,lig.esq,'+');
  for i := lig.esq+1 to lig.dir-1 do marcar(a,lig.nivel,i,'-');
  marcar(a,lig.nivel,lig.dir,'+')
end;

procedure mostrar(var a: TMapa; altura,largura: Integer);
var i,j: Integer;
begin
  for i := altura downto 1 do
  begin
    for j := 1 to largura do write(a[i,j]);
    writeln
  end
end;

begin
n := 0; largura := 0; altura := 0;
read(x,y);
while (x <> 0) or (y <> 0) do
begin
  if (n = MaxLigacoes) or (x < 1) or (y < 1) or
     (x > MaxPontos) or (y > MaxPontos) then exit;
  n := n+1;
  if x < y then begin lig[n].esq := x; lig[n].dir := y end
  else begin lig[n].esq := y; lig[n].dir := x end;
  if lig[n].dir > largura then largura := lig[n].dir;
  read(x,y)
end;
  { Um par externo fica acima dos pares que ele contem.
  Pares com extremos alternados se cruzam qualquer que seja a ordem. }
for i := 2 to n do
begin
  aux := lig[i]; j := i-1;
  while (j > 0) and (lig[j].dir-lig[j].esq > aux.dir-aux.esq) do
  begin
    lig[j+1] := lig[j]; j := j-1
  end;
  lig[j+1] := aux
end;
for i := 1 to n do
begin
  nivel := 1;
  for j := 1 to i-1 do
    if (lig[j].dir >= lig[i].esq) and (lig[j].esq <= lig[i].dir) and
       (lig[j].nivel >= nivel) then nivel := lig[j].nivel+1;
  lig[i].nivel := nivel;
  if nivel > altura then altura := nivel
end;
limpar(mapa,altura,largura);
for i := 1 to n do desenhar(mapa,lig[i]);
mostrar(mapa,altura,largura)
end.
