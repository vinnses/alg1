program cliente_mais_jovem;
{ A tabela do livro indica Beltrano, mas Fulano nasceu em 2001 e e o mais jovem. }
const Max = 32; { Capacidade da demonstracao. }
type TData = record
       dia,mes,ano: Integer;
     end;
     TPessoa = record
       nome,telefone: String;
       ddd: Integer;
       nascimento: TData;
     end;
     TCadastro = array[1..Max] of TPessoa;
var pessoas: TCadastro;
    n,i: Integer;
    jovem: Integer;

procedure ler_pessoa(var p: TPessoa);
begin
  readln(p.nome);
  readln(p.ddd);
  readln(p.telefone);
  readln(p.nascimento.dia,p.nascimento.mes,p.nascimento.ano)
end;

function mais_recente(a,b: TData): Boolean;
begin
  if a.ano <> b.ano then mais_recente := a.ano > b.ano
  else if a.mes <> b.mes then mais_recente := a.mes > b.mes
  else mais_recente := a.dia > b.dia
end;

begin
  { A primeira linha indica a quantidade. A data mais recente identifica o mais jovem. }
  readln(n);
  if (n < 1) or (n > Max) then exit;
  for i := 1 to n do ler_pessoa(pessoas[i]);
  jovem := 1;
  for i := 2 to n do
    if mais_recente(pessoas[i].nascimento,pessoas[jovem].nascimento) then jovem := i;
  writeln(pessoas[jovem].nome)
end.
