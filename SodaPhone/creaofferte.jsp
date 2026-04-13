<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" import="java.sql.*,java.util.*" %>
<%
    // 1. PROTEZIONE ACCESSO
    Integer permessi = (Integer) session.getAttribute("permessi");
    if (permessi == null || permessi != 1) {
        response.sendRedirect("home.jsp");
        return;
    }

    String messaggio = null;
    String tipoMessaggio = ""; 
    
    // Variabili per la modifica
    String idModifica = request.getParameter("edit");
    String nomeEdit = "", descEdit = "";
    double prezzoEdit = 0;
    int gigaEdit = 0, minutiEdit = 0, smsEdit = 0;

    Connection conn = null;
    try {
        String dbUrl = "jdbc:mysql://localhost:3306/sodaphone";
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbUrl, "root", "");

        String azione = request.getParameter("azione");

        // --- LOGICA ELIMINAZIONE ---
        if ("elimina".equals(azione)) {
            String idDel = request.getParameter("id");
            PreparedStatement psDel = conn.prepareStatement("DELETE FROM offerte WHERE id = ?");
            psDel.setInt(1, Integer.parseInt(idDel));
            psDel.executeUpdate();
            messaggio = "Offerta eliminata con successo!";
            tipoMessaggio = "success";
        }

        // --- LOGICA SALVATAGGIO ---
        if ("salva".equals(azione)) {
            String idSve = request.getParameter("id_offerta");
            String nome = request.getParameter("nome");
            double prezzo = Double.parseDouble(request.getParameter("prezzo"));
            int giga = Integer.parseInt(request.getParameter("giga"));
            int minuti = Integer.parseInt(request.getParameter("minuti"));
            int sms = Integer.parseInt(request.getParameter("sms"));
            String descrizione = request.getParameter("descrizione");

            PreparedStatement ps;
            if (idSve == null || idSve.isEmpty()) {
                // Nuovo inserimento
                ps = conn.prepareStatement("INSERT INTO offerte (nome, prezzo, giga_inclusi, minuti_inclusi, sms_inclusi, descrizione) VALUES (?, ?, ?, ?, ?, ?)");
            } else {
                // Aggiornamento
                ps = conn.prepareStatement("UPDATE offerte SET nome=?, prezzo=?, giga_inclusi=?, minuti_inclusi=?, sms_inclusi=?, descrizione=? WHERE id=?");
                ps.setInt(7, Integer.parseInt(idSve));
            }
            
            ps.setString(1, nome);
            ps.setDouble(2, prezzo);
            ps.setInt(3, giga);
            ps.setInt(4, minuti);
            ps.setInt(5, sms);
            ps.setString(6, descrizione);
            ps.executeUpdate();
            
            messaggio = "Operazione completata con successo!";
            tipoMessaggio = "success";
        }

        // --- CARICAMENTO DATI PER MODIFICA ---
        if (idModifica != null) {
            PreparedStatement psLoad = conn.prepareStatement("SELECT * FROM offerte WHERE id = ?");
            psLoad.setInt(1, Integer.parseInt(idModifica));
            ResultSet rsLoad = psLoad.executeQuery();
            if (rsLoad.next()) {
                nomeEdit = rsLoad.getString("nome");
                prezzoEdit = rsLoad.getDouble("prezzo");
                gigaEdit = rsLoad.getInt("giga_inclusi");
                minutiEdit = rsLoad.getInt("minuti_inclusi");
                smsEdit = rsLoad.getInt("sms_inclusi");
                descEdit = rsLoad.getString("descrizione");
            }
        }

    } catch (Exception e) {
        messaggio = "Errore: " + e.getMessage();
        tipoMessaggio = "error";
    }
%>

