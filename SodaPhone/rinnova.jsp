<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.sql.*,java.util.*" %>
<%
    String email = (String) session.getAttribute("userEmail");
    if (email == null) {
        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
        return;
    }

    Connection conn = null;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/sodaphone", "root", "");
        conn.setAutoCommit(false); // Inizia transazione

        // 1. Calcola il costo totale delle offerte attive
        double costoTotale = 0;
        String sqlCosto = "SELECT SUM(o.prezzo) as totale FROM offerte o " +
                         "JOIN utenti_offerte uo ON o.id = uo.id_offerta WHERE uo.email_utente = ?";
        PreparedStatement ps1 = conn.prepareStatement(sqlCosto);
        ps1.setString(1, email);
        ResultSet rs1 = ps1.executeQuery();
        if (rs1.next()) {
            costoTotale = rs1.getDouble("totale");
        }

        // 2. Controlla il credito attuale dell'utente
        double creditoAttuale = 0;
        PreparedStatement ps2 = conn.prepareStatement("SELECT credito FROM utenti WHERE email = ?");
        ps2.setString(1, email);
        ResultSet rs2 = ps2.executeQuery();
        if (rs2.next()) {
            creditoAttuale = rs2.getDouble("credito");
        }

        // 3. Logica di rinnovo
        if (creditoAttuale >= costoTotale && costoTotale > 0) {
            // Sottrae credito e resetta i consumi
            String sqlUpdate = "UPDATE utenti SET credito = credito - ?, giga_usati = 0, sms_usati = 0, minuti_usati = 0 WHERE email = ?";
            PreparedStatement ps3 = conn.prepareStatement(sqlUpdate);
            ps3.setDouble(1, costoTotale);
            ps3.setString(2, email);
            ps3.executeUpdate();

            // Aggiungi un log dell'operazione
            PreparedStatement psLog = conn.prepareStatement("INSERT INTO offerte_log (utente_email, azione, data_modifica) VALUES (?, 'Rinnovo Offerte', NOW())");
            psLog.setString(1, email);
            psLog.executeUpdate();

            conn.commit();
            out.print("success");
        } else if (costoTotale == 0) {
            out.print("no_offers");
        } else {
            out.print("insufficient_credit");
        }

    } catch (Exception e) {
        if (conn != null) try { conn.rollback(); } catch (SQLException se) {}
        e.printStackTrace();
        response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
    } finally {
        if (conn != null) try { conn.close(); } catch (Exception e) {}
    }
%>