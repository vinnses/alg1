program segmento_de_soma_maxima;
const Max = 100; { Capacidade da demonstracao. }
type TVetor = array[1..Max] of Integer;
var a: TVetor;
    n,i,primeiro,ultimo: Integer;
    soma: Int64;

procedure maior_segmento(var a: TVetor; n: Integer; var l,r: Integer; var valor: Int64);
var i,inicio: Integer;
    s: Int64;
begin
  l := 1; r := 1; valor := a[1];
  s := a[1]; inicio := 1;
  for i := 2 to n do
  begin
    if s < 0 then
    begin s := a[i]; inicio := i end
    else s := s+a[i];
    if s > valor then
    begin l := inicio; r := i; valor := s end
  end
end;

begin
  read(n);
  if (n < 1) or (n > Max) then exit;
  for i := 1 to n do read(a[i]);
  maior_segmento(a,n,primeiro,ultimo,soma);
  writeln(primeiro,' ',ultimo,' ',soma)
end.
