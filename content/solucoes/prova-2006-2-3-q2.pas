program ordenar_agenda;
const Max = 32; { Capacidade da demonstracao. }
type TPessoa = record
       nome,telefone,endereco: String;
     end;
     TPessoas = array[1..Max] of TPessoa;
     TAgenda = record
       pessoa: TPessoas;
       tamanho: Integer;
     end;
var a: TAgenda;
    i: Integer;

function compara(r,s: String): Integer;
begin
  if r = s then compara := 0
  else if r < s then compara := -1
  else compara := 1
end;

procedure ordenar(var a: TAgenda);
var i,j: Integer;
    chave: TPessoa;
begin
  for i := 2 to a.tamanho do
  begin
    chave := a.pessoa[i]; j := i-1;
    while (j >= 1) and (compara(a.pessoa[j].nome,chave.nome) > 0) do
    begin
      a.pessoa[j+1] := a.pessoa[j];
      j := j-1
    end;
    a.pessoa[j+1] := chave
  end
end;

begin
readln(a.tamanho);
if (a.tamanho < 0) or (a.tamanho > Max) then exit;
for i := 1 to a.tamanho do
begin
  readln(a.pessoa[i].nome);
  readln(a.pessoa[i].telefone);
  readln(a.pessoa[i].endereco)
end;
ordenar(a);
for i := 1 to a.tamanho do
  writeln(a.pessoa[i].nome,', ',a.pessoa[i].telefone,', ',a.pessoa[i].endereco)
end.
