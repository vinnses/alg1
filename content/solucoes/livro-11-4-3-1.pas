program cadastro_por_departamento;
const Capacidade = 32; { Capacidade da demonstracao no simulador. }
      MaxDeptos = 8;
type TFuncionario = record
       numero,nivel,depto,proximo: Integer;
       ativo: Boolean;
     end;
     TDepto = record
       codigo,inicio: Integer;
       nome: String;
     end;
     TFuncionarios = array[0..Capacidade-1] of TFuncionario;
     TDeptos = array[1..MaxDeptos] of TDepto;
var pessoal: TFuncionarios;
    setores: TDeptos;
    n,d,i,op,numero,nivel,velho,novo,p,origem,destino: Integer;

function setor(codigo: Integer): Integer;
var i: Integer;
begin
  i := 1;
  while (i <= d) and (setores[i].codigo <> codigo) do i := i+1;
  if i > d then setor := 0 else setor := i
end;

function localizar(numero: Integer): Integer;
var i: Integer;
begin
  localizar := -1;
  for i := 0 to n-1 do
    if pessoal[i].ativo and (pessoal[i].numero = numero) then
    begin
      localizar := i;
      exit
    end
end;

procedure ligar(p,s: Integer);
var atual,anterior: Integer;
begin
  atual := setores[s].inicio;
  anterior := -1;
  while (atual <> -1) and (pessoal[atual].numero < pessoal[p].numero) do
  begin
    anterior := atual;
    atual := pessoal[atual].proximo
  end;
  pessoal[p].proximo := atual;
  pessoal[p].depto := setores[s].codigo;
  if anterior = -1 then setores[s].inicio := p
  else pessoal[anterior].proximo := p
end;

procedure desligar(p,s: Integer);
var atual,anterior: Integer;
begin
  atual := setores[s].inicio;
  anterior := -1;
  while (atual <> -1) and (atual <> p) do
  begin
    anterior := atual;
    atual := pessoal[atual].proximo
  end;
  if atual = -1 then exit;
  if anterior = -1 then setores[s].inicio := pessoal[p].proximo
  else pessoal[anterior].proximo := pessoal[p].proximo;
  pessoal[p].proximo := -1
end;

function admitir(numero,nivel,s: Integer): Boolean;
var i: Integer;
begin
  admitir := false;
  if (s = 0) or (localizar(numero) <> -1) then exit;
  i := 0;
  while (i < n) and pessoal[i].ativo do i := i+1;
  if i = Capacidade then exit;
  if i = n then n := n+1;
  pessoal[i].numero := numero;
  pessoal[i].nivel := nivel;
  pessoal[i].ativo := true;
  ligar(i,s);
  admitir := true
end;

procedure mostrar;
var i: Integer;
begin
  writeln('Funcionarios');
  for i := 0 to n-1 do
    if pessoal[i].ativo then
      writeln(i,' ',pessoal[i].numero,' ',pessoal[i].nivel,' ',
              pessoal[i].depto,' ',pessoal[i].proximo);
  writeln('Departamentos');
  for i := 1 to d do
    writeln(setores[i].codigo,' ',setores[i].nome,' ',setores[i].inicio)
end;

begin
  { No Playground a entrada e saida representam os arquivos de registros.
    Leia o numero de departamentos, depois codigo e nome em linhas separadas.
    Leia a quantidade de funcionarios e os trios numero, nivel, departamento.
    Os campos inicio e proximo sao calculados sem reordenar as posicoes. }
  readln(d);
  if (d < 1) or (d > MaxDeptos) then exit;
  for i := 1 to d do
  begin
    readln(setores[i].codigo);
    readln(setores[i].nome);
    setores[i].inicio := -1
  end;
  read(i);
  if (i < 0) or (i > Capacidade) then exit;
  n := 0;
  for op := 1 to i do
  begin
    read(numero,nivel,novo);
    if not admitir(numero,nivel,setor(novo)) then
    begin
      writeln('Cadastro inicial invalido.');
      exit
    end
  end;
  mostrar;
  read(op);
  while op <> 0 do
  begin
    case op of
      1: begin
           read(numero,nivel,novo);
           writeln('Admissao ',numero,' ',nivel,' ',novo);
           if not admitir(numero,nivel,setor(novo)) then writeln('Admissao invalida.')
         end;
      2: begin
           read(numero,velho);
           writeln('Demissao ',numero,' ',velho);
           p := localizar(numero);
           origem := setor(velho);
           if (p = -1) or (origem = 0) or (pessoal[p].depto <> velho) then
             writeln('Funcionario ausente no departamento.')
           else
           begin
             desligar(p,origem);
             pessoal[p].ativo := false
           end
         end;
      3: begin
           read(numero,novo,velho);
           writeln('Mudanca ',numero,' ',novo,' ',velho);
           p := localizar(numero);
           origem := setor(velho);
           destino := setor(novo);
           if (p = -1) or (origem = 0) or (destino = 0) or
              (pessoal[p].depto <> velho) then writeln('Mudanca invalida.')
           else
           begin
             desligar(p,origem);
             ligar(p,destino)
           end
         end
      else writeln('Operacao invalida.')
    end;
    if (op >= 1) and (op <= 3) then mostrar;
    read(op)
  end
end.
