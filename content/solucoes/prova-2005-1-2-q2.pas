program ordenar_e_intercalar_dois_vetores;
const Max = 100;
type TVetor = array[1..Max] of Integer;
var a,b: TVetor;
    n,m: Integer;

function ler(var a: TVetor; var n: Integer): Boolean;
var i: Integer;
begin
  read(n);
  ler := (n >= 0) and (n <= Max);
  if (n < 0) or (n > Max) then exit;
  for i := 1 to n do read(a[i])
end;

function ordenado(var a: TVetor; n: Integer): Boolean;
var i: Integer;
begin
  ordenado := false;
  for i := 2 to n do
    if a[i] < a[i-1] then exit;
  ordenado := true
end;
procedure ordenar(var v: TVetor; n: Integer);
var i,j,x: Integer;
begin
  for i := 2 to n do
  begin
    x := v[i]; j := i - 1;
    while (j > 0) and (v[j] > x) do
    begin
      v[j+1] := v[j];
      j := j - 1
    end;
    v[j+1] := x
  end
end;
procedure intercalar(var a,b: TVetor; n,m: Integer);
var i,j: Integer;
begin
  i := 1; j := 1;
  while (i <= n) or (j <= m) do
  begin
    if (i > 1) or (j > 1) then write(' ');
    if (i <= n) and ((j > m) or (a[i] <= b[j])) then
    begin write(a[i]); i := i+1 end
    else
    begin write(b[j]); j := j+1 end
  end;
  writeln
end;

begin
  if not ler(a,n) or not ler(b,m) then exit;
  if not ordenado(a,n) then ordenar(a,n);
  if not ordenado(b,m) then ordenar(b,m);
  intercalar(a,b,n,m)
end.
