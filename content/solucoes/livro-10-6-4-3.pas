program marca_padrao_pgm;
const Max = 12; { Dimensao reduzida para a visualizacao. }
type TPixels = array[1..Max,1..Max] of Integer;
     TImagem = record
       col,lin,maior: Integer;
       m: TPixels;
     end;

var original,padrao,destino: TImagem;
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

procedure imprimir(var a: TImagem);
var i,j: Integer;
begin
  writeln('P2');
  writeln(a.col,' ',a.lin);
  writeln(a.maior);
  for i := 1 to a.lin do
  begin
    for j := 1 to a.col do
    begin
      if j > 1 then write(' ');
      write(a.m[i,j])
    end;
    writeln
  end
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

procedure gravar(var a: TImagem; l,c: Integer);
begin
  if (l >= 1) and (l <= a.lin) and (c >= 1) and (c <= a.col) then a.m[l,c] := a.maior
end;

procedure borda(var a: TImagem; l,c,altura,largura: Integer);
var i,j: Integer;
begin
  for j := c-1 to c+largura do
  begin
    gravar(a,l-1,j);
    gravar(a,l+altura,j)
  end;
  for i := l to l+altura-1 do
  begin
    gravar(a,i,c-1);
    gravar(a,i,c+largura)
  end
end;

begin
  if not ler(original) then exit;
  if not ler(padrao) then exit;
  destino := original;
  for i := 1 to original.lin-padrao.lin+1 do
    for j := 1 to original.col-padrao.col+1 do
      if corresponde(original,padrao,i,j) then borda(destino,i,j,padrao.lin,padrao.col);
  imprimir(destino)
end.
