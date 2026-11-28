program particao_pela_media;
const Max = 100;
type TVetor = array[1..Max] of Integer;
var v,a,b: TVetor;
    n,i,na,nb: Integer;

function media(var v: TVetor; n: Integer): Real;
var soma: Int64;
    i: Integer;
begin
  soma := 0;
  for i := 1 to n do soma := soma+v[i];
  media := soma/n
end;

procedure particionar(var v: TVetor; n: Integer; var a,b: TVetor; var na,nb: Integer);
var limite: Real;
    i: Integer;
begin
  limite := media(v,n);
  na := 0; nb := 0;
  for i := 1 to n do
    if v[i] < limite then
    begin na := na+1; a[na] := v[i] end
    else
    begin nb := nb+1; b[nb] := v[i] end
end;
procedure mostrar(var v: TVetor; n: Integer);
var i: Integer;
begin
  for i := 1 to n do
  begin
    if i > 1 then write(' ');
    write(v[i])
  end;
  writeln
end;

begin
  read(n);
  if (n < 1) or (n > Max) then exit;
  for i := 1 to n do read(v[i]);
  particionar(v,n,a,b,na,nb);
  mostrar(a,na);
  mostrar(b,nb)
end.
