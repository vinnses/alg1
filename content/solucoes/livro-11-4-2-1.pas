program seleciona_ddd;
const Max = 32; { Capacidade da demonstracao. }
type TPessoa = record
       nome,telefone: String;
       ddd: Integer;
     end;
     TCadastro = array[1..Max] of TPessoa;
var pessoas: TCadastro;
    n,i: Integer;

procedure ler_pessoa(var p: TPessoa);
begin
  readln(p.nome);
  readln(p.ddd);
  readln(p.telefone)
end;

begin
  { A primeira linha indica quantas pessoas serao lidas. }
  readln(n);
  if (n < 0) or (n > Max) then exit;
  for i := 1 to n do ler_pessoa(pessoas[i]);
  for i := 1 to n do
    if (pessoas[i].ddd = 41) or (pessoas[i].ddd = 21) then writeln(pessoas[i].nome)
end.