<!DOCTYPE html>
<html lang="it">
<head>
    <meta charset="UTF-8">
    <title>SodaPhone - Gestione Offerte</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root { --primary: #00d2ff; --secondary: #3a7bd5; --bg: #f8fafc; --card: #ffffff; --text: #1e293b; --border: #e2e8f0; --success: #2ecc71; --error: #ff4757; }
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }
        body { background: var(--bg); color: var(--text); display: flex; min-height: 100vh; }
        
        nav { width: 260px; background: var(--card); border-right: 1px solid var(--border); padding: 30px 20px; position: fixed; height: 100vh; }
        .logo { font-size: 1.5rem; font-weight: 800; color: var(--secondary); text-decoration: none; display: flex; align-items: center; gap: 10px; margin-bottom: 40px; }
        .nav-links { list-style: none; }
        .nav-links a { display: flex; align-items: center; padding: 12px 15px; text-decoration: none; color: #64748b; border-radius: 12px; margin-bottom: 8px; transition: 0.3s; }
        .nav-links a.active { background: #f1f5f9; color: var(--secondary); font-weight: 600; }

        main { margin-left: 260px; padding: 40px; width: 100%; }
        .container { max-width: 1000px; margin: 0 auto; }

        .card { background: var(--card); padding: 30px; border-radius: 20px; border: 1px solid var(--border); box-shadow: 0 4px 6px rgba(0,0,0,0.02); margin-bottom: 40px; }
        .form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; }
        .full-width { grid-column: span 2; }

        label { display: block; font-weight: 600; font-size: 0.85rem; margin-bottom: 8px; color: #64748b; }
        input, textarea { width: 100%; padding: 12px; border-radius: 10px; border: 1px solid var(--border); outline: none; transition: 0.3s; font-size: 0.95rem; }
        
        .btn-save { background: var(--secondary); color: white; border: none; padding: 15px; border-radius: 12px; font-weight: 700; cursor: pointer; width: 100%; margin-top: 10px; }
        
        /* Tabella */
        table { width: 100%; border-collapse: collapse; margin-top: 20px; background: white; border-radius: 15px; overflow: hidden; }
        th { text-align: left; padding: 15px; background: #f8fafc; color: #64748b; font-size: 0.8rem; text-transform: uppercase; }
        td { padding: 15px; border-top: 1px solid var(--border); font-size: 0.9rem; }
        .actions { display: flex; gap: 10px; }
        .btn-icon { padding: 8px; border-radius: 8px; border: none; cursor: pointer; transition: 0.2s; }
        .btn-edit { background: #e0f2fe; color: #0369a1; }
        .btn-delete { background: #fee2e2; color: #991b1b; }

        .alert { padding: 15px; border-radius: 12px; margin-bottom: 25px; font-weight: 600; display: flex; align-items: center; gap: 10px; }
        .alert-success { background: #dcfce7; color: #166534; }
        .alert-error { background: #fee2e2; color: #991b1b; }
    </style>
</head>
<body>

    <nav>
        <a href="operatore.jsp" class="logo">🥤 <span>SodaAdmin</span></a>
        <ul class="nav-links">
            <li><a href="operatore.jsp"><i class="fas fa-chart-pie"></i> <span>Overview</span></a></li>
            <li><a href="utenti.jsp"><i class="fas fa-users"></i> <span>Utenti</span></a></li>
            <li><a href="creaofferte.jsp" class="active"><i class="fas fa-tags"></i> <span>Offerte</span></a></li>
            <li><a href="home.jsp"><i class="fas fa-arrow-left"></i> <span>Torna alla App</span></a></li>
            <li style="margin-top: 50px;"><a href="index.jsp" style="color: red;"><i class="fas fa-power-off"></i> <span>Logout</span></a></li>
        </ul>
    </nav>

    <main>
        <div class="container">
            <header style="margin-bottom: 30px;">
                <h1><%= (idModifica != null) ? "Modifica Offerta" : "Configura Nuova Offerta" %></h1>
                <p style="color: #64748b;">Gestisci il catalogo delle offerte SodaPhone.</p>
            </header>

            <% if (messaggio != null) { %>
                <div class="alert alert-<%= tipoMessaggio %>">
                    <i class="fas <%= tipoMessaggio.equals("success") ? "fa-check-circle" : "fa-exclamation-circle" %>"></i>
                    <%= messaggio %>
                </div>
            <% } %>

            <div class="card">
                <form action="creaofferte.jsp" method="POST">
                    <input type="hidden" name="azione" value="salva">
                    <input type="hidden" name="id_offerta" value="<%= (idModifica != null) ? idModifica : "" %>">
                    
                    <div class="form-grid">
                        <div class="full-width">
                            <label>Nome Offerta</label>
                            <input type="text" name="nome" value="<%= nomeEdit %>" required>
                        </div>
                        <div>
                            <label>Prezzo Mensile (€)</label>
                            <input type="number" step="0.01" name="prezzo" value="<%= prezzoEdit %>" required>
                        </div>
                        <div>
                            <label>Volume Dati (GB)</label>
                            <input type="number" name="giga" value="<%= gigaEdit %>" required>
                        </div>
                        <div>
                            <label>Minuti Inclusi</label>
                            <input type="number" name="minuti" value="<%= minutiEdit %>" required>
                        </div>
                        <div>
                            <label>SMS Inclusi</label>
                            <input type="number" name="sms" value="<%= smsEdit %>" required>
                        </div>
                        <div class="full-width">
                            <label>Descrizione Breve</label>
                            <textarea name="descrizione" rows="2"><%= descEdit %></textarea>
                        </div>
                    </div>

                    <div style="display: flex; gap: 10px;">
                        <button type="submit" class="btn-save">
                            <i class="fas fa-check"></i> <%= (idModifica != null) ? "Aggiorna Offerta" : "Pubblica Offerta" %>
                        </button>
                        <% if (idModifica != null) { %>
                            <a href="creaofferte.jsp" style="text-decoration:none; width:100%;">
                                <button type="button" class="btn-save" style="background:#64748b;">Annulla</button>
                            </a>
                        <% } %>
                    </div>
                </form>
            </div>

            <h2>Offerte Attive</h2>
            <div class="card" style="padding: 0;">
                <table>
                    <thead>
                        <tr>
                            <th>Nome</th>
                            <th>Prezzo</th>
                            <th>Bundle</th>
                            <th>Azioni</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            Statement st = conn.createStatement();
                            ResultSet rs = st.executeQuery("SELECT * FROM offerte ORDER BY id DESC");
                            while(rs.next()) {
                        %>
                        <tr>
                            <td><strong><%= rs.getString("nome") %></strong></td>
                            <td>€ <%= rs.getDouble("prezzo") %></td>
                            <td style="color: #64748b; font-size: 0.8rem;">
                                <%= rs.getInt("giga_inclusi") %>GB | <%= rs.getInt("minuti_inclusi") %> Min | <%= rs.getInt("sms_inclusi") %> SMS
                            </td>
                            <td class="actions">
                                <a href="creaofferte.jsp?edit=<%= rs.getInt("id") %>" class="btn-icon btn-edit" title="Modifica">
                                    <i class="fas fa-edit"></i>
                                </a>
                                <a href="creaofferte.jsp?azione=elimina&id=<%= rs.getInt("id") %>" 
                                   class="btn-icon btn-delete" 
                                   onclick="return confirm('Sei sicuro di voler eliminare questa offerta?')" 
                                   title="Elimina">
                                    <i class="fas fa-trash"></i>
                                </a>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </main>

</body>
</html>

<%
    if (conn != null) conn.close();
%>