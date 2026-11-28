program quantidades_e_custos;
const MaxTipos = 16; { Limites reduzidos para o simulador. }
      MaxMateriais = 20;
type TMaterial = array[1..MaxMateriais] of Integer;
     TPrecos = array[1..MaxMateriais] of Real;
     TProjetos = array[1..MaxTipos,1..MaxMateriais] of Integer;
var projetos: TProjetos;
    total: TMaterial;
    precos: TPrecos;
    n,m,p,i,j,codigo,casas: Integer;

function custo(var a: TProjetos; var p: TPrecos; i,m: Integer): Real;
var j: Integer;
    valor: Real;
begin
  valor := 0;
  for j := 1 to m do valor := valor+a[i,j]*p[j];
  custo := valor
end;

begin
{ Os dados de material.dat e preco.dat sao lidos pela entrada.
  Informe tipos e materiais, a matriz de quantidades e o numero
  de precos. Cada preco vem como par codigo, valor.
  Materiais sem preco cadastrado nao entram na parcela conhecida. }
read(n,m);
if (n < 1) or (n > MaxTipos) or (m < 1) or (m > MaxMateriais) then exit;
for j := 1 to m do
begin
  precos[j] := 0;
  total[j] := 0
end;
for i := 1 to n do
  for j := 1 to m do read(projetos[i,j]);
read(p);
for i := 1 to p do
begin
  read(codigo);
  if (codigo < 1) or (codigo > m) then exit;
  read(precos[codigo])
end;
for i := 1 to n do writeln(i,' ',custo(projetos,precos,i,m):0:2);
for i := 1 to n do
begin
  read(casas);
  for j := 1 to m do total[j] := total[j]+casas*projetos[i,j]
end;
for j := 1 to m do writeln(j,' ',total[j])
end.
