program recombinacao_de_vetores;
const Max = 64; { Capacidade da demonstracao. }
type TVetor = array[0..Max] of Integer;
var pai1,pai2,filho1,filho2: TVetor;
    c1,c2: Integer;

procedure ler(var v: TVetor);
var i: Integer;
begin
  read(v[0]);
  if (v[0] < 0) or (v[0] > Max) then exit;
  for i := 1 to v[0] do read(v[i])
end;

procedure combinar(var a,b: TVetor; ca,cb: Integer; var r: TVetor);
var i,k: Integer;
begin
  k := 0;
  for i := 1 to ca-1 do
  begin
    k := k+1;
    r[k] := a[i]
  end;
  for i := cb to b[0] do
  begin
    k := k+1;
    r[k] := b[i]
  end;
  r[0] := k
end;

procedure crossover(var a: TVetor; ca: Integer; var b: TVetor; cb: Integer;
                    var r,s: TVetor);
begin
  combinar(a,b,ca,cb,r);
  combinar(b,a,cb,ca,s)
end;

procedure imprimir(var v: TVetor);
var i: Integer;
begin
  write(v[0]);
  for i := 1 to v[0] do write(' ',v[i]);
  writeln
end;

begin
  ler(pai1); ler(pai2);
  read(c1,c2);
  if (c1 <= 1) or (c1 > pai1[0]) or (c2 <= 1) or (c2 > pai2[0]) then exit;
  if (c1+pai2[0]-c2 > Max) or (c2+pai1[0]-c1 > Max) then exit;
  crossover(pai1,c1,pai2,c2,filho1,filho2);
  imprimir(filho1);
  imprimir(filho2)
end.
