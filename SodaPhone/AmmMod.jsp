<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" import="java.sql.*,java.util.*" %>
<%
    // 1. VERIFICA PERMESSI (Solo Admin)
    Integer permessi = (Integer) session.getAttribute("permessi");
    if (permessi == null || permessi != 1) {
        response.sendRedirect("home.jsp");
        return;
    }

    String idUtente = request.getParameter("id");
    String messaggio = null;
    
    // Dati dell'utente da popolare nel form
    String nome = "", email = "", tel = "", credito = "", giga_t = "";

    Connection conn = null;
    try {
        String dbUrl = "jdbc:mysql://localhost:3306/sodaphone";
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbUrl, "root", "");

        // --- LOGICA DI AGGIORNAMENTO ---
        String azione = request.getParameter("azione");
        if ("aggiorna".equals(azione)) {
            try {
                String nuovoNome = request.getParameter("nome");
                String nuovaEmail = request.getParameter("email");
                String nuovoTel = request.getParameter("telefono");
                
                // FIX: Usiamo Double.parseDouble per evitare errori con stringhe tipo "40.00"
                double nuovoCredito = Double.parseDouble(request.getParameter("credito"));
                
                // FIX: Leggiamo come double e castiamo a int per i giga
                int nuoviGiga = (int) Double.parseDouble(request.getParameter("giga_totali"));

                PreparedStatement psUpd = conn.prepareStatement(
                    "UPDATE utenti SET nome=?, email=?, telefono=?, credito=?, giga_totali=? WHERE id=?"
                );
                psUpd.setString(1, nuovoNome);
                psUpd.setString(2, nuovaEmail);
                psUpd.setString(3, nuovoTel);
                psUpd.setDouble(4, nuovoCredito);
                psUpd.setInt(5, nuoviGiga);
                psUpd.setString(6, idUtente);
                
                psUpd.executeUpdate();
                response.sendRedirect("operatore.jsp?msg=updated"); 
                return;
            } catch (NumberFormatException nfe) {
                messaggio = "Errore: Formato numerico non valido per Credito o Giga.";
            }
        }

        // --- CARICAMENTO DATI ATTUALI ---
        PreparedStatement psSel = conn.prepareStatement("SELECT * FROM utenti WHERE id = ?");
        psSel.setString(1, idUtente);
        ResultSet rs = psSel.executeQuery();

        if (rs.next()) {
            nome = rs.getString("nome");
            email = rs.getString("email");
            tel = rs.getString("telefono");
            credito = rs.getString("credito");
            giga_t = rs.getString("giga_totali");
        } else {
            response.sendRedirect("operatore.jsp?error=not_found");
            return;
        }

    } catch (Exception e) {
        messaggio = "Errore: " + e.getMessage();
    } finally {
        if (conn != null) try { conn.close(); } catch (Exception e) {}
    }
%>

<!DOCTYPE html>
<html lang="it">
<head>
    <meta charset="UTF-8">
    <title>Modifica Utente - SodaAdmin</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root { --secondary: #3a7bd5; --bg: #f8fafc; --card: #ffffff; --text: #1e293b; --border: #e2e8f0; --danger: #ff4757; }
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }
        body { background: var(--bg); color: var(--text); display: flex; justify-content: center; align-items: center; min-height: 100vh; padding: 20px; }
        
        .mod-card { background: var(--card); width: 100%; max-width: 500px; padding: 40px; border-radius: 24px; border: 1px solid var(--border); box-shadow: 0 10px 25px rgba(0,0,0,0.05); }
        h1 { font-size: 1.5rem; font-weight: 800; margin-bottom: 10px; text-align: center; }
        p.subtitle { color: #64748b; text-align: center; margin-bottom: 30px; font-size: 0.9rem; }

        .form-group { margin-bottom: 20px; }
        label { display: block; font-weight: 600; font-size: 0.85rem; margin-bottom: 8px; color: #64748b; }
        input { width: 100%; padding: 12px; border-radius: 12px; border: 1px solid var(--border); outline: none; transition: 0.3s; font-size: 1rem; }
        input:focus { border-color: var(--secondary); box-shadow: 0 0 0 4px rgba(58, 123, 213, 0.1); }

        .alert-error { background: #fee2e2; color: #991b1b; padding: 12px; border-radius: 10px; margin-bottom: 20px; font-size: 0.85rem; font-weight: 600; text-align: center; }

        .btn-container { display: flex; gap: 15px; margin-top: 30px; }
        .btn { flex: 1; padding: 14px; border-radius: 12px; font-weight: 700; cursor: pointer; transition: 0.3s; border: none; font-size: 0.95rem; text-align: center; text-decoration: none; }
        .btn-save { background: var(--secondary); color: white; }
        .btn-save:hover { opacity: 0.9; transform: translateY(-2px); box-shadow: 0 4px 12px rgba(58, 123, 213, 0.2); }
        .btn-cancel { background: #f1f5f9; color: #64748b; }
        .btn-cancel:hover { background: #e2e8f0; }
    </style>
</head>
<body>

    <div class="mod-card">
        <h1>Modifica Profilo</h1>
        <p class="subtitle">Stai aggiornando l'utente ID: <strong>#<%= idUtente %></strong></p>

        <% if (messaggio != null) { %>
            <div class="alert-error">
                <i class="fas fa-exclamation-circle"></i> <%= messaggio %>
            </div>
        <% } %>

        <form action="AmmMod.jsp" method="POST">
            <input type="hidden" name="id" value="<%= idUtente %>">
            <input type="hidden" name="azione" value="aggiorna">

            <div class="form-group">
                <label>Nome Completo</label>
                <input type="text" name="nome" value="<%= nome %>" required>
            </div>

            <div class="form-group">
                <label>Indirizzo Email</label>
                <input type="email" name="email" value="<%= email %>" required>
            </div>

            <div class="form-group">
                <label>Numero di Telefono</label>
                <input type="text" name="telefono" value="<%= tel != null ? tel : "" %>" placeholder="Esempio: 3331234567">
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                <div class="form-group">
                    <label>Credito (€)</label>
                    <input type="number" step="0.01" name="credito" value="<%= credito %>" required>
                </div>
                <div class="form-group">
                    <label>Soglia Giga (GB)</label>
                    <input type="number" name="giga_totali" value="<%= giga_t %>" required>
                </div>
            </div>

            <div class="btn-container">
                <a href="utenti.jsp" class="btn btn-cancel">Annulla</a>
                <button type="submit" class="btn btn-save">Salva Modifiche</button>
            </div>
        </form>
    </div>

</body>
</html>