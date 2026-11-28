program localizacao_geografica;
type TCoordenadas = record
       grau,minuto,segundo: Integer;
       direcao: Char;
     end;
     TLocalizacao = record
       latitude,longitude: TCoordenadas;
     end;
var cidade: TLocalizacao;

procedure ler(var c: TCoordenadas);
begin
  readln(c.grau,c.minuto,c.segundo);
  readln(c.direcao)
end;

procedure imprimir(var c: TCoordenadas);
begin
  writeln(c.grau,' graus ',c.minuto,' min ',c.segundo,' seg ',c.direcao)
end;

begin
  { Leia os tres componentes em uma linha e a direcao na seguinte. }
  ler(cidade.latitude);
  ler(cidade.longitude);
  imprimir(cidade.latitude);
  imprimir(cidade.longitude)
end.
