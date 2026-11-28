program maior_retangulo_crescente;
const Max = 16; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
var a: TMatriz;
    n,m,i,j: Integer;

function maior_area(var a: TMatriz; linhas,colunas: Integer): Integer;
var esq,dir,i,j,altura,largura,area,melhor: Integer;
    crescente: Boolean;
begin
  melhor := 0;
  for esq := 1 to colunas do
    for dir := esq to colunas do
    begin
      largura := dir-esq+1;
      altura := 0;
      for i := 1 to linhas do
      begin
        crescente := true;
        for j := esq+1 to dir do
          if a[i,j] <= a[i,j-1] then crescente := false;
        if not crescente then altura := 0
        else
        begin
          if (altura > 0) and (a[i,esq] <= a[i-1,dir]) then altura := 0;
          altura := altura+1;
          area := largura*altura;
          if area > melhor then melhor := area
        end
      end
    end;
  maior_area := melhor
end;

begin
read(n,m);
while (n <> 0) or (m <> 0) do
begin
  if (n < 1) or (m < 1) or (n > Max) or (m > Max) then exit;
  for i := 1 to n do
    for j := 1 to m do read(a[i,j]);
  writeln(maior_area(a,n,m));
  read(n,m)
end
end.
