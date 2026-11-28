program formigas_no_graveto;
const Max = 64; { Comprimento reduzido para o simulador. }
type TGraveto = array[1..Max] of Integer;
var a: TGraveto;
    n,x,i,p,d,t: Integer;

procedure avancar(var a: TGraveto; n: Integer; var x: Integer);
var p,destino,d: Integer;
begin
  p := 1;
  while p <= n do
  begin
    d := a[p];
    if d <> 0 then
    begin
      destino := p+d;
      if (destino < 1) or (destino > n) then
      begin a[p] := 0; x := x-1 end
      else if a[destino] <> 0 then a[p] := -d
      else
      begin
        a[destino] := d;
        a[p] := 0;
        if d = 1 then p := p+1
      end
    end;
    p := p+1
  end
end;

procedure mostrar(var a: TGraveto; n: Integer);
var i: Integer;
begin
  for i := 1 to n do
    if a[i] = -1 then write('<')
    else if a[i] = 1 then write('>') else write('_');
  writeln
end;

begin
read(n,x);
if (n < 0) or (n > Max) or (x < 0) or (x > n) then exit;
for i := 1 to n do a[i] := 0;
for i := 1 to x do
begin
  read(p,d);
  if (p < 1) or (p > n) or ((d <> -1) and (d <> 1)) or (a[p] <> 0) then exit;
  a[p] := d
end;
{ A amostra da prova conta o estado inicial como o primeiro quadro. }
t := 0;
if x > 0 then
begin
  mostrar(a,n);
  t := 1;
  while x > 0 do
  begin
    avancar(a,n,x);
    mostrar(a,n);
    t := t+1
  end
end;
writeln(t)
end.
