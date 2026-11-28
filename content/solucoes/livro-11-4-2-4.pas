program insere_no_cadastro;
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
    novo: TPessoa;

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
  { A primeira linha indica o tamanho do cadastro ja ordenado. }
  readln(n);
  if (n < 0) or (n >= Max) then exit;
  for i := 1 to n do ler_pessoa(pessoas[i]);
  ler_pessoa(novo);
  inserir(pessoas,n,novo);
  for i := 1 to n do mostrar(pessoas[i])
end.
