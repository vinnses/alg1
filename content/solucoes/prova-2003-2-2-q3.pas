program soma_das_horas;
var h1,m1,h2,m2,h,m: Integer;

procedure mostrar(h,m: Integer);
begin
  write(h,':');
  if m < 10 then write('0');
  write(m)
end;

begin
  read(h1,m1,h2,m2);
  h := h1+h2+(m1+m2) div 60;
  m := (m1+m2) mod 60;
  mostrar(h1,m1);
  write(' + ');
  mostrar(h2,m2);
  write(' = ');
  mostrar(h,m);
  writeln
end.
