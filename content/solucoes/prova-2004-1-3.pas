program cobertura_de_apostas;
const Universo = 60;
      Sorteadas = 6;
      MaxApostas = 12; { Capacidade da demonstracao no simulador. }
type TMarcadas = array[1..Universo] of Boolean;
     TDezenas = array[1..Sorteadas] of Integer;
     TDisponiveis = array[1..Universo] of Integer;
     TCandidatas = array[1..MaxApostas] of Integer;
     TAposta = record
       id: Integer;
       contem: TMarcadas;
     end;
     TApostas = array[1..MaxApostas] of TAposta;
var apostas: TApostas;
    extraidas,aleatoria,atual,melhor: TDezenas;
    candidatas: TCandidatas;
    disponiveis: TDisponiveis;
    n,i,j,total,quantas_dezenas,melhor_total: Integer;
    estado: Int64;

procedure limpar(var a: TMarcadas);
var d: Integer;
begin
  for d := 1 to Universo do a[d] := false
end;

function ler_apostas(var a: TApostas; n: Integer): Boolean;
var i,j,t,d: Integer;
begin
  ler_apostas := false;
  for i := 1 to n do
  begin
    limpar(a[i].contem);
    read(a[i].id,t);
    if (t < Sorteadas) or (t > 15) then exit;
    for j := 1 to t do
    begin
      read(d);
      if (d < 1) or (d > Universo) or a[i].contem[d] then exit;
      a[i].contem[d] := true
    end
  end;
  ler_apostas := true
end;

function contem_todas(var a: TAposta; var d: TDezenas): Boolean;
var i: Integer;
begin
  contem_todas := false;
  for i := 1 to Sorteadas do
    if not a.contem[d[i]] then exit;
  contem_todas := true
end;

procedure gerar_aposta(var a: TDezenas);
var usadas: TMarcadas;
    i,d: Integer;
begin
  limpar(usadas);
  estado := 17;
  for i := 1 to Sorteadas do
  begin
    repeat
      estado := (estado*48271) mod 2147483647;
      d := estado mod Universo+1
    until not usadas[d];
    usadas[d] := true;
    a[i] := d
  end
end;

procedure reunir_dezenas;
var presentes: TMarcadas;
    i,d: Integer;
begin
  limpar(presentes);
  for i := 1 to n do
    for d := 1 to Universo do
      if apostas[i].contem[d] then presentes[d] := true;
  quantas_dezenas := 0;
  for d := 1 to Universo do
    if presentes[d] then
    begin
      quantas_dezenas := quantas_dezenas+1;
      disponiveis[quantas_dezenas] := d
    end
end;

procedure buscar(nivel,primeira,tam: Integer; var ainda: TCandidatas);
var proxima: TCandidatas;
    i,j,d,t,id: Integer;
begin
  { Qualquer extensao pode manter ou perder candidatas. Se este
    prefixo ja nao melhora a resposta, nao examine suas extensoes. }
  if tam <= melhor_total then exit;
  if nivel > Sorteadas then
  begin
    melhor_total := tam;
    melhor := atual;
    exit
  end;
  for i := primeira to quantas_dezenas-(Sorteadas-nivel) do
  begin
    if tam <= melhor_total then exit;
    d := disponiveis[i];
    t := 0;
    for j := 1 to tam do
    begin
      id := ainda[j];
      if apostas[id].contem[d] then
      begin
        t := t+1;
        proxima[t] := id
      end
    end;
    atual[nivel] := d;
    buscar(nivel+1,i+1,t,proxima)
  end
end;

procedure mostrar(var a: TDezenas);
var i: Integer;
begin
  for i := 1 to Sorteadas do write(' ',a[i]);
  writeln
end;

begin
  { Cole a quantidade de apostas e os dados do arquivo. Cada linha
    tem identificador, quantidade e dezenas. Ao final, informe as
    seis dezenas do sorteio. A aposta aleatoria usa semente fixa. }
  read(n);
  if (n < 0) or (n > MaxApostas) or not ler_apostas(apostas,n) then exit;
  for i := 1 to Sorteadas do
  begin
    read(extraidas[i]);
    if (extraidas[i] < 1) or (extraidas[i] > Universo) then exit;
    for j := 1 to i-1 do
      if extraidas[j] = extraidas[i] then exit
  end;
  total := 0;
  write('Vencedoras:');
  for i := 1 to n do
  begin
    candidatas[i] := i;
    if contem_todas(apostas[i],extraidas) then
    begin
      write(' ',apostas[i].id);
      total := total+1
    end
  end;
  if total = 0 then write(' nenhuma');
  writeln;
  gerar_aposta(aleatoria);
  write('Aposta gerada:');
  mostrar(aleatoria);
  reunir_dezenas;
  melhor_total := 0;
  for i := 1 to Sorteadas do melhor[i] := i;
  buscar(1,1,n,candidatas);
  write('Melhor combinacao:');
  mostrar(melhor);
  writeln('Total com a melhor combinacao: ',melhor_total)
end.
