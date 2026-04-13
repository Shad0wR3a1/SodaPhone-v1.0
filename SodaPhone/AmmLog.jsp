<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" import="java.sql.*,java.util.*" %>
<%
    // 1. VERIFICA PERMESSI (Solo Admin)
    Integer permessi = (Integer) session.getAttribute("permessi");
    if (permessi == null || permessi != 1) {
        response.sendRedirect("home.jsp");
        return;
    }

    String idUtente = request.getParameter("id");
    if (idUtente == null || idUtente.isEmpty()) {
        response.sendRedirect("operatore.jsp");
        return;
    }

    Connection conn = null;
    String nomeUtente = "Utente";
    String emailUtente = "";
    List<Map<String, String>> logs = new ArrayList<>();

    try {
        String dbUrl = "jdbc:mysql://localhost:3306/sodaphone";
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbUrl, "root", "");

        // 2. RECUPERO EMAIL UTENTE DALL'ID
        PreparedStatement psUser = conn.prepareStatement("SELECT nome, email FROM utenti WHERE id = ?");
        psUser.setString(1, idUtente);
        ResultSet rsUser = psUser.executeQuery();
        
        if (rsUser.next()) {
            nomeUtente = rsUser.getString("nome");
            emailUtente = rsUser.getString("email");
        } else {
            response.sendRedirect("operatore.jsp?error=notfound");
            return;
        }

        // 3. QUERY SQL UNIFICATA (Basata sulle tue foto)
        // Usiamo data_modifica per offerte_log e data_accesso per cronologia_accessi
        String sqlLog = 
            "SELECT data_modifica AS data_ora, 'OFFERTA' AS tipo, azione AS descr, id_offerta AS valore " +
            "FROM offerte_log WHERE utente_email = ? " +
            "UNION ALL " +
            "SELECT data_accesso AS data_ora, 'ACCESSO' AS tipo, 'Accesso eseguito' AS descr, NULL AS valore " +
            "FROM cronologia_accessi WHERE email = ? " +
            "ORDER BY data_ora DESC";
        
        PreparedStatement psLog = conn.prepareStatement(sqlLog);
        psLog.setString(1, emailUtente);
        psLog.setString(2, emailUtente);
        ResultSet rsLog = psLog.executeQuery();

        while (rsLog.next()) {
            Map<String, String> log = new HashMap<>();
            log.put("data", rsLog.getString("data_ora"));
            log.put("tipo", rsLog.getString("tipo"));
            log.put("desc", rsLog.getString("descr"));
            log.put("valore", rsLog.getString("valore")); // Qui appare l'ID offerta o NULL
            logs.add(log);
        }

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if (conn != null) try { conn.close(); } catch (Exception e) {}
    }
%>

<!DOCTYPE html>
<html lang="it">
<head>
    <meta charset="UTF-8">
    <title>Log Attività - <%= nomeUtente %></title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">
    <style>
        :root { --bg: #f8fafc; --card: #ffffff; --text: #1e293b; --secondary: #3a7bd5; --border: #e2e8f0; }
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }
        body { background: var(--bg); color: var(--text); padding: 40px; }
        .container { max-width: 900px; margin: 0 auto; }
        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px; }
        .back-btn { text-decoration: none; color: var(--secondary); font-weight: 600; display: flex; align-items: center; gap: 8px; }
        .log-card { background: var(--card); border-radius: 20px; border: 1px solid var(--border); overflow: hidden; box-shadow: 0 4px 6px rgba(0,0,0,0.05); }
        table { width: 100%; border-collapse: collapse; }
        th { background: #fcfcfd; text-align: left; padding: 15px 20px; font-size: 0.8rem; color: #64748b; text-transform: uppercase; border-bottom: 1px solid var(--border); }
        td { padding: 18px 20px; border-bottom: 1px solid var(--border); font-size: 0.9rem; }
        .badge { padding: 5px 12px; border-radius: 6px; font-size: 0.7rem; font-weight: 800; text-transform: uppercase; }
        .badge-offerta { background: #dcfce7; color: #166534; }
        .badge-accesso { background: #e0f2fe; color: #0369a1; }
    </style>
</head>
<body>

    <div class="container">
        <div class="header">
            <div>
                <a href="utenti.jsp" class="back-btn"><i class="fas fa-arrow-left"></i> Torna alla sezione Utenti</a>
                <h1 style="margin-top: 10px;">Cronologia Attività</h1>
                <p style="color: #64748b;">Utente: <strong><%= nomeUtente %></strong> (<%= emailUtente %>)</p>
            </div>
            <button onclick="window.print()" style="cursor:pointer; background:white; border:1px solid var(--border); padding: 10px 15px; border-radius: 10px; font-weight: 600;">
                <i class="fas fa-print"></i> Stampa
            </button>
        </div>

        <div class="log-card">
            <table>
                <thead>
                    <tr>
                        <th>Data e Ora</th>
                        <th>Tipo</th>
                        <th>Azione / Dettagli</th>
                        <th>ID Offerta</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (logs.isEmpty()) { %>
                        <tr>
                            <td colspan="4" style="text-align: center; padding: 50px; color: #94a3b8;">
                                <i class="fas fa-search" style="font-size: 2rem; display: block; margin-bottom: 10px;"></i>
                                Nessuna attività trovata per: <%= emailUtente %>
                            </td>
                        </tr>
                    <% } else { 
                        for (Map<String, String> log : logs) { 
                            boolean isOfferta = log.get("tipo").equals("OFFERTA");
                    %>
                        <tr>
                            <td style="color: #64748b;"><%= log.get("data") %></td>
                            <td>
                                <span class="badge <%= isOfferta ? "badge-offerta" : "badge-accesso" %>">
                                    <%= log.get("tipo") %>
                                </span>
                            </td>
                            <td style="font-weight: 500;"><%= log.get("desc") %></td>
                            <td style="font-weight: 700;">
                                <%= (log.get("valore") != null && !log.get("valore").equals("0")) ? "#" + log.get("valore") : "-" %>
                            </td>
                        </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>
    </div>

</body>
</html>