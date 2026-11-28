program remover_real_na_posicao;
const Max = 100;
type TVetor = array[1..Max] of Real;

var v: TVetor;
    n,p: Integer;

procedure remove(var v: TVetor; var n: Integer; p: Integer);
var i: Integer;
begin
  if (p < 1) or (p > n) then exit;
  for i := p to n-1 do v[i] := v[i+1];
  n := n-1
end;

function ler(var v: TVetor; var n: Integer): Boolean;
var i: Integer;
begin
  read(n);
  ler := (n >= 0) and (n <= Max);
  if (n < 0) or (n > Max) then exit;
  for i := 1 to n do read(v[i])
end;
procedure mostrar(var v: TVetor; n: Integer);
var i: Integer;
begin
  for i := 1 to n do
  begin
    if i > 1 then write(' ');
    write(v[i]:0:2)
  end;
  writeln
end;

begin
  if not ler(v,n) then exit;
  read(p);
  remove(v,n,p);
  mostrar(v,n)
end.
