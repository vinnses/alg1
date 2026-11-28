program valor_e_referencia;
var n: Integer;

procedure por_valor(x: Integer);
begin
  x := x+1;
  writeln('Valor na rotina: ',x)
end;

procedure por_referencia(var x: Integer);
begin
  x := x+1
end;

begin
  { A copia e local a rotina e pode mudar sem afetar a variavel do
    chamador. Com var, a rotina modifica a mesma posicao de memoria. }
  n := 10;
  por_valor(n);
  writeln('Depois do valor: ',n);
  por_referencia(n);
  writeln('Depois da referencia: ',n)
end.
