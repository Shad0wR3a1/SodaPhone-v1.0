<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" import="java.sql.*,java.util.*" %>
<%
    // 1. CONFIGURAZIONE E SESSIONE
    String dbUrl = "jdbc:mysql://localhost:3306/sodaphone";
    String dbUser = "root";
    String dbPass = "";
    
    Connection conn = null;
    double totaleCostiExtra = 0.0; 

    if (session.getAttribute("userEmail") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String utenteEmail = (String) session.getAttribute("userEmail");

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);

        // 2. RECUPERO PREFERENZE (Per Tema e Lingua)
        PreparedStatement psUser = conn.prepareStatement("SELECT tema, lingua FROM utenti WHERE email=?");
        psUser.setString(1, utenteEmail);
        ResultSet rsUser = psUser.executeQuery();
        if (rsUser.next()) {
            session.setAttribute("temaSalvato", rsUser.getString("tema"));
            session.setAttribute("linguaSalvata", rsUser.getString("lingua"));
        }
        rsUser.close(); psUser.close();

        // 3. LOGICA DI AGGIORNAMENTO + LOG MOVIMENTI
        String idOfferta = request.getParameter("idOfferta");
        String azione = request.getParameter("azione"); 

        if (idOfferta != null && azione != null) {
            if (azione.equals("1")) {
                // Attivazione
                PreparedStatement psAdd = conn.prepareStatement("INSERT IGNORE INTO utenti_offerte (email_utente, id_offerta) VALUES (?, ?)");
                psAdd.setString(1, utenteEmail);
                psAdd.setInt(2, Integer.parseInt(idOfferta));
                psAdd.executeUpdate();
                psAdd.close();

                PreparedStatement psLog = conn.prepareStatement("INSERT INTO offerte_log (id_offerta, azione, stato_precedente, utente_email) VALUES (?, 'Attivata', 0, ?)");
                psLog.setInt(1, Integer.parseInt(idOfferta));
                psLog.setString(2, utenteEmail);
                psLog.executeUpdate();
                psLog.close();
            } else {
                // Disattivazione
                PreparedStatement psRem = conn.prepareStatement("DELETE FROM utenti_offerte WHERE email_utente = ? AND id_offerta = ?");
                psRem.setString(1, utenteEmail);
                psRem.setInt(2, Integer.parseInt(idOfferta));
                psRem.executeUpdate();
                psRem.close();

                PreparedStatement psLog = conn.prepareStatement("INSERT INTO offerte_log (id_offerta, azione, stato_precedente, utente_email) VALUES (?, 'Disattivata', 1, ?)");
                psLog.setInt(1, Integer.parseInt(idOfferta));
                psLog.setString(2, utenteEmail);
                psLog.executeUpdate();
                psLog.close();
            }
            response.sendRedirect("offerte.jsp");
            return;
        }

        // 4. CALCOLO COSTO TOTALE
        String sqlTot = "SELECT SUM(o.prezzo) as totale " +
                "FROM offerte o JOIN utenti_offerte uo ON o.id = uo.id_offerta " +
                "WHERE uo.email_utente = ?";
        
        PreparedStatement psT = conn.prepareStatement(sqlTot);
        psT.setString(1, utenteEmail);
        ResultSet rsT = psT.executeQuery();
        if (rsT.next()) {
            totaleCostiExtra = rsT.getDouble("totale");
        }
        rsT.close(); psT.close();
%>

