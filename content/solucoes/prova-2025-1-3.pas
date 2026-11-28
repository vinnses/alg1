program percurso;
const Max = 128; { Capacidade da demonstracao no simulador. }
type TItens = array[1..Max] of LongInt;
     TConjunto = record
       itens: TItens;
       total: Integer;
     end;
var visitadas: TConjunto;
    cidade: LongInt;
    valido: Boolean;

procedure inicializar_conjunto(var c: TConjunto);
begin
  c.total := 0
end;

function pertence(x: LongInt; var c: TConjunto): Boolean;
var i: Integer;
begin
  i := 1;
  while (i <= c.total) and (c.itens[i] <> x) do i := i+1;
  pertence := i <= c.total
end;

procedure inserir_conjunto(x: LongInt; var c: TConjunto);
begin
  if (c.total < Max) and not pertence(x,c) then
  begin
    c.total := c.total+1;
    c.itens[c.total] := x
  end
end;

begin
inicializar_conjunto(visitadas);
valido := true;
read(cidade);
while (cidade <> 0) and valido do
begin
  if cidade <> 1 then
    if pertence(cidade,visitadas) then valido := false
    else if visitadas.total = Max then
    begin
      writeln('Limite da demonstracao atingido.');
      exit
    end
    else inserir_conjunto(cidade,visitadas);
  if valido then read(cidade)
end;
if valido then writeln('VALIDO') else writeln('INVALIDO')
end.
