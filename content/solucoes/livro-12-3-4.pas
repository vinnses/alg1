program fila_circular;
const Max = 8; { Capacidade da demonstracao. }
type TItens = array[1..Max] of Integer;
     TFila = record
       itens: TItens;
       inicio,total: Integer;
     end;
var f: TFila;
    op,x: Integer;

procedure criar(var f: TFila);
begin
  f.inicio := 1; f.total := 0
end;

function tamanho(var f: TFila): Integer;
begin
  tamanho := f.total
end;

function vazia(var f: TFila): Boolean;
begin
  vazia := tamanho(f) = 0
end;

function cheia(var f: TFila): Boolean;
begin
  cheia := tamanho(f) = Max
end;

function posicao(var f: TFila; deslocamento: Integer): Integer;
begin
  posicao := (f.inicio-1+deslocamento) mod Max+1
end;

function inserir(var f: TFila; x: Integer): Boolean;
begin
  inserir := not cheia(f);
  if not cheia(f) then
  begin
    f.itens[posicao(f,f.total)] := x;
    f.total := f.total+1
  end
end;

function consultar(var f: TFila; var x: Integer): Boolean;
begin
  consultar := not vazia(f);
  if not vazia(f) then x := f.itens[f.inicio]
end;

procedure remover(var f: TFila);
begin
  if not vazia(f) then
  begin
    f.inicio := posicao(f,1);
    f.total := f.total-1
  end
end;

function retirar(var f: TFila; var x: Integer): Boolean;
begin
  retirar := consultar(f,x);
  remover(f)
end;

procedure mostrar(var f: TFila);
var i: Integer;
begin
  for i := 0 to f.total-1 do
  begin
    if i > 0 then write(' ');
    write(f.itens[posicao(f,i)])
  end;
  writeln
end;

begin
{ Operacoes: 1 insere, 2 tira, 3 consulta o inicio,
  4 mostra a fila, 5 mostra o tamanho, 6 remove, 0 termina. }
criar(f);
read(op);
while op <> 0 do
begin
  case op of
    1: begin read(x); if not inserir(f,x) then writeln('Fila cheia.') end;
    2: if retirar(f,x) then writeln(x) else writeln('Fila vazia.');
    3: if consultar(f,x) then writeln(x) else writeln('Fila vazia.');
    4: mostrar(f);
    5: writeln(tamanho(f));
    6: remover(f)
  end;
  read(op)
end
end.
