program ponto_em_identificadores;
type TPonto = record
       x: Integer;
     end;
var p: TPonto;
    outro_x: Integer;

begin
  { Se p.x tambem fosse permitido como nome de uma variavel, a expressao
    p.x poderia indicar essa variavel inteira ou o campo x do registro p.
    Aqui usamos outro_x como nome separado para mostrar os dois valores. }
  p.x := 10;
  outro_x := 20;
  writeln(p.x,' ',outro_x)
end.
