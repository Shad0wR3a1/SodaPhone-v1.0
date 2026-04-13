<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*" %>
<%
    Integer permessi = (Integer) session.getAttribute("permessi");
    String idUtente = request.getParameter("id");

    if (permessi != null && permessi == 1 && idUtente != null) {
        Connection conn = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/sodaphone", "root", "");
            
            PreparedStatement ps = conn.prepareStatement("DELETE FROM utenti WHERE id = ?");
            ps.setString(1, idUtente);
            ps.executeUpdate();
            
            // Torna alla lista con un messaggio di successo
            response.sendRedirect("utenti.jsp?msg=deleted");
        } catch (Exception e) {
            response.sendRedirect("utenti.jsp?msg=error");
        } finally {
            if (conn != null) conn.close();
        }
    } else {
        response.sendRedirect("utenti.jsp");
    }
%>