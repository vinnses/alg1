program RaizDeNewton;
const Max = 4; { Grau máximo na demonstração. }
type TPolinomio = array[0..Max] of Real;
var p,d: TPolinomio; n,i,t,maximo: Integer; x,novo,eps,denominador: Real;

procedure derivar(var p: TPolinomio; n: Integer; var d: TPolinomio);
var i: Integer;
begin
  for i := 1 to n do d[i-1] := i*p[i]
end;

function valor(var p: TPolinomio; n: Integer; x: Real): Real;
var i: Integer; acumulado: Real;
begin
  acumulado := p[n];
  for i := n-1 downto 0 do acumulado := acumulado*x+p[i];
  valor := acumulado
end;

begin
read(n);
if (n < 2) or (n > Max) then exit;
for i := 0 to n do read(p[i]);
read(x,eps,maximo);
if eps <= 0 then exit;
derivar(p,n,d);
for t := 1 to maximo do
begin
  denominador := valor(d,n-1,x);
  if denominador = 0 then
  begin writeln('Derivada nula.'); exit end;
  novo := x - valor(p,n,x) / denominador;
  if abs(novo-x) < eps then
  begin x := novo; break end;
  x := novo
end;
writeln(x:0:6)
end.
