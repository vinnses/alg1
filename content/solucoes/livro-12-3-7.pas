program polinomios;
const MaxGrau = 16; { Limite da demonstracao, incluindo o produto. }
type TCoeficientes = array[0..MaxGrau] of Real;
     TPolinomio = record
       grau: Integer;
       a: TCoeficientes;
     end;
var p,q,r: TPolinomio;
    x: Real;

procedure inicializar(var p: TPolinomio; grau: Integer);
var i: Integer;
begin
  p.grau := grau;
  for i := 0 to grau do p.a[i] := 0
end;

procedure ajustar_grau(var p: TPolinomio);
begin
  while (p.grau > 0) and (p.a[p.grau] = 0) do p.grau := p.grau-1
end;

function ler(var p: TPolinomio): Boolean;
var n,i: Integer;
begin
  read(n);
  ler := (n >= 0) and (n <= MaxGrau);
  if (n < 0) or (n > MaxGrau) then exit;
  inicializar(p,n);
  for i := 0 to n do read(p.a[i]);
  ajustar_grau(p)
end;

function avaliar(var p: TPolinomio; x: Real): Real;
var i: Integer;
    total: Real;
begin
  total := 0;
  for i := p.grau downto 0 do total := total*x+p.a[i];
  avaliar := total
end;

procedure derivar(var p,r: TPolinomio);
var i: Integer;
begin
  if p.grau = 0 then inicializar(r,0)
  else
  begin
    inicializar(r,p.grau-1);
    for i := 1 to p.grau do r.a[i-1] := i*p.a[i]
  end
end;

function avaliar_derivada(var p: TPolinomio; x: Real): Real;
var d: TPolinomio;
begin
  derivar(p,d);
  avaliar_derivada := avaliar(d,x)
end;

procedure somar(var p,q,r: TPolinomio);
var i,grau: Integer;
begin
  grau := p.grau;
  if q.grau > grau then grau := q.grau;
  inicializar(r,grau);
  for i := 0 to p.grau do r.a[i] := p.a[i];
  for i := 0 to q.grau do r.a[i] := r.a[i]+q.a[i];
  ajustar_grau(r)
end;

procedure multiplicar(var p,q,r: TPolinomio);
var i,j: Integer;
begin
  inicializar(r,p.grau+q.grau);
  for i := 0 to p.grau do
    for j := 0 to q.grau do r.a[i+j] := r.a[i+j]+p.a[i]*q.a[j];
  ajustar_grau(r)
end;

procedure mostrar(var p: TPolinomio);
var i: Integer;
begin
  for i := 0 to p.grau do
  begin
    if i > 0 then write(' ');
    write(p.a[i]:0:2)
  end;
  writeln
end;

begin
  { Leia cada grau seguido dos coeficientes em ordem crescente de expoente. }
  if not ler(p) then exit;
  if not ler(q) then exit;
  if p.grau+q.grau > MaxGrau then exit;
  multiplicar(p,q,r);
  mostrar(r);
  read(x);
  writeln(avaliar(r,x):0:2)
end.
