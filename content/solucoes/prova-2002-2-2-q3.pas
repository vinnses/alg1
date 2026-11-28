program raiz_por_newton;
const Max = 16;
type TVetor = array[0..Max] of Real;
var p,d: TVetor;
    n,nd,i,m: Integer;
    x,y,erro,den: Real;

procedure ler(var p: TVetor; var n: Integer);
var i: Integer;
begin
  read(n);
  if (n < 0) or (n > Max) then exit;
  for i := 0 to n do read(p[i])
end;

procedure derivar(var p: TVetor; n: Integer; var d: TVetor; var nd: Integer);
var i: Integer;
begin
  d[0] := 0;
  nd := 0;
  if n > 0 then
  begin
    nd := n-1;
    for i := 1 to n do d[i-1] := i*p[i]
  end
end;

function avaliar(var p: TVetor; n: Integer; x: Real): Real;
var i: Integer;
    r: Real;
begin
  r := 0;
  for i := n downto 0 do r := r*x+p[i];
  avaliar := r
end;

begin
{ Leia grau e coeficientes em ordem crescente, depois x inicial,
  tolerancia e numero maximo de iteracoes. }
ler(p,n);
if (n < 0) or (n > Max) then exit;
derivar(p,n,d,nd);
read(x,erro,m);
if (erro <= 0) or (m < 0) then exit;
for i := 1 to m do
begin
  y := avaliar(p,n,x);
  if y = 0 then break;
  den := avaliar(d,nd,x);
  if den = 0 then
  begin writeln('Derivada nula.'); exit end;
  y := x-y/den;
  if abs(y-x) < erro then
  begin x := y; break end;
  x := y
end;
writeln(x:0:6)
end.
