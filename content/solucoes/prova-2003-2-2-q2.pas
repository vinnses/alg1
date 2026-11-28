program tipos_e_atribuicoes;
var quantidade: Integer;
    peso: Real;
    positivo: Boolean;

begin
  { O tipo de cada expressao precisa ser compativel com seu destino.
    quantidade := true ou positivo := 1 causam erro de compilacao.
    O valor inteiro pode ser promovido a Real, mas uma divisao produz
    um Real e sua atribuicao a Integer exige conversao explicita.
    O exemplo executa apenas atribuicoes validas. }
  quantidade := 3;
  peso := quantidade/2;
  positivo := peso > 0;
  writeln(quantidade,' ',peso:0:2,' ',positivo)
end.
