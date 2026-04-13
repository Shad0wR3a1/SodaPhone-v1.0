<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" import="java.sql.*,java.util.*" %>
<%
    // 1. PROTEZIONE ACCESSO: Solo admin (permessi = 1)
    Integer permessi = (Integer) session.getAttribute("permessi");
    if (permessi == null || permessi != 1) {
        response.sendRedirect("index.jsp?errore=access_denied");
        return;
    }

    // 2. LOGICA DI RICERCA E FILTRO
    String search = request.getParameter("search");
    Connection conn = null;
    List<Map<String, String>> listaUtenti = new ArrayList<>();

    try {
        String dbUrl = "jdbc:mysql://localhost:3306/sodaphone";
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(dbUrl, "root", "");

        String query = "SELECT * FROM utenti";
        if (search != null && !search.trim().isEmpty()) {
            query += " WHERE nome LIKE ? OR email LIKE ? OR telefono LIKE ?";
        }
        query += " ORDER BY nome ASC";

        PreparedStatement pstmt = conn.prepareStatement(query);
        if (search != null && !search.trim().isEmpty()) {
            String searchParam = "%" + search + "%";
            pstmt.setString(1, searchParam);
            pstmt.setString(2, searchParam);
            pstmt.setString(3, searchParam);
        }

        ResultSet rs = pstmt.executeQuery();
        while (rs.next()) {
            Map<String, String> u = new HashMap<>();
            u.put("id", rs.getString("id"));
            u.put("nome", rs.getString("nome"));
            u.put("email", rs.getString("email"));
            u.put("telefono", rs.getString("telefono"));
            u.put("credito", String.format("%.2f", rs.getDouble("credito")));
            u.put("giga_usati", rs.getString("giga_usati"));
            u.put("giga_totali", rs.getString("giga_totali"));
            u.put("permessi", rs.getInt("permessi") == 1 ? "Admin" : "Cliente");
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
    <title>SodaPhone - Gestione Utenti</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root { --primary: #00d2ff; --secondary: #3a7bd5; --bg: #f8fafc; --card: #ffffff; --text: #1e293b; --border: #e2e8f0; --danger: #ff4757; }
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Inter', sans-serif; }
        body { background: var(--bg); color: var(--text); display: flex; }
        
        nav { width: 260px; background: var(--card); border-right: 1px solid var(--border); padding: 30px 20px; height: 100vh; position: fixed; }
        .logo { font-size: 1.5rem; font-weight: 800; color: var(--secondary); text-decoration: none; display: flex; align-items: center; gap: 10px; margin-bottom: 40px; }
        .nav-links { list-style: none; }
        .nav-links a { display: flex; align-items: center; padding: 12px 15px; text-decoration: none; color: #64748b; border-radius: 12px; margin-bottom: 8px; transition: 0.3s; }
        .nav-links a.active { background: #f1f5f9; color: var(--secondary); font-weight: 600; }

        main { margin-left: 260px; padding: 40px; width: 100%; }
        
        .toolbar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px; gap: 20px; }
        .search-box { position: relative; flex-grow: 1; max-width: 500px; }
        .search-box input { width: 100%; padding: 12px 20px 12px 45px; border-radius: 12px; border: 1px solid var(--border); outline: none; transition: 0.3s; }
        .search-box i { position: absolute; left: 15px; top: 50%; transform: translateY(-50%); color: #94a3b8; }

        .card-table { background: var(--card); border-radius: 20px; border: 1px solid var(--border); overflow: hidden; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); }
        table { width: 100%; border-collapse: collapse; }
        th { background: #fcfcfd; text-align: left; padding: 15px 20px; font-size: 0.85rem; color: #64748b; text-transform: uppercase; border-bottom: 1px solid var(--border); }
        td { padding: 18px 20px; border-bottom: 1px solid var(--border); font-size: 0.95rem; }
        tr:hover { background: #f8fafc; }

        .role-badge { padding: 4px 10px; border-radius: 20px; font-size: 0.75rem; font-weight: 700; text-transform: uppercase; }
        .role-admin { background: #fef3c7; color: #92400e; }
        .role-user { background: #dcfce7; color: #166534; }
        
        .action-btn { background: none; border: none; cursor: pointer; color: #94a3b8; transition: 0.2s; padding: 5px; font-size: 1.1rem; text-decoration: none; display: inline-block; }
        .action-btn:hover { color: var(--secondary); transform: scale(1.1); }
        .delete-btn:hover { color: var(--danger); }
    </style>

    <script>
        function confermaElimina(id, nome) {
            if (confirm("Sei sicuro di voler eliminare l'utente " + nome + "?\nQuesta operazione non può essere annullata.")) {
                window.location.href = "eliminaUtente.jsp?id=" + id;
            }
        }
    </script>
</head>
<body>

    <nav>
        <a href="operatore.jsp" class="logo">🥤 <span>SodaAdmin</span></a>
        <ul class="nav-links">
            <li><a href="operatore.jsp"><i class="fas fa-chart-pie"></i> <span>Overview</span></a></li>
            <li><a href="utenti.jsp" class="active"><i class="fas fa-users"></i> <span>Utenti</span></a></li>
            <li><a href="creaofferte.jsp"><i class="fas fa-tags"></i> <span>Offerte</span></a></li>
            <li><a href="home.jsp"><i class="fas fa-arrow-left"></i> <span>Torna alla App</span></a></li>
            <li style="margin-top: 50px;"><a href="index.jsp" style="color: var(--danger);"><i class="fas fa-power-off"></i> <span>Logout</span></a></li>
        </ul>
    </nav>

    <main>
        <header class="toolbar">
            <div>
                <h1>Anagrafica Utenti</h1>
                <p style="color: #64748b;">Gestisci i profili e monitora i consumi globali.</p>
            </div>
            
            <form action="utenti.jsp" method="GET" class="search-box">
                <i class="fas fa-search"></i>
                <input type="text" name="search" placeholder="Cerca per nome, email o telefono..." value="<%= search != null ? search : "" %>">
            </form>
        </header>

        <div class="card-table">
            <table>
                <thead>
                    <tr>
                        <th>Nome</th>
                        <th>Contatti</th>
                        <th>Ruolo</th>
                        <th>Credito</th>
                        <th>Dati (Usati/Tot)</th>
                        <th>Azioni</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (listaUtenti.isEmpty()) { %>
                        <tr><td colspan="6" style="text-align:center; padding: 40px; color: #94a3b8;">Nessun utente trovato.</td></tr>
                    <% } else {
                        for (Map<String, String> u : listaUtenti) { 
                            boolean isAdmin = "Admin".equals(u.get("permessi"));
                    %>
                    <tr>
                        <td style="font-weight: 600;"><%= u.get("nome") %></td>
                        <td>
                            <div style="font-size: 0.85rem;"><%= u.get("email") %></div>
                            <div style="font-size: 0.8rem; color: #94a3b8;"><%= u.get("telefono") %></div>
                        </td>
                        <td>
                            <span class="role-badge <%= isAdmin ? "role-admin" : "role-user" %>">
                                <%= u.get("permessi") %>
                            </span>
                        </td>
                        <td style="font-weight: 700; color: #166534;">€ <%= u.get("credito") %></td>
                        <td>
                            <span style="font-size: 0.9rem;">
                                <%= u.get("giga_usati") %> / <%= u.get("giga_totali") %> GB
                            </span>
                        </td>
                        <td>
                            <a href="AmmMod.jsp?id=<%= u.get("id") %>" class="action-btn" title="Modifica">
                                <i class="fas fa-pen"></i>
                            </a>
                            
                            <a href="AmmLog.jsp?id=<%= u.get("id") %>" class="action-btn" title="Visualizza Log">
                                <i class="fas fa-history"></i>
                            </a>
                            
                            <button class="action-btn delete-btn" title="Elimina" 
                                    onclick="confermaElimina('<%= u.get("id") %>', '<%= u.get("nome") %>')">
                                <i class="fas fa-trash"></i>
                            </button>
                        </td>
                    </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>
    </main>

</body>
</html>