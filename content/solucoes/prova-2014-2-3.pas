program ordena_e_intercala_matrizes;
const Max = 10; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
     TUniao = array[1..Max,1..2*Max] of Integer;
     TVetor = array[1..Max*Max] of Integer;
var a,b: TMatriz;
    z: TUniao;
    va,vb: TVetor;
    n,i,j,k,pa,pb: Integer;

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
procedure ler_e_ordenar(var a: TMatriz; var v: TVetor; n: Integer);
var i,j,k: Integer;
begin
  k := 0;
  for i := 1 to n do
    for j := 1 to n do
    begin
      read(a[i,j]);
      k := k+1;
      v[k] := a[i,j]
    end;
  ordenar(v,k);
  for i := 1 to n do
    for j := 1 to n do a[i,j] := v[(i-1)*n+j]
end;

procedure imprimir(var a: TMatriz; n: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
  begin
    for j := 1 to n do
    begin
      if j > 1 then write(' ');
      write(a[i,j])
    end;
    writeln
  end
end;

begin
read(n);
if (n < 1) or (n > Max) then exit;
ler_e_ordenar(a,va,n);
ler_e_ordenar(b,vb,n);
writeln('Matriz A ordenada:');
imprimir(a,n);
writeln('Matriz B ordenada:');
imprimir(b,n);
pa := 1; pb := 1;
for i := 1 to n do
  for j := 1 to 2*n do
    if (pa <= n*n) and ((pb > n*n) or (va[pa] <= vb[pb])) then
    begin
      z[i,j] := va[pa];
      pa := pa+1
    end
    else
    begin
      z[i,j] := vb[pb];
      pb := pb+1
    end;
writeln('Matriz Z:');
for i := 1 to n do
begin
  for j := 1 to 2*n do
  begin
    if j > 1 then write(' ');
    write(z[i,j])
  end;
  writeln
end
end.
