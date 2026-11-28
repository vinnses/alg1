program encontra_padrao_pgm;
const Max = 12; { Dimensao reduzida para a visualizacao. }
type TPixels = array[1..Max,1..Max] of Integer;
     TImagem = record
       col,lin,maior: Integer;
       m: TPixels;
     end;

var original,padrao: TImagem;
    i,j: Integer;

function ler(var a: TImagem): Boolean;
var assinatura: String;
    i,j: Integer;
begin
  ler := false;
  readln(assinatura);
  if assinatura <> 'P2' then exit;
  read(a.col,a.lin,a.maior);
  if (a.col < 1) or (a.col > Max) or (a.lin < 1) or (a.lin > Max) then exit;
  for i := 1 to a.lin do
    for j := 1 to a.col do read(a.m[i,j]);
  readln;
  ler := true
end;


function corresponde(var a,p: TImagem; l,c: Integer): Boolean;
var i,j: Integer;
begin
  corresponde := false;
  for i := 1 to p.lin do
    for j := 1 to p.col do
      if (p.m[i,j] <> -1) and (p.m[i,j] <> a.m[l+i-1,c+j-1]) then exit;
  corresponde := true
end;

begin
  if not ler(original) then exit;
  if not ler(padrao) then exit;
  for i := 1 to original.lin-padrao.lin+1 do
    for j := 1 to original.col-padrao.col+1 do
      if corresponde(original,padrao,i,j) then writeln(j,' ',i)
end.
