program demonstra_pilha;
const MaxTam = 100;
      Erro = 0;
      OK = 1;
type TItem = LongInt;
     TItens = array[1..MaxTam] of TItem;
     TPilha = record
       item: TItens;
       topo: Integer;
     end;

var p: TPilha;
    x: TItem;
    n,i: Integer;

procedure criaPilha(var p: TPilha);
begin
  p.topo := 0
end;

function pilhaVazia(var p: TPilha): Boolean;
begin
  pilhaVazia := p.topo = 0
end;

function tamanho(var p: TPilha): Integer;
begin
  tamanho := p.topo
end;

function topo(var p: TPilha): TItem;
begin
  if pilhaVazia(p) then topo := 0
  else topo := p.item[p.topo]
end;

function empilha(x: TItem; var p: TPilha): Integer;
begin
  empilha := Erro;
  if p.topo < MaxTam then
  begin
    p.topo := p.topo+1;
    p.item[p.topo] := x;
    empilha := OK
  end
end;

function desempilha(var p: TPilha; var x: TItem): Integer;
begin
  desempilha := Erro;
  if not pilhaVazia(p) then
  begin
    x := p.item[p.topo];
    p.topo := p.topo-1;
    desempilha := OK
  end
end;

begin
criaPilha(p);
read(n);
if (n < 0) or (n > MaxTam) then exit;
for i := 1 to n do
begin
  read(x);
  if empilha(x,p) = Erro then exit
end;
writeln('Tamanho: ',tamanho(p));
if not pilhaVazia(p) then writeln('Topo: ',topo(p));
while desempilha(p,x) = OK do writeln(x)
end.
