program busca_palavra_a_partir_da_posicao;
const Max = 120; { Capacidade da demonstracao. }
type TTexto = array[1..Max] of Char;

var a,b: TTexto;
    n,m,inicio: Integer;

procedure ler(var a: TTexto; n: Integer);
var i: Integer;
begin
  for i := 1 to n do read(a[i]);
  readln
end;

function igual(var a,b: TTexto; inicio,n: Integer): Boolean;
var i: Integer;
begin
  igual := false;
  for i := 1 to n do
    if a[inicio+i-1] <> b[i] then exit;
  igual := true
end;

function procurar(var a,b: TTexto; n,m,inicio: Integer): Integer;
var i: Integer;
begin
  procurar := 0;
  if (inicio < 1) or (m < 1) then exit;
  for i := inicio to n-m+1 do
    if igual(a,b,i,m) then
    begin
      procurar := i;
      exit
    end
end;

begin
  readln(n,m,inicio);
  if (n < 0) or (n > Max) or (m < 0) or (m > Max) then exit;
  ler(a,n); ler(b,m);
  writeln(procurar(a,b,n,m,inicio))
end.
