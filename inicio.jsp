<%@ page language="java" import="java.sql.*" %>
<%@ page import="java.util.List, java.util.ArrayList, java.io.FileWriter, java.io.IOException" %>

<!DOCTYPE html>
<html lang="pt-br">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Docix</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/web/style.css?v=2">
</head>
<body class="pagina-produtos">

    <%
        //Conexão com o banco de dados
        String database = "doces";
        String endereco = "jdbc:mysql://localhost:3306/" + database;
        String usuario = "root";
        String senha = "";

        String driver = "com.mysql.jdbc.Driver";
        Class.forName(driver);

        Connection conexao = DriverManager.getConnection(endereco, usuario, senha);

        //Puxando os produtos
        PreparedStatement stm = conexao.prepareStatement("select * from produtos");

        ResultSet dados = stm.executeQuery();
    %>
    <form action='comprar.jsp' method='post'>
        <header class="cabecalho">
            <h1>Docix</h1>
            <button type='submit'>Comprar</button>
            <a href="cadastro.html" class="botao">Cadastrar-se</a>
        </header>
        <div class="container-produtos">
            <%
                while (dados.next()) {

                    out.print("<div class='produto'>");

                        //Exibe as informações do produto
                        out.print("<p class='nome'>"+dados.getString("nome")+"</p>" );
                        out.print("<p class='valor'>"+dados.getString("valor")+"</p>");
                        out.print("<p class='qtd_unidades'>Unidades por caixa: "+dados.getString("qtd_unidades")+"</p>");

                        //id do produto
                        out.print("<input type='hidden' name='idProduto' value='" + dados.getString("id") + "'>");

                        //Quantidade a ser adcionada
                        out.print("<label>Quantidade:</label>");
                        out.print("<input type='number' name='quantidade' min='0' max='" + dados.getString("estoque") + "' value='0' required>");
                        
                        out.print("");

                    out.print("</div>");
                }    
            %> 
        </div>
        
        
    </form> 

    <%
        dados.close();
        stm.close();
        conexao.close();
    %>
