program ordena_cadastro;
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
    p: TPessoa;
    total: Integer;

procedure ler_pessoa(var p: TPessoa);
begin
  readln(p.nome);
  readln(p.ddd);
  readln(p.telefone);
  readln(p.nascimento.dia,p.nascimento.mes,p.nascimento.ano)
end;

procedure mostrar(var p: TPessoa);
begin
  writeln(p.nome,', ',p.ddd,', ',p.telefone,', ',
          p.nascimento.dia,'/',p.nascimento.mes,'/',p.nascimento.ano)
end;

procedure inserir(var c: TCadastro; var n: Integer; p: TPessoa);
var j: Integer;
begin
  j := n;
  while (j >= 1) and (c[j].nome > p.nome) do
  begin
    c[j+1] := c[j];
    j := j-1
  end;
  c[j+1] := p;
  n := n+1
end;

begin
{ A primeira linha indica quantos registros serao lidos. }
readln(total);
if (total < 0) or (total > Max) then exit;
n := 0;
for i := 1 to total do
begin
  ler_pessoa(p);
  inserir(pessoas,n,p)
end;
for i := 1 to n do mostrar(pessoas[i])
end.
