<%@page language="java" import="java.sql.*" %>

<%
    // Receber os dados do formulário
    String vnome = request.getParameter("txtnome");
    String vemail = request.getParameter("txtemail");
    long vcpf = Long.parseLong(request.getParameter("txtcpf"));
    String vtelefone = request.getParameter("txttelefone");
    String vendereco = request.getParameter("txtendereco");

    // Configurações do banco
    String database = "doces";
    String endereco = "jdbc:mysql://localhost:3306/" + database;
    String usuario = "root";
    String senha = "";

    String driver = "com.mysql.jdbc.Driver";

    Class.forName(driver);

    Connection conexao = DriverManager.getConnection(
        endereco, usuario, senha
    );

    PreparedStatement stm = conexao.prepareStatement("INSERT INTO clientes (cpf, nome, email, telefone, endereco) VALUES (?, ?, ?, ?, ?)");

    // Inserir os dados
    stm.setLong(1, vcpf);
    stm.setString(2, vnome);
    stm.setString(3, vemail);  
    stm.setString(4, vtelefone);
    stm.setString(5, vendereco);

    // Executar
    stm.executeUpdate();

    // Fechar
    stm.close();
    conexao.close();

    out.print("<!DOCTYPE html><html lang='pt-br'><head><meta charset='UTF-8'><meta name='viewport' content='width=device-width, initial-scale=1'><title>Cadastro concluído</title><link rel='stylesheet' href='" + request.getContextPath() + "/web/style.css?v=2'></head><body class='pagina-cadastro'>");
    out.print("<main class='mensagem'><h2>Cadastrado!</h2><p>Seus dados foram cadastrados com sucesso.</p><a class='botao' href='inicio.jsp'>Voltar aos produtos</a></main>");
    out.print("</body></html>");
%>
