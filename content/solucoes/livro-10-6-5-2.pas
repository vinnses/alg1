program rede_de_estradas;
const Max = 10; { Dimensao reduzida para o simulador. }
type TMatriz = array[1..Max,1..Max] of Integer;
     TVetor = array[1..Max] of Integer;
     TMarcadas = array[1..Max] of Boolean;
var ligacoes: TMatriz;
    marcas: TMarcadas;
    caminho: TVetor;
    n,i,j,k,p,m,anterior,atual,maior: Integer;
    roteiro,maodupla: Boolean;

function saidas(var a: TMatriz; cidade,n: Integer): Integer;
var i,s: Integer;
begin
  s := 0;
  for i := 1 to n do
    if i <> cidade then s := s+a[cidade,i];
  saidas := s
end;

function entradas(var a: TMatriz; cidade,n: Integer): Integer;
var i,s: Integer;
begin
  s := 0;
  for i := 1 to n do
    if i <> cidade then s := s+a[i,cidade];
  entradas := s
end;

procedure listar(var a: TMatriz; n: Integer);
var i,e,s: Integer;
begin
  for i := 1 to n do
  begin
    e := entradas(a,i,n);
    s := saidas(a,i,n);
    if (e = 0) and (s = 0) then writeln(i,' isolada')
    else if s = 0 then writeln(i,' sem saida')
    else if e = 0 then writeln(i,' sem entrada')
  end
end;

function menor_rota(var a: TMatriz; n,origem,destino: Integer; var r: TVetor): Integer;
var pai,fila: TVetor;
    i,c,inicio,fim,tamanho: Integer;
begin
  for i := 1 to n do pai[i] := 0;
  inicio := 1; fim := 1;
  fila[1] := origem;
  pai[origem] := origem;
  while (inicio <= fim) and (pai[destino] = 0) do
  begin
    c := fila[inicio];
    inicio := inicio+1;
    for i := 1 to n do
      if (a[c,i] = 1) and (pai[i] = 0) then
      begin
        pai[i] := c;
        fim := fim+1;
        fila[fim] := i
      end
  end;
  menor_rota := 0;
  if pai[destino] = 0 then exit;
  c := destino; tamanho := 1; r[1] := c;
  while c <> origem do
  begin
    c := pai[c];
    tamanho := tamanho+1;
    r[tamanho] := c
  end;
  menor_rota := tamanho
end;

function tem_circuito(var a: TMatriz; var usadas: TMarcadas;
                     n,origem,cidade,visitadas: Integer): Boolean;
var i: Integer;
begin
  tem_circuito := false;
  if visitadas = n then
  begin
    tem_circuito := a[cidade,origem] = 1;
    exit
  end;
  for i := 1 to n do
    if (a[cidade,i] = 1) and not usadas[i] then
    begin
      usadas[i] := true;
      if tem_circuito(a,usadas,n,origem,i,visitadas+1) then
      begin
        tem_circuito := true;
        exit
      end;
      usadas[i] := false
    end
end;

begin
  { Leia n, a matriz, a cidade k, o comprimento e os pontos do
    roteiro e, por fim, a cidade p para procurar um caminho de k. }
  read(n);
  if (n < 1) or (n > Max) then exit;
  for i := 1 to n do
    for j := 1 to n do read(ligacoes[i,j]);
  read(k,m);
  if (k < 1) or (k > n) or (m < 1) then exit;
  writeln('Saidas: ',saidas(ligacoes,k,n),' Entradas: ',entradas(ligacoes,k,n));
  maior := 1;
  for i := 2 to n do
    if entradas(ligacoes,i,n) > entradas(ligacoes,maior,n) then maior := i;
  writeln('Maior numero de entradas: ',maior);
  maodupla := true;
  for i := 1 to n do
    if ligacoes[i,k] <> ligacoes[k,i] then maodupla := false;
  if maodupla then writeln('Mao dupla: sim') else writeln('Mao dupla: nao');
  write('Ligacoes diretas para ',k,':');
  for i := 1 to n do
    if (i <> k) and (ligacoes[i,k] = 1) then write(' ',i);
  writeln;
  listar(ligacoes,n);
  roteiro := true;
  read(anterior);
  if (anterior < 1) or (anterior > n) then exit;
  for i := 2 to m do
  begin
    read(atual);
    if (atual < 1) or (atual > n) then exit;
    if ligacoes[anterior,atual] = 0 then roteiro := false;
    anterior := atual
  end;
  if roteiro then writeln('Roteiro: sim') else writeln('Roteiro: nao');
  read(p);
  if (p < 1) or (p > n) then exit;
  m := menor_rota(ligacoes,n,k,p,caminho);
  if m = 0 then writeln('Caminho: nenhum')
  else
  begin
    write('Caminho:');
    for i := m downto 1 do write(' ',caminho[i]);
    writeln
  end;
  for i := 1 to n do marcas[i] := false;
  marcas[k] := true;
  if tem_circuito(ligacoes,marcas,n,k,k,1) then writeln('Circuito: sim')
  else writeln('Circuito: nao')
end.
