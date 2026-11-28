program chuva_com_gotas_que_se_unem;
const Max = 12; { Dimensao reduzida para o simulador. }
type TJanela = array[1..Max,1..Max] of Integer;
var a: TJanela;
    n,m,nova,instantes,t,k,l,c,i,j: Integer;
    estado: Int64;

function sorteia(n: Integer): Integer;
begin
  estado := (estado*48271) mod 2147483647;
  sorteia := estado mod n+1
end;

procedure coordenada_nova_gota(l,c: Integer; var x,y: Integer);
begin
  x := sorteia(l);
  y := sorteia(c)
end;

procedure descer(var a: TJanela; n,m: Integer);
var pendentes: TJanela;
    i,j,deslocamento,etapas,v,p: Integer;
begin
  etapas := 0;
  for i := 1 to n do
    for j := 1 to m do
    begin
      pendentes[i,j] := a[i,j];
      if pendentes[i,j] > etapas then etapas := pendentes[i,j]
    end;
  if etapas > n then etapas := n;
  { Cada rodada avanca uma celula, para detectar encontros no percurso.
    Ao se unirem, as gotas somam velocidades para o proximo instante e
    mantem o maior deslocamento que ainda falta no instante atual. }
  for deslocamento := 1 to etapas do
    for i := n downto 1 do
      for j := 1 to m do
        if pendentes[i,j] > 0 then
        begin
          v := a[i,j];
          p := pendentes[i,j]-1;
          a[i,j] := 0;
          pendentes[i,j] := 0;
          if i < n then
          begin
            a[i+1,j] := a[i+1,j]+v;
            if p > pendentes[i+1,j] then pendentes[i+1,j] := p
          end
        end
end;

procedure mostrar(var a: TJanela; n,m,t: Integer);
var i,j: Integer;
begin
  writeln('Tempo ',t);
  for i := 1 to n do
  begin
    for j := 1 to m do
    begin
      if j > 1 then write(' ');
      write(a[i,j])
    end;
    writeln
  end
end;

begin
  { Cada numero mostrado e a velocidade da gota. Zero indica casa vazia.
    A semente fixa deixa a amostra identica no Free Pascal. }
  read(n,m,nova,instantes);
  if (n < 1) or (n > Max) or (m < 1) or (m > Max) or
     (nova < 0) or (instantes < 0) then exit;
  estado := 7;
  for i := 1 to n do
    for j := 1 to m do a[i,j] := 0;
  for t := 1 to instantes do
  begin
    descer(a,n,m);
    for k := 1 to nova do
    begin
      coordenada_nova_gota(n,m,l,c);
      a[l,c] := a[l,c]+1
    end;
    mostrar(a,n,m,t)
  end
end.
