program insere_na_lista_encadeada;
const Max = 32; { Capacidade da demonstracao. }
type TElemento = record
       num: Real;
       prox: Integer;
     end;
     TVetor = array[1..Max] of TElemento;
     TLista = record
       tam,primeiro: Integer;
       vet: TVetor;
     end;
var a: TLista;
    n,i,p: Integer;
    x: Real;

function insereOrdenado(var a: TLista; x: Real): Boolean;
var previo,atual,novo: Integer;
begin
  insereOrdenado := false;
  if a.tam = Max then exit;
  previo := 0; atual := a.primeiro;
  while (atual <> 0) and (a.vet[atual].num <= x) do
  begin
    previo := atual;
    atual := a.vet[atual].prox
  end;
  novo := a.tam+1;
  a.vet[novo].num := x;
  a.vet[novo].prox := atual;
  if previo = 0 then a.primeiro := novo else a.vet[previo].prox := novo;
  a.tam := novo;
  insereOrdenado := true
end;

begin
a.tam := 0; a.primeiro := 0;
read(n);
if (n < 0) or (n > Max) then exit;
for i := 1 to n do
begin
  read(x);
  if not insereOrdenado(a,x) then exit
end;
p := a.primeiro;
while p <> 0 do
begin
  if p <> a.primeiro then write(' ');
  write(a.vet[p].num:0:2);
  p := a.vet[p].prox
end;
writeln
end.
