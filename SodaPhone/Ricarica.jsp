<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*, java.util.Locale" %>
<%
    // 1. Recupero dati dalla sessione e dal form
    String userEmail = (String) session.getAttribute("userEmail");
    String amountStr = request.getParameter("amount");

    if (userEmail != null && amountStr != null) {
        Connection conn = null;
        try {
            double valore = Double.parseDouble(amountStr);
            
            // 2. Connessione al database
            String dbUrl = "jdbc:mysql://localhost:3306/sodaphone";
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(dbUrl, "root", "");

            // 3. AGGIORNA CREDITO UTENTE
            // Correzione: assicurati di passare sia il valore che l'email
            PreparedStatement psRec = conn.prepareStatement("UPDATE utenti SET credito = credito + ? WHERE email = ?");
            psRec.setDouble(1, valore);
            psRec.setString(2, userEmail); // <--- MANCAVA QUESTO!
            psRec.executeUpdate();
            psRec.close();

            // 4. INSERISCE NEI LOG (Per la cronologia a destra nella Dashboard)
            PreparedStatement psLog = conn.prepareStatement(
                "INSERT INTO offerte_log (utente_email, azione, data_modifica) VALUES (?, 'Ricarica', NOW())"
            );
            psLog.setString(1, userEmail);
            psLog.executeUpdate();
            psLog.close();

            // 5. INSERISCE NELLA TABELLA TRANSAZIONI
            PreparedStatement psTr = conn.prepareStatement(
                "INSERT INTO transazioni (email, tipo, importo, data) VALUES (?, 'Ricarica', ?, NOW())"
            );
            psTr.setString(1, userEmail);
            psTr.setDouble(2, valore);
            psTr.executeUpdate();
            psTr.close();

        } catch (Exception e) {
            // Log dell'errore sulla console del server per debug
            e.printStackTrace();
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
            }
        }
    }

    // Torna alla dashboard (i dati ricaricati appariranno subito)
    response.sendRedirect("home.jsp");
%>