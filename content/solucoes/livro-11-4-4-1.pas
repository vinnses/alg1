program imagem_binarizada_compactada;
const Max = 12; { Dimensao reduzida para a visualizacao. }
type TPixels = array[1..Max,1..Max] of Integer;
     TImagem = record
       col,lin,maior: Integer;
       m: TPixels;
     end;

     TSerie = array[1..Max*Max] of Integer;
     TCompactada = record
       v: TSerie;
       tam,lin,col: Integer;
     end;
var imagem: TImagem;
    compacta: TCompactada;
    n,i,j: Integer;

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

function media(var a: TImagem): Integer;
var i,j: Integer;
    soma: LongInt;
begin
  soma := 0;
  for i := 1 to a.lin do
    for j := 1 to a.col do soma := soma+a.m[i,j];
  media := soma div (a.lin*a.col)
end;

procedure binarizar(var a: TImagem; limiar: Integer);
var i,j: Integer;
begin
  a.maior := 1;
  for i := 1 to a.lin do
    for j := 1 to a.col do
      if a.m[i,j] > limiar then a.m[i,j] := 1
      else a.m[i,j] := 0
end;

procedure acrescentar(var c: TCompactada; valor: Integer);
begin
  c.tam := c.tam+1;
  c.v[c.tam] := valor
end;

procedure compactar(var a: TImagem; var c: TCompactada);
var i,j,uns: Integer;
begin
  c.tam := 0; c.lin := a.lin; c.col := a.col;
  uns := 0;
  for i := 1 to a.lin do
    for j := 1 to a.col do
      if a.m[i,j] = 1 then uns := uns+1
      else
      begin
        if uns > 0 then acrescentar(c,uns);
        uns := 0;
        acrescentar(c,0)
      end;
  if uns > 0 then acrescentar(c,uns)
end;

procedure imprimir_compactada(var c: TCompactada);
var i,j,quantidade,valor,coluna: Integer;
begin
  writeln('P2');
  writeln(c.col,' ',c.lin);
  writeln(1);
  coluna := 1;
  for i := 1 to c.tam do
  begin
    quantidade := c.v[i];
    valor := 1;
    if quantidade = 0 then
    begin quantidade := 1; valor := 0 end;
    for j := 1 to quantidade do
    begin
      if coluna > 1 then write(' ');
      write(valor);
      if coluna = c.col then
      begin writeln; coluna := 1 end
      else coluna := coluna+1
    end
  end
end;

begin
readln(n);
for i := 1 to n do
begin
  if not ler(imagem) then exit;
  binarizar(imagem,media(imagem));
  imprimir(imagem);
  compactar(imagem,compacta);
  writeln(compacta.tam);
  for j := 1 to compacta.tam do
  begin
    if j > 1 then write(' ');
    write(compacta.v[j])
  end;
  writeln;
  imprimir_compactada(compacta)
end
end.
