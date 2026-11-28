program pares_bem_formados;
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
    x,y: TItem;
    bem_formado: Boolean;

procedure inicializa_pilha(var p: TPilha);
begin
  p.topo := 0
end;

function pilha_vazia(var p: TPilha): Boolean;
begin
  pilha_vazia := p.topo = 0
end;

function tamanho(var p: TPilha): Integer;
begin
  tamanho := p.topo
end;

function topo(var p: TPilha): TItem;
begin
  if pilha_vazia(p) then topo := 0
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
  if not pilha_vazia(p) then
  begin
    x := p.item[p.topo];
    p.topo := p.topo-1;
    desempilha := OK
  end
end;

begin
inicializa_pilha(p);
bem_formado := true;
read(x);
while (x <> 0) and bem_formado do
begin
  if x > 0 then bem_formado := empilha(x,p) = OK
  else if desempilha(p,y) = Erro then bem_formado := false
  else bem_formado := x = -y;
  if bem_formado then read(x)
end;
if bem_formado and pilha_vazia(p) then writeln('SIM')
else writeln('NAO')
end.
