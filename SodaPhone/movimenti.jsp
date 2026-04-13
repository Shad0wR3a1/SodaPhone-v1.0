<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" import="java.sql.*,java.util.*" %>
<%
    // 1. RECUPERO SESSIONE E PREFERENZE
    String userEmail = (String) session.getAttribute("userEmail");
    if (userEmail == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<Map<String, String>> tutteTransazioni = new ArrayList<>();
    Connection conn = null;

    try {
        String dbUrl = "jdbc:mysql://localhost:3306/sodaphone";
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbUrl, "root", "");

        // A. AGGIORNAMENTO SESSIONE (Tema e Lingua)
        PreparedStatement psUser = conn.prepareStatement("SELECT tema, lingua FROM utenti WHERE email=?");
        psUser.setString(1, userEmail);
        ResultSet rsUser = psUser.executeQuery();
        if (rsUser.next()) {
            session.setAttribute("temaSalvato", rsUser.getString("tema"));
            session.setAttribute("linguaSalvata", rsUser.getString("lingua"));
        }
        rsUser.close(); psUser.close();

        // B. QUERY MOVIMENTI CON JOIN
        String sql = "SELECT l.azione, l.data_modifica, o.nome AS nome_offerta " +
                     "FROM offerte_log l " +
                     "LEFT JOIN offerte o ON l.id_offerta = o.id " +
                     "WHERE l.utente_email=? ORDER BY l.data_modifica DESC";
        
        PreparedStatement pstmt = conn.prepareStatement(sql);
        pstmt.setString(1, userEmail);
        ResultSet rs = pstmt.executeQuery();
        
        while (rs.next()) {
            Map<String, String> t = new HashMap<>();
            String azione = rs.getString("azione");
            String nomeOfferta = rs.getString("nome_offerta");
            
            t.put("tipo", azione); 
            t.put("data", rs.getString("data_modifica"));
            
            if (nomeOfferta != null) {
                t.put("display_name", nomeOfferta);
            } else {
                t.put("display_name", azione.contains("Ricarica") ? "Ricarica Account" : "Servizio Generico");
            }
            tutteTransazioni.add(t);
        }
        rs.close(); pstmt.close();
    } catch (Exception e) { 
        e.printStackTrace(); 
    } finally { 
        if (conn != null) try { conn.close(); } catch (Exception e) {} 
    }
%>

<!DOCTYPE html>
<html lang="it">
<head>
    <%@ include file="stile.jsp" %>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SodaPhone - I Tuoi Movimenti</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root { 
            --primary: #6366f1; --secondary: #4f46e5; --success: #10b981; --danger: #ef4444; 
            --bg: #f3f4f6; --card: #ffffff; --text-dark: #111827; --text-light: #6b7280; 
            --border: #e5e7eb; --nav-active: #eef2ff;
        }

        [data-theme="dark"] {
            --bg: #0f172a; --card: #1e293b; --text-dark: #f8fafc; --text-light: #94a3b8; 
            --border: #334155; --nav-active: #2d3748;
        }

        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }
        body { background: var(--bg); display: flex; min-height: 100vh; color: var(--text-dark); transition: 0.3s; }

        /* Sidebar */
        nav { width: 260px; background: var(--card); border-right: 1px solid var(--border); padding: 30px 20px; position: fixed; height: 100vh; z-index: 10; }
        .logo { font-size: 1.5rem; font-weight: 800; color: var(--secondary); text-decoration: none; display: flex; align-items: center; gap: 10px; margin-bottom: 40px; }
        .nav-links { list-style: none; }
        .nav-links a { display: flex; align-items: center; padding: 12px 15px; text-decoration: none; color: var(--text-light); border-radius: 12px; margin-bottom: 8px; transition: 0.3s; }
        .nav-links a.active { background: var(--nav-active); color: var(--secondary); font-weight: 600; }
        .nav-links i { margin-right: 12px; width: 20px; text-align: center; }

        /* Main Content */
        main { margin-left: 260px; flex-grow: 1; padding: 40px; max-width: 1000px; width: calc(100% - 260px); }
        .page-header { margin-bottom: 30px; }
        .page-header h1 { font-size: 1.8rem; font-weight: 800; }

        /* Timeline & Items */
        .timeline { position: relative; padding-left: 20px; border-left: 2px solid var(--border); }

        .movement-item { 
            background: var(--card); 
            border-radius: 16px; 
            padding: 20px; 
            margin-bottom: 15px; 
            display: flex; 
            align-items: center; 
            justify-content: space-between;
            transition: all 0.3s ease;
            border: 1px solid var(--border);
        }
        .movement-item:hover { transform: translateX(8px); border-color: var(--secondary); }

        /* Specific Status Styling */
        .item-disattivata { border-left: 6px solid var(--danger); }
        .item-attivata { border-left: 6px solid var(--success); }
        .item-ricarica { border-left: 6px solid var(--primary); }

        .m-info { display: flex; align-items: center; gap: 15px; }
        .icon-circle { width: 48px; height: 48px; border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 1.2rem; }
        
        .icon-disattivata { background: rgba(239, 68, 68, 0.1); color: var(--danger); }
        .icon-attivata { background: rgba(16, 185, 129, 0.1); color: var(--success); }
        .icon-ricarica { background: rgba(99, 102, 241, 0.1); color: var(--primary); }

        .details .title { font-weight: 700; display: block; color: var(--text-dark); }
        .details .date { font-size: 0.85rem; color: var(--text-light); }
        
        .m-amount { text-align: right; }
        .amount-val { font-size: 0.9rem; font-weight: 800; text-transform: uppercase; display: block; }
        .amount-sub { font-size: 0.7rem; color: var(--text-light); text-transform: uppercase; letter-spacing: 0.5px; }

        .text-disattivata { color: var(--danger); }
        .text-attivata { color: var(--success); }
        .text-ricarica { color: var(--primary); }

        @media (max-width: 900px) { 
            nav { width: 80px; } .nav-links span, .logo span { display: none; } main { margin-left: 80px; width: calc(100% - 80px); } 
        }
    </style>
