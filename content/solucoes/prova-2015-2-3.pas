program valores_correspondentes;
const Max = 16; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
     TVetor = array[1..Max*Max] of Integer;
var a: TMatriz;
    v: TVetor;
    d,i,j,n: Integer;

procedure correspondentes(var a: TMatriz; d: Integer; var v: TVetor; var n: Integer);
var i,j: Integer;
begin
  n := 0;
  for i := 1 to d do
    for j := i to d do
      if a[i,j] = a[j,i] then
      begin n := n+1; v[n] := a[i,j] end
end;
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
end;procedure mostrar(var v: TVetor; n: Integer);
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
  read(d);
  if (d < 1) or (d > Max) then exit;
  for i := 1 to d do
    for j := 1 to d do read(a[i,j]);
  correspondentes(a,d,v,n);
  ordenar(v,n);
  mostrar(v,n)
end.
