program ordena_datas;
const Max = 64; { Capacidade da demonstracao no simulador. }
type TDatas = array[1..Max,1..3] of Integer;
var datas: TDatas;
    n,i,j: Integer;

function anterior(var d: TDatas; i,j: Integer): Boolean;
begin
  if d[i,3] <> d[j,3] then anterior := d[i,3] < d[j,3]
  else if d[i,2] <> d[j,2] then anterior := d[i,2] < d[j,2]
  else anterior := d[i,1] < d[j,1]
end;

procedure ordenar(var d: TDatas; n: Integer);
var i,j,k,aux: Integer;
begin
  for i := 2 to n do
  begin
    j := i;
    while (j > 1) and anterior(d,j,j-1) do
    begin
      for k := 1 to 3 do
      begin
        aux := d[j,k]; d[j,k] := d[j-1,k]; d[j-1,k] := aux
      end;
      j := j-1
    end
  end
end;

begin
  read(n);
  if (n < 1) or (n > Max) then exit;
  for i := 1 to n do
    for j := 1 to 3 do read(datas[i,j]);
  ordenar(datas,n);
  for i := 1 to n do writeln(datas[i,1],' ',datas[i,2],' ',datas[i,3])
end.
