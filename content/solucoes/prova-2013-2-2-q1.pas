program somou_e_ultrapassou;
const Max = 100; { Capacidade da demonstracao. }
type TVetor = array[1..Max] of Integer;

var v,w: TVetor;
    i,n,m,x,limite: Integer;

procedure identificar(var a: TVetor; n: Integer; var b: TVetor; var m: Integer; limite: Integer);
var i: Integer;
    soma: LongInt;
begin
  soma := 0; m := 0;
  for i := 1 to n do
  begin
    soma := soma+a[i];
    if soma > limite then
    begin
      m := m+1;
      b[m] := a[i];
      soma := 0
    end
  end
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
read(limite);
identificar(v,n,w,m,limite);
mostrar(w,m)
end.
