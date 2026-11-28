program misterio;
var n1,n2,n3: Integer;

function f(n1,n2: Integer): Integer;
var a: Integer;
begin
  a := n1;
  while a < n2 do a := a*2;
  f := a
end;

procedure p(var a,b: Integer; c: Integer);
var n1: Integer;
begin
  n1 := (a+b) mod c;
  if a < b then a := a+n1 else b := b+n1
end;

begin
  n1 := 10; n2 := 20; n3 := 4;
  p(n1,n2,n3);
  writeln(f(n1,n2))
end.
