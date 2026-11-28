program OperacoesOrdenadas;
const Max = 10; { Capacidade da demonstração. }
type TVetor = array[1..Max] of Real;
var v: TVetor; n,op,p,i: Integer; x: Real;

procedure imprimir(var v: TVetor; n: Integer);
var i: Integer;
begin
  for i := 1 to n do
  begin
    if i > 1 then write(' ');
    write(v[i]:0:1)
  end;
  writeln
end;

begin
n := 0; read(op);
while op <> 0 do
begin
  if (op = 1) or (op = 2) then
  begin
    read(x);
    p := 1;
    while (p <= n) and (v[p] < x) do p := p + 1;
    if op = 1 then
    begin
      if n = Max then writeln('erro')
      else
      begin
        for i := n downto p do v[i+1] := v[i];
        v[p] := x; n := n+1;
        imprimir(v,n)
      end
    end
    else if (p > n) or (v[p] <> x) then writeln('erro')
    else
    begin
      for i := p to n-1 do v[i] := v[i+1];
      n := n-1; imprimir(v,n)
    end
  end;
  read(op)
end;
imprimir(v,n)
end.
