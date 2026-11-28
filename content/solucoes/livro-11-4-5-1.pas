program esparsas_com_registros;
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
var a,b: TMatriz;
    x,y: TEsparsa;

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

function imprimir_soma(var a,b: TEsparsa): Boolean;
var x,y: TMatriz;
    i,j: Integer;
begin
  imprimir_soma := false;
  if (a.lin <> b.lin) or (a.col <> b.col) then exit;
  x := expandir(a); y := expandir(b);
  for i := 1 to x.lin do
  begin
    for j := 1 to x.col do
    begin
      if j > 1 then write(' ');
      write((x.dados[i,j]+y.dados[i,j]):0:2)
    end;
    writeln
  end;
  imprimir_soma := true
end;

begin
  if not ler(a) or not ler(b) then exit;
  x := compactar(a);
  y := compactar(b);
  if not imprimir_soma(x,y) then writeln('Dimensoes diferentes.')
end.
