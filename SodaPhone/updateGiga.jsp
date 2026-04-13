<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*" %>
<%
    String email = (String) session.getAttribute("userEmail");
    String consumoParam = request.getParameter("consumo");

    if (email != null && consumoParam != null) {
        try {
            double consumo = Double.parseDouble(consumoParam);
            
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/sodaphone", "root", "");
            
            // UPDATE: Aggiungiamo il consumo simulato a quello già esistente
            String sql = "UPDATE utenti SET giga_usati = giga_usati + ? WHERE email = ?";
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setDouble(1, consumo);
            pstmt.setString(2, email);
            
            pstmt.executeUpdate();
            
            pstmt.close();
            conn.close();
            
            // Risposta ok per il JavaScript
            response.setStatus(HttpServletResponse.SC_OK);
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
%>