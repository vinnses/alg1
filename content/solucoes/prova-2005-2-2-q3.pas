program substring_ate_ponto;
const Max = 80;
type TTexto = array[1..Max] of Char;
var a,b: TTexto;
    n,m,p: Integer;

function ler(var a: TTexto; var n: Integer): Boolean;
var x: Char;
begin
  ler := false; n := 0;
  read(x);
  while x <> '.' do
  begin
    if n = Max then exit;
    n := n+1; a[n] := x;
    read(x)
  end;
  ler := true
end;

function localizar(var a,b: TTexto; n,m: Integer): Integer;
var i,j: Integer;
begin
  localizar := 0;
  for i := 1 to n-m+1 do
  begin
    j := 1;
    while (j <= m) and (a[i+j-1] = b[j]) do j := j+1;
    if j > m then
    begin localizar := i; exit end
  end
end;

begin
  if not ler(a,n) or not ler(b,m) then exit;
  p := localizar(a,b,n,m);
  if p = 0 then writeln('Nao eh substring.')
  else writeln('O segundo string comeca na posicao ',p,' do primeiro.')
end.