<!DOCTYPE html>
<html lang="it">
<head>
    <%@ include file="stile.jsp" %>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SodaPhone - Catalogo Offerte</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root { 
            --primary: #00d2ff; --secondary: #3a7bd5; --success: #2ecc71; --danger: #ff4757; 
            --bg: #f8fafc; --card: #ffffff; --text-dark: #1e293b; --text-light: #64748b; 
            --border: #e2e8f0; --nav-active: #f1f5f9;
        }

        [data-theme="dark"] {
            --bg: #0f172a; --card: #1e293b; --text-dark: #f8fafc; --text-light: #94a3b8; 
            --border: #334155; --nav-active: #2d3748;
        }

        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }
        body { background: var(--bg); display: flex; min-height: 100vh; color: var(--text-dark); transition: 0.3s; }
        
        /* Sidebar */
        nav { width: 260px; background: var(--card); border-right: 1px solid var(--border); padding: 30px 20px; position: fixed; height: 100vh; z-index: 100; }
        .logo { font-size: 1.5rem; font-weight: 800; color: var(--secondary); text-decoration: none; display: flex; align-items: center; gap: 10px; margin-bottom: 40px; }
        .nav-links { list-style: none; }
        .nav-links a { display: flex; align-items: center; padding: 12px 15px; text-decoration: none; color: var(--text-light); border-radius: 12px; margin-bottom: 8px; transition: 0.3s; }
        .nav-links a.active { background: var(--nav-active); color: var(--secondary); font-weight: 600; }
        .nav-links i { margin-right: 12px; width: 20px; text-align: center; }

        /* Main Content */
        main { margin-left: 260px; flex-grow: 1; padding: 40px; width: calc(100% - 260px); }
        
        /* Summary Box */
        .summary-banner { background: linear-gradient(135deg, var(--secondary), var(--primary)); color: white; padding: 25px; border-radius: 20px; margin-bottom: 40px; display: flex; justify-content: space-between; align-items: center; box-shadow: 0 10px 20px rgba(58, 123, 213, 0.2); border: none; }
        .summary-info h2 { font-size: 0.9rem; text-transform: uppercase; opacity: 0.9; letter-spacing: 1px; color: white; }
        .summary-info .total-amount { font-size: 2rem; font-weight: 800; color: white; }

        /* Grid Layout */
        .offers-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: 25px; }
        
        /* Card Style */
        .offer-card { background: var(--card); border-radius: 20px; padding: 25px; border: 1px solid var(--border); box-shadow: 0 4px 12px rgba(0,0,0,0.03); transition: 0.3s; position: relative; }
        .offer-card:hover { transform: translateY(-5px); box-shadow: 0 10px 20px rgba(0,0,0,0.1); }
        .active-border { border-top: 5px solid var(--success); }
        
        .badge { position: absolute; top: 15px; right: 15px; padding: 5px 12px; border-radius: 20px; font-size: 0.7rem; font-weight: 800; text-transform: uppercase; }
        .badge-active { background: rgba(46, 204, 113, 0.15); color: var(--success); }
        .badge-inactive { background: var(--nav-active); color: var(--text-light); }

        .offer-name { font-size: 1.4rem; font-weight: 800; margin-bottom: 15px; color: var(--text-dark); }
        .offer-details { color: var(--text-light); margin-bottom: 25px; line-height: 1.6; }
        .detail-item { display: flex; align-items: center; gap: 8px; margin-bottom: 8px; }

        .btn { width: 100%; padding: 14px; border: none; border-radius: 12px; font-weight: 700; cursor: pointer; transition: 0.3s; display: flex; align-items: center; justify-content: center; gap: 10px; }
        .btn-activate { background: var(--secondary); color: white; }
        .btn-deactivate { background: rgba(255, 71, 87, 0.1); color: var(--danger); border: 1px solid rgba(255, 71, 87, 0.2); }
        .btn-deactivate:hover { background: var(--danger); color: white; }
        
        @media (max-width: 768px) { nav { width: 80px; } .nav-links span, .logo span { display: none; } main { margin-left: 80px; width: calc(100% - 80px); } }
    </style>
