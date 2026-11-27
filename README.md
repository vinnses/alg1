# Laboratório de Algoritmos

Teste de mesa visual para vetores e matrizes. Escolha C ou Pascal, abra um arquivo-fonte ou edite o código inicial. Em C, o laboratório abre com a busca da maior submatriz quadrada de uns em uma matriz 10 × 10. O resultado esperado tem cantos em `(4,5)` e `(7,8)`, com a numeração do enunciado a partir de 1. A visualização acompanha a linha e a coluna do percurso e mantém em destaque a última célula até o próximo acesso. O player reúne as operações da mesma instrução em um passo. As checagens do laço aparecem nos detalhes e a saída se atualiza ao longo da reprodução. **Salvar código** baixa o texto do editor como arquivo da linguagem selecionada. Use **Entrada e saída esperada** para fornecer dados lidos pelo programa e comparar sua saída com um caso de teste.

## Abrir

Abra [laboratorio-offline.html](dist/laboratorio-offline.html) no Chromium ou em um navegador compatível. O HTML inclui a interface e o simulador e funciona com a rede desligada. Para hospedagem estática, publique a pasta `dist/`. Para pré-visualizar essa pasta localmente, execute `python -m http.server --directory dist` e abra `http://localhost:8000`.

Após editar o site, execute `node build-offline.mjs` para atualizar a versão autocontida. Os testes do motor rodam com `node --test tests/engine.test.mjs`.

## Perfil de simulação

| Linguagem | Recursos iniciais |
| --- | --- |
| C | `int` de 32 bits, vetores e matrizes com dimensões constantes, lista de inicialização com chaves, funções definidas no código com parâmetros escalares e arrays, `if`, `while`, `for`, `return`, `break` e `continue`. A entrada usa `scanf` com `%d` e destinos como `&x` ou `&a[i][j]`. A saída usa `printf` com `%d`, `%i` e `%%`. |
| Pascal | Perfil ObjFPC com `Integer` e `LongInt` de 32 bits, `Boolean`, `array` de faixa explícita, tipos nomeados, funções e procedimentos de primeiro nível, parâmetros por valor e `var`, `if`, `for`, `while` e `repeat`. A entrada de inteiros usa `read` e `readln` e a saída usa `write` e `writeln`. |

As dimensões aceitam expressões constantes. Em C, use um literal ou um `#define` com inteiro decimal. Ponteiros, alocação dinâmica, ponto flutuante e bibliotecas gerais estão fora do recorte. Para simular C, defina `int main(void)` ou `int main()`. A execução didática avalia os operandos e os argumentos da esquerda para a direita quando C deixa a ordem em aberto. Use instruções separadas quando a ordem afetar o resultado.

O simulador sinaliza índices fora da faixa, divisão inteira por zero, valores indefinidos e resultados aritméticos fora da faixa de inteiros representada. Cada estrutura pode ter até 1.024 células. A simulação tem um limite de 24.000 registros. A comparação de saída ignora uma quebra de linha final.

Em C, o comentário `// @janela matriz topo esquerda lado` imediatamente antes da definição de uma função marca uma janela quadrada. Os nomes nessa ordem identificam os parâmetros da matriz, da linha inicial, da coluna inicial e do lado. Use o retorno 1 para validar a janela ou 0 para rejeitá-la. O player colore a região inteira e reúne os acessos internos nos detalhes.