</head>
<body>

    <nav>
        <a href="home.jsp" class="logo">🥤 <span>SodaPhone</span></a>
        <ul class="nav-links">
            <li><a href="home.jsp"><i class="fas fa-home"></i> <span>Dashboard</span></a></li>
            <li><a href="offerte.jsp"><i class="fas fa-bolt"></i> <span>Offerte</span></a></li>
            <li><a href="movimenti.jsp" class="active"><i class="fas fa-history"></i> <span>Movimenti</span></a></li>
            <li><a href="profilo.jsp"><i class="fas fa-user"></i> <span>Profilo</span></a></li>
            
            <li style="margin-top: 20px; border-top: 1px solid var(--border); padding-top: 20px;">
                <a href="index.jsp" style="color: var(--danger);">
                    <i class="fas fa-sign-out-alt"></i> <span>Logout</span>
                </a>
            </li>
        </ul>
    </nav>

    <main>
        <div class="page-header">
            <h1>Cronologia Attività ⚡</h1>
            <p style="color: var(--text-light);">Monitora le tue operazioni su <b><%= userEmail %></b></p>
        </div>

        <div class="timeline">
            <% if (tutteTransazioni.isEmpty()) { %>
                <div class="movement-item" style="justify-content: center; color: var(--text-light);">
                    <i class="fas fa-info-circle" style="margin-right: 10px;"></i> Nessun movimento trovato.
                </div>
            <% } else { 
                for (Map<String, String> t : tutteTransazioni) { 
                    String azione = t.get("tipo").toLowerCase();
                    String statoClasse = "";
                    String icona = "";
                    
                    if (azione.contains("disattivata")) {
                        statoClasse = "disattivata";
                        icona = "fa-minus-circle";
                    } else if (azione.contains("attivata")) {
                        statoClasse = "attivata";
                        icona = "fa-check-circle";
                    } else {
                        statoClasse = "ricarica";
                        icona = "fa-wallet";
                    }
            %>
                <div class="movement-item item-<%= statoClasse %>">
                    <div class="m-info">
                        <div class="icon-circle icon-<%= statoClasse %>">
                            <i class="fas <%= icona %>"></i>
                        </div>
                        <div class="details">
                            <span class="title"><%= t.get("display_name") %></span>
                            <span class="date"><%= t.get("data") %></span>
                        </div>
                    </div>

                    <div class="m-amount">
                        <span class="amount-val text-<%= statoClasse %>">
                            <%= t.get("tipo").toUpperCase() %>
                        </span>
                        <span class="amount-sub">SodaPhone Pay</span>
                    </div>
                </div>
            <% } } %>
        </div>
    </main>

</body>
</html>