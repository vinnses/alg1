program imprime_matriz_esparsa;
const Max = 12; { Dimensao reduzida para a visualizacao. }
      MaxEsp = Max*Max;
type TGrade = array[1..Max,1..Max] of Real;
     TMatriz = record
       lin,col: Integer;
       dados: TGrade;
     end;
     TElemento = record
       l,c: Integer;
       val: Real;
     end;
     TItens = array[1..MaxEsp] of TElemento;
     TEsparsa = record
       lin,col,tam: Integer;
       dados: TItens;
     end;

var a: TMatriz;
    r: TEsparsa;
    i,j: Integer;

function expandir(var a: TEsparsa): TMatriz;
var r: TMatriz;
    i,j,k: Integer;
begin
  r.lin := a.lin; r.col := a.col;
  for i := 1 to r.lin do
    for j := 1 to r.col do r.dados[i,j] := 0;
  for k := 1 to a.tam do r.dados[a.dados[k].l,a.dados[k].c] := a.dados[k].val;
  expandir := r
end;

begin
{ Leia dimensoes, numero de elementos nao nulos, e os
  trios linha, coluna e valor que compoem o vetor esparso. }
read(r.lin,r.col,r.tam);
if (r.lin < 1) or (r.lin > Max) or (r.col < 1) or (r.col > Max) or
   (r.tam < 0) or (r.tam > MaxEsp) then exit;
for i := 1 to r.tam do
begin
  read(r.dados[i].l,r.dados[i].c,r.dados[i].val);
  if (r.dados[i].l < 1) or (r.dados[i].l > r.lin) or
     (r.dados[i].c < 1) or (r.dados[i].c > r.col) then exit
end;
a := expandir(r);
for i := 1 to a.lin do
begin
  for j := 1 to a.col do
  begin
    if j > 1 then write(' ');
    write(a.dados[i,j]:0:1)
  end;
  writeln
end
end.
