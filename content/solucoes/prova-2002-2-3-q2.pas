program conta_vizinhos_q2;
const Max = 16; { Dimensao reduzida para o simulador. }
type TTabuleiro = array[1..Max,1..Max] of Integer;
var a: TTabuleiro;
    n,m,i,j,l,c: Integer;

{ Oito vizinhos, com 1 para celula viva e 0 para vazia. }
function vizinhos(var a: TTabuleiro; l,c: Integer): Integer;
begin
  vizinhos := a[l-1,c-1]+a[l-1,c]+a[l-1,c+1]+
              a[l,c-1]+a[l,c+1]+
              a[l+1,c-1]+a[l+1,c]+a[l+1,c+1]
end;

begin
  { A soma direta vale para uma posicao interior. }
  read(n,m);
  if (n < 1) or (n > Max) or (m < 1) or (m > Max) then exit;
  for i := 1 to n do
    for j := 1 to m do read(a[i,j]);
  read(l,c);
  if (l < 2) or (l > n-1) or (c < 2) or (c > m-1) then exit;
  writeln(vizinhos(a,l,c))
end.
