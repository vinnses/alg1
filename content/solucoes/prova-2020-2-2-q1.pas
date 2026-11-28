program remove_trecho;
const Max = 100;
type TVetor = array[1..Max] of Integer;
var v: TVetor;
    x,n,num,pos: Integer;

procedure remove(var a: TVetor; var tam: Integer; pos,num: Integer);
var i: Integer;
begin
  if (num < 1) or (pos < 1) or (num > tam-pos+1) then exit;
  for i := pos to tam-num do a[i] := a[i+num];
  tam := tam-num
end;
procedure mostrar(var v: TVetor; n: Integer);
var i: Integer;
begin
  for i := 1 to n do
  begin
    if i > 1 then write(' ');
    write(v[i])
  end;
  writeln
end;

begin
n := 0;
read(x);
while x <> 0 do
begin
  if n = Max then exit;
  n := n+1; v[n] := x;
  read(x)
end;
read(num,pos);
remove(v,n,pos,num);
mostrar(v,n)
end.
