program insere_vetor;
const Max = 200;
type TVetor = array[1..Max] of Integer;
var v,w: TVetor;
    n,m,k,i: Integer;

function inserir(var a,b: TVetor; var n: Integer; m,k: Integer): Boolean;
var i: Integer;
begin
  inserir := false;
  if (k < 1) or (k > n+1) or (n+m > Max) then exit;
  for i := n downto k do a[i+m] := a[i];
  for i := 1 to m do a[k+i-1] := b[i];
  n := n+m;
  inserir := true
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
  read(n,m);
  if (n < 1) or (n > Max) or (m < 1) or (m > Max) then exit;
  for i := 1 to n do read(v[i]);
  for i := 1 to m do read(w[i]);
  read(k);
  if inserir(v,w,n,m,k) then mostrar(v,n)
  else writeln('Nao foi possivel inserir o vetor.')
end.
