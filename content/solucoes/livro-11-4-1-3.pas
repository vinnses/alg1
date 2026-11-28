program ordem_dos_tipos;
{ Em Free Pascal, pode-se declarar Tamanho = (mini, medio, maxi).
  Para executar no simulador, use constantes nomeadas no lugar do enumerado. }
const mini = 0;
      medio = 1;
      maxi = 2;
type Tamanho = Integer;
     Ponto = record
       quantidade: Integer;
       corte: Tamanho;
     end;
var pedido: Ponto;

begin
  { A declaracao do enunciado usa Tamanho antes de declara-lo.
    Declare primeiro o tipo e depois o registro que depende dele. }
  pedido.quantidade := 3;
  pedido.corte := medio;
  if pedido.corte = medio then writeln(pedido.quantidade,' de tamanho medio')
end.
