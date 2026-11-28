program compara_sequencias_de_cores;
const Max = 20;
type TVetor = array[1..Max] of Integer;
     TUsadas = array[1..30] of Boolean;
var segredo,tentativa: TVetor;
    n,total,certas,erradas: Integer;

function ler(var a: TVetor; n: Integer): Boolean;
var i,x: Integer;
    usadas: TUsadas;
begin
  for i := 1 to 30 do usadas[i] := false;
  ler := true;
  for i := 1 to n do
  begin
    read(x);
    a[i] := x;
    if (x < 1) or (x > 30) then ler := false
    else if usadas[x] then ler := false
    else usadas[x] := true
  end
end;

function no_lugar(var a,b: TVetor; n: Integer): Integer;
var i,total: Integer;
begin
  total := 0;
  for i := 1 to n do
    if a[i] = b[i] then total := total+1;
  no_lugar := total
end;

function fora_do_lugar(var a,b: TVetor; n: Integer): Integer;
var i,j,total: Integer;
begin
  total := 0;
  for i := 1 to n do
    if a[i] <> b[i] then
      for j := 1 to n do
        if a[j] = b[i] then total := total+1;
  fora_do_lugar := total
end;

begin
  read(n);
  if (n < 1) or (n > Max) then exit;
  if not ler(segredo,n) then
  begin writeln('entrada invalida.'); exit end;
  certas := 0; total := 0;
  while certas < n do
    if not ler(tentativa,n) then writeln('entrada invalida.')
    else
    begin
      certas := no_lugar(segredo,tentativa,n);
      erradas := fora_do_lugar(segredo,tentativa,n);
      total := total+1;
      writeln('cores no lugar certo: ',certas,', cores no lugar errado: ',erradas,'.')
    end;
  writeln('Foram lidos ',total,' vetores.')
end.
