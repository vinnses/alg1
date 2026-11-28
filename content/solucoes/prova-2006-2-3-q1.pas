program matriz_inversa;
const Max = 16; { Limite de dimensao no simulador. }
type TMatriz = array[1..Max,1..Max] of Real;
var a,b: TMatriz;
    n: Integer;

procedure ler(var a: TMatriz; n,m: Integer);
var i,j: Integer;
begin
  for i := 1 to n do
    for j := 1 to m do read(a[i,j])
end;

function inversa(var a,b: TMatriz; n: Integer): Boolean;
var i,j,k: Integer;
    soma,esperado: Real;
begin
  inversa := false;
  for i := 1 to n do
    for j := 1 to n do
    begin
      soma := 0;
      for k := 1 to n do soma := soma+a[i,k]*b[k,j];
      esperado := 0;
      if i = j then esperado := 1;
      if abs(soma-esperado) > 0.000000001 then exit
    end;
  inversa := true
end;

begin
  read(n);
  if (n < 1) or (n > Max) then exit;
  ler(a,n,n);
  ler(b,n,n);
  if inversa(a,b,n) then writeln('sim') else writeln('nao')
end.
