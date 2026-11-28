program compara_datas;
var d1,m1,a1,d2,m2,a2: Integer;

function anterior(dia1,mes1,ano1,dia2,mes2,ano2: Integer): Boolean;
begin
  if ano1 <> ano2 then anterior := ano1 < ano2
  else if mes1 <> mes2 then anterior := mes1 < mes2
  else anterior := dia1 < dia2
end;

begin
  read(d1,m1,a1,d2,m2,a2);
  writeln(anterior(d1,m1,a1,d2,m2,a2))
end.
