program estatistica_das_temperaturas;
const Max = 100; { Capacidade da demonstracao. }
type TVetor = array[1..Max] of Real;
var v: TVetor;
    n: Integer;
    media: Real;

procedure ler_celsius(var a: TVetor; var n: Integer);
var x: Real;
begin
  n := 0;
  read(x);
  while x <> 0 do
  begin
    if n = Max then exit;
    n := n+1;
    a[n] := 5*(x-32)/9;
    read(x)
  end
end;

function calcula_media(var a: TVetor; n: Integer): Real;
var i: Integer;
    soma: Real;
begin
  soma := 0;
  for i := 1 to n do soma := soma+a[i];
  calcula_media := soma/n
end;

function desvio(var a: TVetor; n: Integer; media: Real): Real;
var i: Integer;
    soma,d: Real;
begin
  soma := 0;
  for i := 1 to n do
  begin
    d := a[i]-media;
    soma := soma+d*d
  end;
  desvio := sqrt(soma/n)
end;

begin
  ler_celsius(v,n);
  if n = 0 then exit;
  media := calcula_media(v,n);
  writeln('A media eh ',media:0:3,' e o desvio eh ',desvio(v,n,media):0:3)
end.
