program ordena_por_idade;
const Max = 32; { Capacidade da demonstracao. }
type TPessoa = record
       nome: String;
       dia,mes,ano: Integer;
     end;
     TVetor = array[1..Max] of TPessoa;
var a: TVetor;
    n,i: Integer;

function anterior(dia1,mes1,ano1,dia2,mes2,ano2: Integer): Boolean;
begin
  if ano1 <> ano2 then anterior := ano1 < ano2
  else if mes1 <> mes2 then anterior := mes1 < mes2
  else anterior := dia1 < dia2
end;

procedure ordenar(var a: TVetor; n: Integer);
var i,j: Integer;
    x: TPessoa;
begin
  for i := 2 to n do
  begin
    x := a[i]; j := i-1;
    while (j >= 1) and anterior(a[j].dia,a[j].mes,a[j].ano,x.dia,x.mes,x.ano) do
    begin
      a[j+1] := a[j];
      j := j-1
    end;
    a[j+1] := x
  end
end;

begin
readln(n);
if (n < 0) or (n > Max) then exit;
for i := 1 to n do
begin
  readln(a[i].nome);
  readln(a[i].dia,a[i].mes,a[i].ano)
end;
ordenar(a,n);
for i := 1 to n do writeln(a[i].nome)
end.
