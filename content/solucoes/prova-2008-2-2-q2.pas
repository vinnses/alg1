program conta_palavra_na_frase;
const Max = 120; { Capacidade da demonstracao. }
type TTexto = array[1..Max] of Char;

var a,b: TTexto;
    n,m,i,total: Integer;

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


procedure contar(var a,b: TTexto; n,m: Integer; var total: Integer);
var i: Integer;
begin
  total := 0;
  for i := 1 to n-m+1 do
    if igual(a,b,i,m) then total := total+1
end;

begin
  readln(n,m);
  if (n < 0) or (n > Max) or (m < 1) or (m > Max) then exit;
  ler(a,n); ler(b,m);
  contar(a,b,n,m,total);
  writeln('Ocorrencias: ',total);
  write('Posicoes:');
  for i := 1 to n-m+1 do
    if igual(a,b,i,m) then write(' ',i);
  writeln
end.
