<%@ page language="java" import="java.sql.*, java.math.BigDecimal, java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="pt-br">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Comprar - Docix</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/web/style.css?v=2">
</head>
<body class="pagina-compra">
    <header class="cabecalho">
        <h1>Docix</h1>
        <a href="inicio.jsp">Voltar aos produtos</a>
    </header>

    <%
        // Configurações de acesso ao banco de dados.
        String endereco = "jdbc:mysql://localhost:3306/doces";
        String usuario = "root";
        String senha = "";
        Class.forName("com.mysql.jdbc.Driver");

        // Dados enviados pela página de produtos e pelo formulário de compra.
        String mensagem = "";
        boolean compraConcluida = false;
        String[] ids = request.getParameterValues("idProduto");
        String[] quantidades = request.getParameterValues("quantidade");
        String cpfDigitado = request.getParameter("cpf");

        if ("POST".equalsIgnoreCase(request.getMethod()) && cpfDigitado != null) {
            Connection conexaoCompra = null;
            try {
                // Confere se a lista de produtos recebida está completa.
                if (ids == null || quantidades == null || ids.length != quantidades.length) {
                    throw new Exception("Volte aos produtos e escolha o que deseja comprar.");
                }

                conexaoCompra = DriverManager.getConnection(endereco, usuario, senha);
                // A transação garante que a venda e a atualização do estoque sejam feitas juntas.
                conexaoCompra.setAutoCommit(false);
                    // Confere se o CPF informado pertence a um cliente cadastrado.
                    PreparedStatement cliente = conexaoCompra.prepareStatement("SELECT cpf FROM clientes WHERE cpf = ?");
                    cliente.setLong(1, Long.parseLong(cpfDigitado));
                    ResultSet clienteEncontrado = cliente.executeQuery();
                    if (!clienteEncontrado.next()) {
                        throw new Exception("CPF não cadastrado. Faça seu cadastro antes de comprar.");
                    }
                    clienteEncontrado.close();
                    cliente.close();

                    // Guarda os produtos escolhidos e soma quantidades repetidas.
                    Map<Integer, Integer> itens = new LinkedHashMap<Integer, Integer>();
                    for (int i = 0; i < ids.length; i++) {
                        int id = Integer.parseInt(ids[i]);
                        int quantidade = Integer.parseInt(quantidades[i]);
                        if (quantidade > 0) {
                            Integer anterior = itens.get(Integer.valueOf(id));
                            itens.put(Integer.valueOf(id), Integer.valueOf(quantidade + (anterior == null ? 0 : anterior.intValue())));
                        }
                    }
                    if (itens.isEmpty()) {
                        throw new Exception("Nenhum produto foi escolhido.");
                    }

                    // Consulta preços e estoque para calcular o total da compra.
                    BigDecimal total = BigDecimal.ZERO;
                    PreparedStatement produto = conexaoCompra.prepareStatement("SELECT valor, estoque FROM produtos WHERE id = ? FOR UPDATE");
                    for (Map.Entry<Integer, Integer> item : itens.entrySet()) {
                        produto.setInt(1, item.getKey().intValue());
                        ResultSet dadoProduto = produto.executeQuery();
                        if (!dadoProduto.next()) {
                            dadoProduto.close();
                            throw new Exception("Um dos produtos escolhidos não existe mais.");
                        }
                        BigDecimal valor = dadoProduto.getBigDecimal("valor");
                        int estoque = dadoProduto.getInt("estoque");
                        dadoProduto.close();
                        if (item.getValue().intValue() > estoque) {
                            throw new Exception("Estoque insuficiente para o produto ID " + item.getKey() + ".");
                        }
                        total = total.add(valor.multiply(BigDecimal.valueOf(item.getValue().intValue())));
                    }
                    produto.close();

                    // Registra a venda e recupera o ID gerado pelo banco.
                    PreparedStatement venda = conexaoCompra.prepareStatement(
                        "INSERT INTO vendas (id_cliente, total) VALUES (?, ?)", Statement.RETURN_GENERATED_KEYS);
                    venda.setLong(1, Long.parseLong(cpfDigitado));
                    venda.setBigDecimal(2, total);
                    venda.executeUpdate();
                    ResultSet chaveVenda = venda.getGeneratedKeys();
                    if (!chaveVenda.next()) {
                        throw new Exception("Não foi possível obter o número da venda.");
                    }
                    int idVenda = chaveVenda.getInt(1);
                    chaveVenda.close();
                    venda.close();

                    // Registra cada item da venda e desconta a quantidade do estoque.
                    PreparedStatement itemVenda = conexaoCompra.prepareStatement(
                        "INSERT INTO itens_vendas (id_produto, id_venda, quantidade) VALUES (?, ?, ?)");
                    PreparedStatement atualizarEstoque = conexaoCompra.prepareStatement(
                        "UPDATE produtos SET estoque = estoque - ? WHERE id = ?");
                    for (Map.Entry<Integer, Integer> item : itens.entrySet()) {
                        itemVenda.setInt(1, item.getKey().intValue());
                        itemVenda.setInt(2, idVenda);
                        itemVenda.setInt(3, item.getValue().intValue());
                        itemVenda.executeUpdate();
                        atualizarEstoque.setInt(1, item.getValue().intValue());
                        atualizarEstoque.setInt(2, item.getKey().intValue());
                        atualizarEstoque.executeUpdate();
                    }
                    itemVenda.close();
                    atualizarEstoque.close();
                    conexaoCompra.commit();
                    compraConcluida = true;
                    mensagem = "Compra registrada com sucesso! Total: R$ " + total.toPlainString();
            } catch (Exception erro) {
                // Em caso de erro, desfaz as alterações da transação.
                mensagem = erro.getMessage();
                if (conexaoCompra != null) {
                    try { conexaoCompra.rollback(); } catch (SQLException ignorado) { }
                }
            } finally {
                if (conexaoCompra != null) {
                    try { conexaoCompra.close(); } catch (SQLException ignorado) { }
                }
            }
        }
    %>

    <%-- Mostra o resultado do processamento da compra. --%>
    <% if (!mensagem.equals("")) { %>
        <p><%= mensagem %></p>
    <% } %>

    <% if (compraConcluida) { %>
        <p><a href="inicio.jsp">Voltar aos produtos</a></p>
    <% } else if (ids == null || quantidades == null || ids.length != quantidades.length) { %>
        <p>Volte aos produtos e escolha o que deseja comprar.</p>
    <% } else { %>
        <%-- Exibe os produtos escolhidos e solicita o CPF do cliente. --%>
        <form action="comprar.jsp" method="post" class="formulario-compra">
            <h2>Produtos escolhidos</h2>
            <%
                // Busca os nomes para confirmar os itens antes de finalizar a compra.
                Connection conexao = DriverManager.getConnection(endereco, usuario, senha);
                PreparedStatement produtoEscolhido = conexao.prepareStatement("SELECT nome FROM produtos WHERE id = ?");
                int produtosExibidos = 0;
                for (int i = 0; i < ids.length; i++) {
                    int id = Integer.parseInt(ids[i]);
                    int quantidade = Integer.parseInt(quantidades[i]);
                    if (quantidade > 0) {
                        produtoEscolhido.setInt(1, id);
                        ResultSet dado = produtoEscolhido.executeQuery();
                        if (dado.next()) {
                            produtosExibidos++;
            %>
                            <p>
                                <label><%= dado.getString("nome") %> — Quantidade: <%= quantidade %></label>
                                <input type="hidden" name="idProduto" value="<%= id %>">
                                <input type="hidden" name="quantidade" value="<%= quantidade %>">
                            </p>
            <%
                        }
                        dado.close();
                    }
                }
                produtoEscolhido.close();
                conexao.close();
                if (produtosExibidos == 0) {
            %>
                    <p>Nenhum produto foi escolhido. Volte e informe uma quantidade maior que zero.</p>
            <%
                }
            %>
            <% if (produtosExibidos > 0) { %>
                <p>
                    <label for="cpf">CPF cadastrado (somente números):</label>
                    <input type="text" id="cpf" name="cpf" inputmode="numeric" maxlength="11" pattern="[0-9]{11}" required>
                </p>
                <button type="submit">Comprar</button>
            <% } %>
        </form>
    <% } %>
</body>
</html>
