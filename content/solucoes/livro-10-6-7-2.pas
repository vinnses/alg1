program matriz_inca;
const Max = 16; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
var a: TMatriz;
    n,i,j,topo,fundo,esq,dir,esperado: Integer;
    inca: Boolean;

procedure confere(linha,coluna: Integer);
begin
  if a[linha,coluna] <> esperado then inca := false;
  esperado := esperado+1
end;

begin
read(n);
if (n < 1) or (n > Max) then exit;
for i := 1 to n do
  for j := 1 to n do read(a[i,j]);

topo := 1; fundo := n; esq := 1; dir := n;
esperado := a[1,1];
inca := true;
while inca and (topo <= fundo) and (esq <= dir) do
begin
  for j := esq to dir do confere(topo,j);
  topo := topo+1;
  for i := topo to fundo do confere(i,dir);
  dir := dir-1;
  if topo <= fundo then
  begin
    for j := dir downto esq do confere(fundo,j);
    fundo := fundo-1
  end;
  if esq <= dir then
  begin
    for i := fundo downto topo do confere(i,esq);
    esq := esq+1
  end
end;
if inca then writeln('A matriz eh inca')
else writeln('A matriz nao eh inca')
end.
