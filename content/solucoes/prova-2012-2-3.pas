program movimentos_na_regua;
const Max = 100; { Capacidade da demonstracao. }
type TVetor = array[1..Max] of Integer;
var a: TVetor;
    x,n,vazia,d: Integer;
    gerou: Boolean;

function ordenada(var a: TVetor; n: Integer): Boolean;
var i: Integer;
    viu_preta: Boolean;
begin
  viu_preta := false;
  ordenada := false;
  for i := 1 to n do
    if a[i] = 2 then viu_preta := true
    else if (a[i] = 1) and viu_preta then exit;
  ordenada := true
end;

procedure tentar(var a: TVetor; n,vazia,origem: Integer; var gerou: Boolean);
var i,x: Integer;
begin
  if (origem < 1) or (origem > n) then exit;
  if (abs(vazia-origem) = 2) and (a[origem] = a[(origem+vazia) div 2]) then exit;
  x := a[origem];
  a[origem] := 3; a[vazia] := x;
  for i := 1 to n do
  begin
    if i > 1 then write(' ');
    write(a[i])
  end;
  writeln;
  gerou := true;
  a[origem] := x; a[vazia] := 3
end;

begin
n := 0; vazia := 0;
read(x);
while x <> 0 do
begin
  if (n = Max) or (x < 1) or (x > 3) then exit;
  n := n+1; a[n] := x;
  if x = 3 then vazia := n;
  read(x)
end;
gerou := false;
if (vazia > 0) and not ordenada(a,n) then
  for d := 1 to 2 do
  begin
    tentar(a,n,vazia,vazia-d,gerou);
    tentar(a,n,vazia,vazia+d,gerou)
  end;
if not gerou then writeln('Nenhuma movimento eh possivel.')
end.
