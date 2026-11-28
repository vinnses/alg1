program produto_matriz_por_vetor;
const Max = 16; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Real;
     TVetor = array[1..Max] of Real;
var a: TMatriz;
    v,r: TVetor;
    m,n,i,j: Integer;

procedure produto(var a: TMatriz; var v,r: TVetor; m,n: Integer);
var i,j: Integer;
    s: Real;
begin
  for i := 1 to m do
  begin
    s := 0;
    for j := 1 to n do s := s+a[i,j]*v[j];
    r[i] := s
  end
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
  read(m,n);
  if (m < 1) or (m > Max) or (n < 1) or (n > Max) then exit;
  for i := 1 to m do
    for j := 1 to n do read(a[i,j]);
  for i := 1 to n do read(v[i]);
  produto(a,v,r,m,n);
  mostrar(r,m)
end.
