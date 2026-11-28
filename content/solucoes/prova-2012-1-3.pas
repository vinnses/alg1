program intercala_e_remove_duplicatas;
const Max = 100;
type TLista = array[1..2*Max] of Real;
var a,b,r: TLista;
    n,m,total: Integer;

function ler(var a: TLista; var n: Integer): Boolean;
var x: Real;
begin
  ler := false; n := 0;
  read(x);
  while x <> 0 do
  begin
    if n = Max then exit;
    n := n+1; a[n] := x;
    read(x)
  end;
  ler := true
end;

procedure intercalar(var a,b,r: TLista; n,m: Integer; var total: Integer);
var i: Integer;
begin
  total := 0; i := 1;
  while (i <= n) or (i <= m) do
  begin
    if i <= n then begin total := total+1; r[total] := a[i] end;
    if i <= m then begin total := total+1; r[total] := b[i] end;
    i := i+1
  end
end;

procedure remover_repetidos(var a: TLista; var n: Integer);
var i,j,unicos: Integer;
begin
  unicos := 0;
  for i := 1 to n do
  begin
    j := 1;
    while (j <= unicos) and (a[j] <> a[i]) do j := j+1;
    if j > unicos then
    begin unicos := unicos+1; a[unicos] := a[i] end
  end;
  n := unicos
end;

procedure mostrar(var a: TLista; n: Integer);
var i: Integer;
begin
  for i := 1 to n do
  begin
    if i > 1 then write(' ');
    write(a[i]:0:2)
  end;
  writeln
end;

begin
  if not ler(a,n) or not ler(b,m) then exit;
  intercalar(a,b,r,n,m,total);
  remover_repetidos(r,total);
  mostrar(a,n);
  mostrar(b,m);
  mostrar(r,total)
end.
