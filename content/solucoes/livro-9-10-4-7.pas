program rodovia_2;
const TamRodovia = 7;
      MaxTempo = 10;
type TVeiculo = record
       placa,velocidade,largura,pista,traseira,ultrapassa_ate: Integer;
     end;
     TRodovia = array[1..MaxTempo] of TVeiculo;
     TPosicoes = array[1..2,1..TamRodovia] of Integer;
var veiculos: TRodovia;
    pista: TPosicoes;
    t,tipo,placa,velocidade,total: Integer;

procedure detecta_entrada(var tipo,placa,velocidade: Integer);
begin
  read(tipo);
  if tipo <> 0 then read(placa,velocidade)
end;

function limite(var a: TRodovia; n,atual,pista: Integer): Integer;
var k,distancia: Integer;
begin
  distancia := TamRodovia+a[atual].velocidade;
  for k := 1 to n do
    if (k <> atual) and (a[k].traseira > a[atual].traseira) and (a[k].pista = pista) then
      if a[k].traseira-a[atual].largura < distancia then
        distancia := a[k].traseira-a[atual].largura;
  limite := distancia
end;

function livre(var a: TRodovia; n,atual,pista,inicio,fim: Integer): Boolean;
var k: Integer;
begin
  livre := false;
  for k := 1 to n do
    if (k <> atual) and (a[k].traseira > 0) and (a[k].pista = pista) and
       (a[k].traseira <= fim) and (a[k].traseira+a[k].largura-1 >= inicio) then exit;
  livre := true
end;

procedure entrar(var a: TRodovia; var n: Integer; tipo,placa,velocidade: Integer);
begin
  { O detector informa novas entradas. Se o trecho estiver ocupado,
    a entrada nao ocorre nesse instante. }
  if (tipo < 1) or (tipo > 2) or (velocidade < 1) then exit;
  if not livre(a,n,0,1,1,tipo) then exit;
  n := n+1;
  a[n].placa := placa;
  a[n].velocidade := velocidade;
  a[n].largura := tipo;
  a[n].pista := 1;
  a[n].traseira := 1
end;

procedure avancar(var a: TRodovia; n,t: Integer);
var i,k,p,alvo,restricao,retorno: Integer;
    movido: array[1..MaxTempo] of Boolean;
begin
  for i := 1 to n do movido[i] := false;
  for k := 1 to n do
  begin
    p := 0;
    for i := 1 to n do
      if (a[i].traseira > 0) and not movido[i] then
        if (p = 0) or (a[i].traseira > a[p].traseira) then p := i;
    if p = 0 then break;
    movido[p] := true;
    alvo := a[p].traseira+a[p].velocidade;
    restricao := limite(a,n,p,a[p].pista);
    if (a[p].pista = 1) and (alvo > restricao) and
       livre(a,n,p,2,a[p].traseira,restricao+a[p].largura-1) then
    begin
      a[p].pista := 2;
      a[p].ultrapassa_ate := 0;
      for i := 1 to n do
        if (a[i].pista = 1) and (a[i].traseira = restricao+a[p].largura) then
          a[p].ultrapassa_ate := i;
      alvo := restricao
    end
    else if alvo > restricao then alvo := restricao;
    a[p].traseira := alvo;
    if alvo > TamRodovia then
      writeln(t,' ',a[p].placa)
    else if a[p].pista = 2 then
    begin
      retorno := alvo+a[p].largura-1;
      i := a[p].ultrapassa_ate;
      if ((i = 0) or (a[i].traseira = 0) or
          (alvo >= a[i].traseira+a[i].largura)) and
         livre(a,n,p,1,alvo,retorno) then a[p].pista := 1
    end
  end;
  for i := 1 to n do
    if a[i].traseira > TamRodovia then a[i].traseira := 0
end;

procedure atualizar_pista(var a: TRodovia; n: Integer; var pista: TPosicoes);
var i,k: Integer;
begin
  for i := 1 to TamRodovia do
  begin
    pista[1,i] := 0;
    pista[2,i] := 0
  end;
  for k := 1 to n do
    if a[k].traseira > 0 then
      for i := a[k].traseira to a[k].traseira+a[k].largura-1 do
        if i <= TamRodovia then pista[a[k].pista,i] := a[k].placa
end;

begin
total := 0;
for t := 1 to MaxTempo do
begin
  avancar(veiculos,total,t);
  detecta_entrada(tipo,placa,velocidade);
  if tipo <> 0 then entrar(veiculos,total,tipo,placa,velocidade);
  atualizar_pista(veiculos,total,pista)
end
end.
