program lista_encadeada_selecao;
const Max = 32; { Capacidade da demonstracao. }
type TNo = record
       numero: Real;
       prox: Integer;
     end;
     TNos = array[1..Max] of TNo;
     TLista = record
       vet: TNos;
       tam,primeiro: Integer;
     end;
     TMarcados = array[1..Max] of Boolean;
var a: TLista;
    n,i: Integer;
    x: Real;

procedure criar(var a: TLista);
begin
  a.tam := 0; a.primeiro := 0
end;

function indice(var a: TLista; p: Integer): Integer;
var i,k: Integer;
begin
  k := a.primeiro;
  for i := 2 to p do k := a.vet[k].prox;
  indice := k
end;

procedure inserir(var a: TLista; p: Integer; x: Real);
var anterior,novo: Integer;
begin
  if (a.tam >= Max) or (p < 1) or (p > a.tam+1) then exit;
  novo := a.tam+1;
  a.vet[novo].numero := x;
  if p = 1 then
  begin
    a.vet[novo].prox := a.primeiro;
    a.primeiro := novo
  end
  else
  begin
    anterior := indice(a,p-1);
    a.vet[novo].prox := a.vet[anterior].prox;
    a.vet[anterior].prox := novo
  end;
  a.tam := novo
end;

function elemento(var a: TLista; p: Integer): Real;
begin
  elemento := a.vet[indice(a,p)].numero
end;

procedure selecionar(var a: TLista; n: Integer);
var b: TLista;
    usados: TMarcados;
    i,j,p: Integer;
    x,menor: Real;
begin
  criar(b);
  for i := 1 to n do usados[i] := false;
  for i := 1 to n do
  begin
    p := 0;
    for j := 1 to n do
      if not usados[j] then
      begin
        x := elemento(a,j);
        if (p = 0) or (x < menor) then
        begin p := j; menor := x end
      end;
    inserir(b,i,menor);
    usados[p] := true
  end;
  a := b
end;

begin
{ A interface usa indices logicos. O vetor de nos guarda as posicoes fisicas. }
criar(a);
read(n);
if (n < 0) or (n > Max) then exit;
for i := 1 to n do
begin
  read(x);
  inserir(a,i,x)
end;
selecionar(a,n);
for i := 1 to n do
begin
  if i > 1 then write(' ');
  write(elemento(a,i):0:2)
end;
writeln
end.
