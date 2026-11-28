program operacoes_no_vetor_ordenado;
const Max = 100;
type TVetor = array[1..Max] of Real;

var v: TVetor;
    n,p,op: Integer;
    x: Real;

procedure remove(var v: TVetor; var n: Integer; p: Integer);
var i: Integer;
begin
  if (p < 1) or (p > n) then exit;
  for i := p to n-1 do v[i] := v[i+1];
  n := n-1
end;

procedure insere_ordenado(var v: TVetor; var n: Integer; x: Real);
var i: Integer;
begin
  if n = Max then exit;
  i := n;
  while (i >= 1) and (v[i] > x) do
  begin
    v[i+1] := v[i];
    i := i-1
  end;
  v[i+1] := x;
  n := n+1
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
function encontra(var v: TVetor; n: Integer; x: Real): Integer;
var i: Integer;
begin
  i := 1;
  while (i <= n) and (v[i] < x) do i := i+1;
  if (i <= n) and (v[i] = x) then encontra := i
  else encontra := 0
end;

begin
n := 0;
read(op);
while op <> 0 do
begin
  case op of
    1: begin
         read(x);
         if n = Max then writeln('Vetor cheio.')
         else insere_ordenado(v,n,x)
       end;
    2: begin
         read(x);
         p := encontra(v,n,x);
         if p = 0 then writeln('Valor inexistente.')
         else remove(v,n,p)
       end
    else writeln('Operacao invalida.')
  end;
  read(op)
end;
writeln('Vetor resultante');
mostrar(v,n)
end.
