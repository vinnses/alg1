program soma_esparsas_em_tres_vetores;
const Max = 64; { Capacidade da demonstracao no simulador. }
type TIndices = array[1..Max] of Integer;
     TValores = array[1..Max] of Real;
     TEsparsa = record
       L,C: TIndices;
       D: TValores;
       linhas,colunas,total: Integer;
     end;
var a,b,soma: TEsparsa;

function indice(var a: TEsparsa; l,c: Integer): Integer;
var k: Integer;
begin
  k := 1;
  while (k <= a.total) and ((a.L[k] <> l) or (a.C[k] <> c)) do k := k+1;
  if k > a.total then indice := 0 else indice := k
end;

function valor(var a: TEsparsa; l,c: Integer): Real;
var k: Integer;
begin
  k := indice(a,l,c);
  if k = 0 then valor := 0 else valor := a.D[k]
end;

function guardar(var a: TEsparsa; l,c: Integer; d: Real): Boolean;
var k: Integer;
begin
  guardar := true;
  k := indice(a,l,c);
  if d = 0 then
  begin
    if k <> 0 then
    begin
      a.L[k] := a.L[a.total];
      a.C[k] := a.C[a.total];
      a.D[k] := a.D[a.total];
      a.total := a.total-1
    end;
    exit
  end;
  if k = 0 then
  begin
    if a.total = Max then
    begin guardar := false; exit end;
    a.total := a.total+1;
    k := a.total;
    a.L[k] := l; a.C[k] := c
  end;
  a.D[k] := d
end;

function ler(var a: TEsparsa): Boolean;
var l,c: Integer;
    d: Real;
begin
  ler := false;
  a.total := 0;
  read(a.linhas,a.colunas);
  if (a.linhas < 1) or (a.colunas < 1) then exit;
  read(l,c,d);
  while (l <> 0) or (c <> 0) or (d <> 0) do
  begin
    if (l < 1) or (l > a.linhas) or (c < 1) or (c > a.colunas) then exit;
    if not guardar(a,l,c,d) then exit;
    read(l,c,d)
  end;
  ler := true
end;

function somar(var a,b,r: TEsparsa): Boolean;
var k,l,c: Integer;
begin
  somar := false;
  if (a.linhas <> b.linhas) or (a.colunas <> b.colunas) then exit;
  r := a;
  { Primeiro combine coordenadas em comum, inclusive cancelamentos. }
  for k := 1 to b.total do
  begin
    l := b.L[k]; c := b.C[k];
    if indice(a,l,c) > 0 then
      if not guardar(r,l,c,valor(a,l,c)+b.D[k]) then exit
  end;
  for k := 1 to b.total do
  begin
    l := b.L[k]; c := b.C[k];
    if indice(a,l,c) = 0 then
      if not guardar(r,l,c,b.D[k]) then exit
  end;
  somar := true
end;

procedure mostrar(var a: TEsparsa);
var i,j: Integer;
begin
  for i := 1 to a.linhas do
  begin
    for j := 1 to a.colunas do
    begin
      if j > 1 then write(' ');
      write(valor(a,i,j):0:2)
    end;
    writeln
  end
end;

begin
  if not ler(a) or not ler(b) then exit;
  if somar(a,b,soma) then mostrar(soma)
  else writeln('Nao foi possivel somar as matrizes.')
end.
