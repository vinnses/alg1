program comparacao_de_trocas;
const Max = 32; { Capacidade da demonstracao. }
type TVetor = array[1..Max] of Integer;
var a,b: TVetor;
    n,i: Integer;

procedure trocar(var a,b: Integer);
var x: Integer;
begin
  x := a; a := b; b := x
end;

function bolha(var a: TVetor; n: Integer): Integer;
var i,j,total: Integer;
begin
  total := 0;
  for i := n downto 2 do
    for j := 1 to i-1 do
      if a[j] > a[j+1] then
      begin trocar(a[j],a[j+1]); total := total+1 end;
  bolha := total
end;

function selecao(var a: TVetor; n: Integer): Integer;
var i,j,menor,total: Integer;
begin
  total := 0;
  for i := 1 to n-1 do
  begin
    menor := i;
    for j := i+1 to n do
      if a[j] < a[menor] then menor := j;
    if menor <> i then
    begin trocar(a[i],a[menor]); total := total+1 end
  end;
  selecao := total
end;

begin
  { A bolha corrige uma inversao a cada troca. Para valores decrescentes,
    ha n*(n-1)/2 inversoes. A selecao coloca minimo e maximo em lugares
    corretos a cada troca, ate sobrar no maximo um elemento: n div 2. }
  read(n);
  if (n < 1) or (n > Max) then exit;
  for i := 1 to n do read(a[i]);
  b := a;
  writeln('Bolha: ',bolha(a,n));
  writeln('Selecao: ',selecao(b,n))
end.
