program reconstroi_sequencia;
const Max = 100; { Capacidade da demonstracao. }
type TDigitos = array[-1..Max] of Integer;
var a,b,c: TDigitos;
    n,i: Integer;

procedure reconstruir(var a: TDigitos; n,primeiro: Integer; var b: TDigitos);
var i: Integer;
begin
  b[-1] := 0; b[0] := primeiro;
  for i := 0 to n-1 do
  begin
    b[i+1] := a[i]-b[i]-b[i-1];
    if (b[i+1] < 0) or (b[i+1] > 1) then
    begin b[0] := -1; exit end
  end;
  if b[n] <> 0 then b[0] := -1
end;

procedure decodificar(var a: TDigitos; n: Integer; var b,c: TDigitos);
begin
  reconstruir(a,n,0,b);
  reconstruir(a,n,1,c)
end;

procedure mostrar(var a: TDigitos; n: Integer);
var i: Integer;
begin
  if a[0] = -1 then write(-1)
  else for i := 0 to n-1 do write(a[i]);
  writeln
end;

begin
  { Leia o comprimento e os digitos separados por espacos. }
  read(n);
  if (n < 1) or (n > Max) then exit;
  for i := 0 to n-1 do read(a[i]);
  decodificar(a,n,b,c);
  mostrar(b,n);
  mostrar(c,n)
end.
