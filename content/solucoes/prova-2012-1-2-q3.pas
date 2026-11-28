program lados_do_triangulo;
var xa,ya,xb,yb,xc,yc: Real;

function distancia(x,y,u,v: Real): Real;
begin
  distancia := sqrt((x-u)*(x-u)+(y-v)*(y-v))
end;

begin
read(xa,ya,xb,yb,xc,yc);
while (xa <> 0) or (ya <> 0) or (xb <> 0) or (yb <> 0) or (xc <> 0) or (yc <> 0) do
begin
  writeln(distancia(xa,ya,xb,yb):0:2,' ',distancia(xa,ya,xc,yc):0:2,' ',
          distancia(xb,yb,xc,yc):0:2);
  read(xa,ya,xb,yb,xc,yc)
end
end.
