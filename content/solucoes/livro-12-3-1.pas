program operacoes_com_racionais;
type TRacional = record
       num,den: Int64;
     end;
var a,b,r: TRacional;

function mdc(a,b: Int64): Int64;
var resto: Int64;
begin
  a := abs(a); b := abs(b);
  while b <> 0 do
  begin
    resto := a mod b;
    a := b; b := resto
  end;
  mdc := a
end;

function simplificar(n,d: Int64): TRacional;
var divisor: Int64;
    r: TRacional;
begin
  divisor := mdc(n,d);
  if d < 0 then divisor := -divisor;
  r.num := n div divisor;
  r.den := d div divisor;
  simplificar := r
end;

function somar(a,b: TRacional): TRacional;
begin
  somar := simplificar(a.num*b.den+b.num*a.den,a.den*b.den)
end;

function subtrair(a,b: TRacional): TRacional;
begin
  subtrair := simplificar(a.num*b.den-b.num*a.den,a.den*b.den)
end;

function multiplicar(a,b: TRacional): TRacional;
begin
  multiplicar := simplificar(a.num*b.num,a.den*b.den)
end;

function dividir(a,b: TRacional; var r: TRacional): Boolean;
begin
  dividir := b.num <> 0;
  if b.num <> 0 then r := simplificar(a.num*b.den,a.den*b.num)
end;

procedure mostrar(r: TRacional);
begin
  writeln(r.num,'/',r.den)
end;

begin
read(a.num,a.den,b.num,b.den);
if (a.den = 0) or (b.den = 0) then
begin
  writeln('Denominador zero.');
  exit
end;
a := simplificar(a.num,a.den);
b := simplificar(b.num,b.den);
r := somar(a,b); mostrar(r);
r := subtrair(a,b); mostrar(r);
r := multiplicar(a,b); mostrar(r);
if dividir(a,b,r) then mostrar(r)
else writeln('Divisao por zero.')
end.
