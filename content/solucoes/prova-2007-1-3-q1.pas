program converte_para_registros_esparsos;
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
    i: Integer;

function ler(var a: TMatriz): Boolean;
var i,j: Integer;
begin
  read(a.lin,a.col);
  ler := false;
  if (a.lin < 1) or (a.lin > Max) or (a.col < 1) or (a.col > Max) then exit;
  for i := 1 to a.lin do
    for j := 1 to a.col do read(a.dados[i,j]);
  ler := true
end;

function compactar(var a: TMatriz): TEsparsa;
var r: TEsparsa;
    i,j,k: Integer;
begin
  r.lin := a.lin; r.col := a.col; k := 0;
  for i := 1 to a.lin do
    for j := 1 to a.col do
      if a.dados[i,j] <> 0 then
      begin
        k := k+1;
        r.dados[k].l := i;
        r.dados[k].c := j;
        r.dados[k].val := a.dados[i,j]
      end;
  r.tam := k;
  compactar := r
end;

begin
  if not ler(a) then exit;
  r := compactar(a);
  for i := 1 to r.tam do
    writeln(r.dados[i].l,' ',r.dados[i].c,' ',r.dados[i].val:0:1)
end.
