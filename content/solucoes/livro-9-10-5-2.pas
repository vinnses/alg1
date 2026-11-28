program CompararPermutacoes;
const MAX = 5; { No livro: 100. Reduzido para os dados da amostra. }
type TVetor = array[1..MAX] of Integer;
var a,b: TVetor;
    n,m,i: Integer;
    por_ordem, por_pares, por_busca: Boolean;

procedure ordenar(var v: TVetor; n: Integer);
var i,j,x: Integer;
begin
  for i := 2 to n do
  begin
    x := v[i]; j := i - 1;
    while (j >= 1) and (v[j] > x) do
    begin
      v[j + 1] := v[j];
      j := j - 1
    end;
    v[j + 1] := x
  end
end;

function comparar_ordenando(a,b: TVetor; n: Integer): Boolean;
var i: Integer;
begin
  ordenar(a, n);
  ordenar(b, n);
  comparar_ordenando := false;
  for i := 1 to n do
    if a[i] <> b[i] then exit;
  comparar_ordenando := true
end;

function comparar_pareando(var a,b: TVetor; n: Integer): Boolean;
var usados: array[1..MAX] of Boolean;
    i,j: Integer;
begin
  for i := 1 to n do usados[i] := false;
  comparar_pareando := false;
  for i := 1 to n do
  begin
    j := 1;
    while (j <= n) and (usados[j] or (a[i] <> b[j])) do j := j + 1;
    if j > n then exit;
    usados[j] := true
  end;
  comparar_pareando := true
end;

function localizar(var v: TVetor; n,x: Integer): Integer;
var i: Integer;
begin
  localizar := 0;
  for i := 1 to n do
    if v[i] = x then
    begin localizar := i; exit end
end;

function comparar_buscando(var a,b: TVetor; n: Integer): Boolean;
var restantes: TVetor;
    i,p,tam: Integer;
begin
  restantes := b;
  tam := n;
  comparar_buscando := false;
  for i := 1 to n do
  begin
    p := localizar(restantes, tam, a[i]);
    if p = 0 then exit;
    restantes[p] := restantes[tam];
    tam := tam - 1
  end;
  comparar_buscando := true
end;

begin
  read(n, m);
  if (n < 0) or (m < 0) or (n > MAX) or (m > MAX) then exit;
  for i := 1 to n do read(a[i]);
  for i := 1 to m do read(b[i]);
  if n <> m then
  begin writeln('nao'); exit end;
  por_ordem := comparar_ordenando(a, b, n);
  por_pares := comparar_pareando(a, b, n);
  por_busca := comparar_buscando(a, b, n);
  if por_ordem and por_pares and por_busca then writeln('sim') else writeln('nao')
end.