</head>
<body>

    <nav>
        <a href="home.jsp" class="logo">🥤 <span>SodaPhone</span></a>
        <ul class="nav-links">
            <li><a href="home.jsp"><i class="fas fa-home"></i> <span>Dashboard</span></a></li>
            <li><a href="offerte.jsp" class="active"><i class="fas fa-bolt"></i> <span>Offerte</span></a></li>
            <li><a href="movimenti.jsp"><i class="fas fa-history"></i> <span>Movimenti</span></a></li>
            <li><a href="profilo.jsp"><i class="fas fa-user"></i> <span>Profilo</span></a></li>
            
            <li style="margin-top: 20px; border-top: 1px solid var(--border); padding-top: 20px;">
                <a href="index.jsp" style="color: var(--danger);">
                    <i class="fas fa-sign-out-alt"></i> <span>Logout</span>
                </a>
            </li>
        </ul>
    </nav>

    <main>
        <header style="margin-bottom: 30px;">
            <h1>Tutte le Offerte SodaPhone ⚡</h1>
            <p style="color: var(--text-light);">Esplora il catalogo completo e gestisci le tue promozioni.</p>
        </header>

        <div class="summary-banner">
            <div class="summary-info">
                <h2>Spesa Extra Attuale (Mensile)</h2>
                <div class="total-amount">€ <%= String.format(Locale.ITALY, "%.2f", totaleCostiExtra) %></div>
            </div>
            <div class="summary-icon">
                <i class="fas fa-wallet fa-3x" style="opacity: 0.3;"></i>
            </div>
        </div>

        <div class="offers-grid">
            <% 
                String sql = "SELECT o.*, uo.id_offerta AS posseduta " +
                             "FROM offerte o " +
                             "LEFT JOIN utenti_offerte uo ON o.id = uo.id_offerta AND uo.email_utente = ? " +
                             "ORDER BY o.id DESC";
                
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setString(1, utenteEmail);
                ResultSet rs = ps.executeQuery();
                
                int count = 0;
                while (rs.next()) { 
                    count++;
                    int id = rs.getInt("id");
                    String nome = rs.getString("nome");
                    String descrizione = rs.getString("descrizione");
                    String prezzo = rs.getString("prezzo");
                    boolean isAttiva = rs.getObject("posseduta") != null;
            %>
                <div class="offer-card <%= isAttiva ? "active-border" : "" %>">
                    <span class="badge <%= isAttiva ? "badge-active" : "badge-inactive" %>">
                        <%= isAttiva ? "Attiva" : "Disponibile" %>
                    </span>
                    
                    <div class="offer-name"><%= (nome != null) ? nome : "Offerta Senza Nome" %></div>
                    
                    <div class="offer-details">
                        <div class="detail-item">
                            <i class="fas fa-database" style="color: var(--primary);"></i> 
                            <strong><%= (descrizione != null) ? descrizione : "Nessuna descrizione" %></strong>
                        </div>
                        <div class="detail-item">
                            <i class="fas fa-tag" style="color: var(--secondary);"></i> 
                            <span>Costo: <%= (prezzo != null && !prezzo.equals("0.00")) ? "€ " + prezzo : "Gratis" %></span>
                        </div>
                    </div>

                    <form method="POST">
                        <input type="hidden" name="idOfferta" value="<%= id %>">
                        <input type="hidden" name="azione" value="<%= isAttiva ? "0" : "1" %>">
                        
                        <% if (isAttiva) { %>
                            <button type="submit" class="btn btn-deactivate">
                                <i class="fas fa-power-off"></i> Disattiva Promo
                            </button>
                        <% } else { %>
                            <button type="submit" class="btn btn-activate">
                                <i class="fas fa-plus"></i> Attiva Ora
                            </button>
                        <% } %>
                    </form>
                </div>
            <% 
                } 
                if (count == 0) {
            %>
                <div style="grid-column: 1/-1; text-align: center; padding: 50px;">
                    <i class="fas fa-search" style="font-size: 3rem; color: var(--text-light); margin-bottom: 20px; opacity: 0.3;"></i>
                    <p style="color: var(--text-light);">Nessuna offerta trovata nel database.</p>
                </div>
            <%
                }
                rs.close(); ps.close();
            %>
        </div>
    </main>

<%
    } catch (Exception e) {
%>
    <div style="color:var(--danger); padding:20px; margin-left: 260px; background: var(--card); border-radius: 12px; margin-top: 40px; border: 1px solid var(--border);">
        <h3><i class="fas fa-exclamation-triangle"></i> Errore di Sistema</h3>
        <p><%= e.getMessage() %></p>
    </div>
<%
        e.printStackTrace();
    } finally {
        if (conn != null) try { conn.close(); } catch (SQLException e) {}
    }
%>
</body>
</html>