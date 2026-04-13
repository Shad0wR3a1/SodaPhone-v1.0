<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" import="java.sql.*,java.util.*" %>
<%
    // 1. VERIFICA PERMESSI
    Integer permessi = (Integer) session.getAttribute("permessi");
    if (permessi == null || permessi != 1) {
        response.sendRedirect("home.jsp?errore=no_admin");
        return;
    }

    String nomeAdmin = (String) session.getAttribute("utenteLoggato");

    // 2. LOGICA DI BUSINESS
    Connection conn = null;
    List<Map<String, String>> listaUtenti = new ArrayList<>();
    int totalUsers = 0;
    double totalRevenue = 0;
    int activeOffersCount = 0;

    try {
        String dbUrl = "jdbc:mysql://localhost:3306/sodaphone";
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbUrl, "root", "");

        // AZIONE: Creazione Nuova Offerta
        String azione = request.getParameter("azione");
        if ("crea_offerta".equals(azione)) {
            String nomeO = request.getParameter("nome_offerta");
            double prezzo = Double.parseDouble(request.getParameter("prezzo"));
            int giga = Integer.parseInt(request.getParameter("giga"));
            int minuti = Integer.parseInt(request.getParameter("minuti"));
            int sms = Integer.parseInt(request.getParameter("sms"));

            PreparedStatement psNew = conn.prepareStatement("INSERT INTO offerte (nome, prezzo, giga_inclusi, minuti_inclusi, sms_inclusi) VALUES (?, ?, ?, ?, ?)");
            psNew.setString(1, nomeO);
            psNew.setDouble(2, prezzo);
            psNew.setInt(3, giga);
            psNew.setInt(4, minuti);
            psNew.setInt(5, sms);
            psNew.executeUpdate();
            psNew.close();
        }

        // Recupero Statistiche
        Statement st = conn.createStatement();
        ResultSet rsStat = st.executeQuery("SELECT COUNT(*) as tot FROM utenti");
        if(rsStat.next()) totalUsers = rsStat.getInt("tot");
        
        rsStat = st.executeQuery("SELECT SUM(credito) as totC FROM utenti");
        if(rsStat.next()) totalRevenue = rsStat.getDouble("totC");

        rsStat = st.executeQuery("SELECT COUNT(*) as totO FROM offerte");
        if(rsStat.next()) activeOffersCount = rsStat.getInt("totO");

        // Recupero Lista Utenti (Aggiunto ID per le azioni)
        ResultSet rsU = st.executeQuery("SELECT id, nome, email, credito, telefono FROM utenti ORDER BY nome ASC");
        while(rsU.next()){
            Map<String, String> u = new HashMap<>();
            u.put("id", rsU.getString("id"));
            u.put("nome", rsU.getString("nome"));
            u.put("email", rsU.getString("email"));
            u.put("credito", String.format("%.2f", rsU.getDouble("credito")));
            u.put("tel", rsU.getString("telefono"));
            listaUtenti.add(u);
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
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SodaPhone Admin - Pannello Controllo</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root { --primary: #00d2ff; --secondary: #3a7bd5; --success: #2ecc71; --danger: #ff4757; --warning: #f1c40f; --bg: #f8fafc; --card: #ffffff; --text-dark: #1e293b; --text-light: #64748b; --border: #e2e8f0; }
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }
        body { background: var(--bg); display: flex; min-height: 100vh; color: var(--text-dark); }
        
        nav { width: 260px; background: var(--card); border-right: 1px solid var(--border); padding: 30px 20px; position: fixed; height: 100vh; }
        .logo { font-size: 1.5rem; font-weight: 800; color: var(--secondary); text-decoration: none; display: flex; align-items: center; gap: 10px; margin-bottom: 40px; }
        .nav-links { list-style: none; }
        .nav-links a { display: flex; align-items: center; padding: 12px 15px; text-decoration: none; color: var(--text-light); border-radius: 12px; margin-bottom: 8px; transition: 0.3s; }
        .nav-links a.active { background: #f1f5f9; color: var(--secondary); font-weight: 600; }

        main { margin-left: 260px; flex-grow: 1; padding: 40px; }

        .stats-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 20px; margin-bottom: 30px; }
        .stat-card { background: var(--card); padding: 20px; border-radius: 15px; border: 1px solid var(--border); }
        .stat-card i { font-size: 1.5rem; color: var(--secondary); margin-bottom: 10px; }
        .stat-val { font-size: 1.8rem; font-weight: 800; display: block; }
        .stat-label { color: var(--text-light); font-size: 0.85rem; font-weight: 600; }

        .admin-grid { display: grid; grid-template-columns: 1fr 380px; gap: 30px; }
        .card { background: var(--card); padding: 25px; border-radius: 20px; border: 1px solid var(--border); box-shadow: 0 4px 12px rgba(0,0,0,0.02); }
        .card-title { font-weight: 800; font-size: 1.1rem; margin-bottom: 20px; display: flex; align-items: center; gap: 10px; }

        table { width: 100%; border-collapse: collapse; }
        th { text-align: left; color: var(--text-light); font-size: 0.8rem; text-transform: uppercase; padding: 12px; border-bottom: 1px solid var(--border); }
        td { padding: 15px 12px; border-bottom: 1px solid var(--border); font-size: 0.9rem; }
        .badge { padding: 4px 8px; border-radius: 6px; font-size: 0.75rem; font-weight: 700; background: #e0f2fe; color: var(--secondary); }

        .form-group { margin-bottom: 15px; }
        label { display: block; font-size: 0.85rem; font-weight: 600; margin-bottom: 5px; color: var(--text-light); }
        input { width: 100%; padding: 10px; border-radius: 10px; border: 1px solid var(--border); outline: none; }
        .btn-submit { background: var(--secondary); color: white; border: none; padding: 12px; width: 100%; border-radius: 10px; font-weight: 700; cursor: pointer; transition: 0.3s; margin-top: 10px; }
        
        /* Stili Azioni */
        .action-btn { text-decoration: none; font-size: 1rem; transition: 0.2s; background: none; border: none; cursor: pointer; }
        .btn-edit { color: var(--secondary); }
        .btn-log { color: var(--text-light); margin-left: 10px; }
        .btn-delete { color: var(--danger); margin-left: 10px; }
        .action-btn:hover { opacity: 0.7; }
    </style>

    <script>
        function confermaElimina(id, nome) {
            if (confirm("Sei sicuro di voler eliminare l'utente " + nome + "?\nL'azione è irreversibile.")) {
                window.location.href = "eliminaUtente.jsp?id=" + id;
            }
        }
    </script>
</head>

<body>
    
    <nav>
        <a href="operatore.jsp" class="logo">🥤 <span>SodaAdmin</span></a>
        <ul class="nav-links">
            <li><a href="operatore.jsp" class="active"><i class="fas fa-chart-pie"></i> <span>Overview</span></a></li>
            <li><a href="utenti.jsp"><i class="fas fa-users"></i> <span>Utenti</span></a></li>
            <li><a href="creaofferte.jsp"><i class="fas fa-tags"></i> <span>Offerte</span></a></li>
            <li><a href="home.jsp"><i class="fas fa-arrow-left"></i> <span>Torna alla App</span></a></li>
            <li style="margin-top: 50px;"><a href="index.jsp" style="color: var(--danger);"><i class="fas fa-power-off"></i> <span>Logout</span></a></li>
        </ul>
    </nav>

    <main>
        <header style="margin-bottom: 30px;">
            <span class="badge">PANNELLO AMMINISTRATORE</span>
            <h1 style="margin-top: 10px;">Bentornato, <%= nomeAdmin %> 🛠️</h1>
        </header>

        <div class="stats-grid">
            <div class="stat-card">
                <i class="fas fa-user-friends"></i>
                <span class="stat-val"><%= totalUsers %></span>
                <span class="stat-label">Utenti Registrati</span>
            </div>
            <div class="stat-card">
                <i class="fas fa-wallet"></i>
                <span class="stat-val">€ <%= String.format("%.2f", totalRevenue) %></span>
                <span class="stat-label">Patrimonio Totale</span>
            </div>
            <div class="stat-card">
                <i class="fas fa-fire"></i>
                <span class="stat-val"><%= activeOffersCount %></span>
                <span class="stat-label">Offerte Disponibili</span>
            </div>
        </div>

        <div class="admin-grid">
            <div class="card">
                <div class="card-title"><i class="fas fa-list"></i> Gestione Rapida Utenti</div>
                <div style="overflow-x: auto;">
                    <table>
                        <thead>
                            <tr>
                                <th>Utente</th>
                                <th>Contatto</th>
                                <th>Credito</th>
                                <th>Azioni</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for(Map<String, String> u : listaUtenti) { %>
                            <tr>
                                <td>
                                    <div style="font-weight:700;"><%= u.get("nome") %></div>
                                    <div style="font-size:0.75rem; color:var(--text-light)"><%= u.get("email") %></div>
                                </td>
                                <td><%= u.get("tel") != null ? u.get("tel") : "N/D" %></td>
                                <td><span style="font-weight:700; color:var(--success)">€ <%= u.get("credito") %></span></td>
                                <td>
                                    <a href="AmmMod.jsp?id=<%= u.get("id") %>" class="action-btn btn-edit" title="Modifica">
                                        <i class="fas fa-pen-to-square"></i>
                                    </a>
                                    
                                    <a href="AmmLog.jsp?id=<%= u.get("id") %>" class="action-btn btn-log" title="Visualizza Log">
                                        <i class="fas fa-history"></i>
                                    </a>

                                    <button class="action-btn btn-delete" title="Elimina" 
                                            onclick="confermaElimina('<%= u.get("id") %>', '<%= u.get("nome") %>')">
                                        <i class="fas fa-trash"></i>
                                    </button>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="side-col">
                <div class="card" style="position: sticky; top: 40px;">
                    <div class="card-title"><i class="fas fa-plus-circle"></i> Nuova Offerta</div>
                    <form action="operatore.jsp" method="POST">
                        <input type="hidden" name="azione" value="crea_offerta">
                        <div class="form-group">
                            <label>Nome Offerta</label>
                            <input type="text" name="nome_offerta" placeholder="es. Soda Summer" required>
                        </div>
                        <div class="form-group">
                            <label>Prezzo (€)</label>
                            <input type="number" step="0.01" name="prezzo" placeholder="9.99" required>
                        </div>
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 10px;">
                            <div class="form-group">
                                <label>Giga</label>
                                <input type="number" name="giga" placeholder="50" required>
                            </div>
                            <div class="form-group">
                                <label>Minuti</label>
                                <input type="number" name="minuti" placeholder="1000" required>
                            </div>
                        </div>
                        <div class="form-group">
                            <label>SMS</label>
                            <input type="number" name="sms" placeholder="100" required>
                        </div>
                        <button type="submit" class="btn-submit">Crea Offerta</button>
                    </form>
                </div>
            </div>
        </div>
    </main>

</body>
</html>