program conta_vizinhos_q3;
const Max = 16; { Dimensao reduzida para o simulador. }
type TTabuleiro = array[0..Max+1,0..Max+1] of Integer;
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
  { Na borda, a soma direta original acessaria fora da matriz.
    Acrescente uma margem de zeros e preserve a mesma formula. }
  read(n,m);
  if (n < 1) or (n > Max) or (m < 1) or (m > Max) then exit;

  for i := 0 to n+1 do
  begin a[i,0] := 0; a[i,m+1] := 0 end;
  for j := 0 to m+1 do
  begin a[0,j] := 0; a[n+1,j] := 0 end;
  for i := 1 to n do
    for j := 1 to m do read(a[i,j]);
  read(l,c);
  if (l < 1) or (l > n) or (c < 1) or (c > m) then exit;
  writeln(vizinhos(a,l,c))
end.
